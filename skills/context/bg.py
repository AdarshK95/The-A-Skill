#!/usr/bin/env python3
"""bg: run slow, mechanical commands off the agent's context; collect a short digest.

  bg run    <name> [--force] -- <command...>   start detached, print one line
  bg check  <name>                             one line: running | ok | failed | lost, exit, seconds
  bg wait   <name> [--timeout S]               block until done (or timeout), then the digest
  bg digest <name>                             exit, duration, error lines, last lines, an A-OUT report's label
  bg list                                      one line per job
  bg stop   <name>                             end a live job and everything it started

Files: <jobs>/<name>/log and status.json (jobs folder: .a/jobs, override with A_JOBS; it gets its own .gitignore).
The command runs through bash (the one the agent's Bash tool uses; Git Bash on Windows), so bash syntax works; with no bash it
falls back to the system shell. One argument after `--` is a whole command line, passed unchanged (a pipeline keeps its pipe);
several arguments are joined with proper quoting. On Windows wrap PowerShell as:  bg run tests -- powershell -NoProfile -Command "Invoke-Pester"
A job is alive only while its worker's heartbeat is fresh; a stale "running" job is reported as lost and never stopped by a
stored process id (the id may belong to another process by then). Python 3, no other dependency.
"""
import json, os, re, shlex, shutil, subprocess, sys, time
from collections import deque
from pathlib import Path

ROOT = Path(os.environ.get("A_JOBS", ".a/jobs"))
NAME = re.compile(r"^[A-Za-z0-9_-]+$")
ERR = re.compile(r"\b(error|errors|fail|failed|failure|failures|exception|traceback|fatal|assert\w*)\b", re.I)
# a zero count is not an error: "0 errors", "errors: 0", "failures=0"
ZERO = re.compile(r"\b0\s+(errors?|failures?|failed|exceptions?)\b|\b(errors?|failures?|failed|exceptions?)\s*[:=]\s*0\b", re.I)
ERR_MAX, TAIL, HEARTBEAT, STALE = 15, 10, 5, 15


def jdir(name):
    return ROOT / name


def status(name):
    p = jdir(name) / "status.json"
    try:
        return json.loads(p.read_text())
    except (OSError, ValueError):
        return None


def save(name, s):
    p = jdir(name) / "status.json"
    tmp = p.with_suffix(".tmp")
    tmp.write_text(json.dumps(s))
    os.replace(tmp, p)


def alive(s):
    return bool(s) and s.get("state") == "running" and time.time() - s.get("hb", 0) < STALE


def secs(s):
    return round((s.get("ended") or s.get("hb") or time.time()) - s["started"])


def line(name):
    s = status(name)
    if not s:
        return f"{name}: no such job"
    if s["state"] == "running":
        return f"{name}: running {secs(s)}s" if alive(s) else f"{name}: lost (the worker stopped without a result; its log is kept)"
    return f"{name}: {s['state']} exit={s['exit']} {secs(s)}s"


def die(msg, code=2):
    print(msg)
    sys.exit(code)


def check_name(name):
    if not NAME.match(name or ""):
        die(f"bad job name '{name}': use letters, digits, - and _")


def find_bash():
    """The bash the agent's own Bash tool uses. On Windows never the WSL launcher in System32 or WindowsApps."""
    cands = [os.environ.get("BG_BASH"), shutil.which("bash")]
    for var in ("ProgramFiles", "ProgramFiles(x86)", "LocalAppData"):
        base = os.environ.get(var)
        if base:
            cands += [str(Path(base) / "Git" / "bin" / "bash.exe"), str(Path(base) / "Programs" / "Git" / "bin" / "bash.exe")]
    for c in cands:
        if c and Path(c).exists() and not re.search(r"system32|windowsapps", c, re.I):
            return c
    return None


def make_command(args, use_bash):
    if len(args) == 1:
        return args[0]  # one argument is a whole command line: unchanged, so a pipe or $(...) keeps working
    if use_bash or os.name != "nt":
        return shlex.join(args)
    return subprocess.list2cmdline(args)


def kill_tree(pid):
    if os.name == "nt":
        subprocess.run(["taskkill", "/T", "/F", "/PID", str(pid)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    else:
        import signal
        try:
            os.killpg(pid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass


def run(name, args, force):
    check_name(name)
    old = status(name)
    if alive(old):
        if not force:
            die(f"{name}: still running; wait for it, stop it, or run again with --force")
        kill_tree(old["pid"])
    jdir(name).mkdir(parents=True, exist_ok=True)
    gi = ROOT / ".gitignore"
    if not gi.exists():
        gi.write_text("*\n")
    bash = find_bash()
    save(name, {"state": "running", "cmd": make_command(args, bool(bash)), "shell": bash or "system", "started": time.time(), "hb": time.time(), "exit": None, "pid": None})
    opts = {"stdin": subprocess.DEVNULL, "stdout": subprocess.DEVNULL, "stderr": subprocess.DEVNULL}
    if os.name == "nt":
        opts["creationflags"] = subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP
    else:
        opts["start_new_session"] = True
    subprocess.Popen([sys.executable, os.path.abspath(__file__), "_watch", name], **opts)
    print(f"{name}: started; collect with: bg wait {name}  or  bg check {name}")


def watch(name):
    s = status(name)
    rc = None
    try:
        s["pid"] = os.getpid()
        s["hb"] = time.time()
        save(name, s)
        with open(jdir(name) / "log", "wb") as log:
            argv = [s["shell"], "-c", s["cmd"]] if s.get("shell") not in (None, "system") else s["cmd"]
            proc = subprocess.Popen(argv, shell=isinstance(argv, str), stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
            last = 0.0
            while proc.poll() is None:
                time.sleep(0.5)
                if time.time() - last >= HEARTBEAT:
                    last = time.time()
                    s["hb"] = last
                    save(name, s)
            rc = proc.returncode
    except BaseException as e:  # a failure to start or a crash of the worker is still a result
        rc = rc if rc is not None else 125
        try:
            with open(jdir(name) / "log", "ab") as log:
                log.write(f"\nbg worker error: {e!r}\n".encode())
        except OSError:
            pass
    finally:
        s.update(state="ok" if rc == 0 else "failed", exit=rc, ended=time.time())
        s["hb"] = s["ended"]
        save(name, s)


def read_log(path):
    """One pass over the log, constant memory: the last lines, the unique error lines, the count, the last non-empty line."""
    tail, errs, seen, total, last = deque(maxlen=TAIL), [], set(), 0, ""
    with open(path, "rb") as f:
        for raw in f:
            l = raw.decode("utf-8", "replace").rstrip("\r\n")
            total += 1
            tail.append(l[:300])
            if l.strip():
                last = l.strip()
                if ERR.search(ZERO.sub("", l)):
                    k = l.strip()
                    if k not in seen:
                        seen.add(k)
                        errs.append(k[:300])
    return tail, errs, total, last


def native(path):
    """A path a Git Bash job printed (/c/Users/x, or an MSYS one such as /tmp/x) as a Windows path; other paths unchanged."""
    if os.name != "nt" or not path.startswith("/"):
        return path
    m = re.match(r"^/([a-zA-Z])/(.*)$", path)
    if m:
        return f"{m.group(1).upper()}:/{m.group(2)}"
    cyg = shutil.which("cygpath")
    if cyg:
        try:
            r = subprocess.run([cyg, "-m", path], capture_output=True, text=True, timeout=10)
            if r.returncode == 0 and r.stdout.strip():
                return r.stdout.strip()
        except Exception:  # noqa: BLE001
            pass
    return path


def in_runs(path):
    """True when path is inside the A-OUT runs folder (AOUT_RUNS, else ~/.a-skill/runs): the same rule the hooks apply."""
    try:
        path = native(path)
        root = os.environ.get("AOUT_RUNS") or str(Path(os.environ.get("USERPROFILE") or Path.home()) / ".a-skill" / "runs")
        r = os.path.normcase(os.path.realpath(root))
        p = os.path.normcase(os.path.realpath(path))
        return p != r and os.path.commonpath([r, p]) == r
    except Exception:  # noqa: BLE001
        return False


def aout_label(path):
    """The label of a task's A-OUT report (feature 16): checked with the plugin's own checker, never raising."""
    if not in_runs(path):
        return f"A-OUT report: not checked, the file is outside the runs folder: {path[:200]}"
    here = Path(__file__).resolve()
    checker = Path(os.environ.get("AOUT_CHECK", here.parents[2] / "hooks" / "aout-check.sh"))
    if not checker.exists():
        return "A-OUT report: checker not installed; the report was not checked"
    bash = find_bash()
    if not bash:
        return "A-OUT report: checker failed: no bash to run it"
    try:
        r = subprocess.run([bash, str(checker).replace("\\", "/"), "--file", path], capture_output=True, text=True, timeout=30)
    except Exception as e:  # noqa: BLE001
        return f"A-OUT report: checker failed: {e!r}"
    if r.returncode == 0:
        return f"A-OUT report: correct format · {path}"
    if r.returncode == 1 and r.stdout.strip():
        return f"A-OUT report: SCHEMA MISMATCH · {'; '.join(r.stdout.strip().splitlines())} · {path}. Read it with care, as a:report says; do not rerun the task."
    return f"A-OUT report: checker failed: exit {r.returncode} {r.stderr.strip()[:120]}"


def digest(name):
    print(line(name))
    log = jdir(name) / "log"
    if not log.exists():
        return
    tail, errs, total, last = read_log(log)
    if errs:
        print(f"-- error lines ({len(errs)}, first {min(len(errs), ERR_MAX)}):")
        print("\n".join(errs[:ERR_MAX]))
    print(f"-- last {len(tail)} of {total} lines (full log: {log}):")
    print("\n".join(tail))
    if last.startswith("A-OUT-FILE: "):
        print(aout_label(last[len("A-OUT-FILE: "):].strip()))


def wait(name, timeout):
    end = time.time() + timeout
    s = status(name)
    while s and s["state"] == "running" and alive(s) and time.time() < end:
        time.sleep(1)
        s = status(name)
    if s and s["state"] == "running" and alive(s):
        print(line(name) + " (still running; wait again or check later)")
    else:
        digest(name)


def stop(name):
    s = status(name)
    if not s:
        die(f"{name}: no such job", 1)
    if not alive(s):
        die(f"{name}: not running ({line(name).split(': ', 1)[1]}); nothing stopped", 1)
    kill_tree(s["pid"])
    s.update(state="failed", exit=-9, ended=time.time(), hb=time.time())
    save(name, s)
    print(f"{name}: stopped")


def jobs():
    return sorted(p.name for p in ROOT.iterdir() if p.is_dir()) if ROOT.exists() else []


def main(a):
    if not a:
        sys.exit(__doc__)
    op = a[0]
    if op == "list":
        for n in jobs():
            print(line(n))
        return
    if len(a) < 2:
        sys.exit(__doc__)
    name = a[1]
    if op == "_watch":
        watch(name)
    elif op == "run":
        if "--" not in a:
            die("usage: bg run <name> [--force] -- <command...>")
        i = a.index("--")
        cmd = a[i + 1:]
        if not cmd:
            die("usage: bg run <name> [--force] -- <command...>")
        run(name, cmd, "--force" in a[2:i])
    else:
        check_name(name)
        if op == "check":
            print(line(name))
        elif op == "digest":
            digest(name)
        elif op == "wait":
            wait(name, float(a[a.index("--timeout") + 1]) if "--timeout" in a else 600)
        elif op == "stop":
            stop(name)
        else:
            sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
