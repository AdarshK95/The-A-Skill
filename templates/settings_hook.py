"""Add or remove The A Skill's hooks in a Claude Code settings.json (UserPromptSubmit: auto-pointer.md before every
message; SessionStart, matcher clear: clear-pointer.md after /clear, same command with the other file name), and apply the user's choice of
Claude Code's default permission mode (auto_permission_mode in ~/.a/settings.md). Used by install.sh / uninstall.sh.

Usage:  python3 settings_hook.py <settings.json> '<command>' [shell] [--auto <settings.md> [yes|no]]   install
        python3 settings_hook.py <settings.json> '' [shell] --restore <settings.md>                  uninstall
An empty command removes both hooks. Only hooks whose command mentions auto-pointer.md or clear-pointer.md and the keys
permissions.defaultMode / disableAutoMode are touched; every other key is kept. A backup is written first.
Never prints the file's contents (it can hold tokens). Prints the hook result, then a line starting "AUTO: ".
Same rules as the auto-mode block in install.ps1 / uninstall.ps1; keep them in step.
"""
import datetime, json, os, re, shutil, sys

args = sys.argv[1:]
auto = None  # ("install", settings.md, answer) | ("restore", settings.md)
for flag in ("--auto", "--restore"):
    if flag in args:
        i = args.index(flag)
        auto = (flag[2:], args[i + 1], args[i + 2] if len(args) > i + 2 else "")
        args = args[:i]
path, cmd = args[0], args[1]
shell = args[2] if len(args) > 2 else ""
if not os.path.exists(path) and not cmd and not auto:
    sys.exit(0)  # nothing to remove
settings = {}
raw = ""
if os.path.exists(path):
    raw = open(path, encoding="utf-8-sig").read()
    try:
        settings = json.loads(raw) if raw.strip() else {}
    except ValueError:
        print(f"NOT added: {path} is not plain JSON (left untouched); add the hook by hand (SETUP.md)")
        if auto:
            print("AUTO: not checked: settings.json is not plain JSON (left untouched)")
        sys.exit(0)
before = json.dumps(settings, sort_keys=True)

hooks = settings.setdefault("hooks", {})
for event, marker, matcher in (("UserPromptSubmit", "auto-pointer.md", None), ("SessionStart", "clear-pointer.md", "clear")):
    groups = hooks.setdefault(event, [])
    for g in groups:
        g["hooks"] = [h for h in g.get("hooks", []) if marker not in h.get("command", "")]
    groups[:] = [g for g in groups if g["hooks"]]
    if cmd:
        hook = {"type": "command", "command": cmd.replace("auto-pointer.md", marker)}
        if shell:
            hook["shell"] = shell
        groups.append({"matcher": matcher, "hooks": [hook]} if matcher else {"hooks": [hook]})
    if not groups:
        del hooks[event]
if not hooks:
    del settings["hooks"]

# --- Claude Code's default permission mode. settings.json cannot hold a comment, so what the A Skill did, or that the
# user said no, is recorded in ~/.a/settings.md (auto_permission_state) where the next install, update and uninstall read it.
new_state = None
auto_note = ""
if auto:
    md_path = auto[1]
    md = open(md_path, encoding="utf-8", newline="").read() if os.path.exists(md_path) else ""
    on = not re.search(r"(?m)^auto_permission_mode\s*:\s*off\b", md)
    m = re.search(r"(?m)^auto_permission_state\s*:\s*([^\s#]+)", md)
    state = m.group(1) if m else "none"
    perms = settings.get("permissions") if isinstance(settings.get("permissions"), dict) else {}
    cur = perms.get("defaultMode")
    dis = "disableAutoMode" in perms or "disableAutoMode" in settings
    owned = state.startswith("set:")
    was = state[4:] if owned else ""
    today = datetime.date.today().strftime("%d %b %y")

    def set_auto():
        p = settings.setdefault("permissions", {})
        p["defaultMode"] = "auto"
        p.pop("disableAutoMode", None)
        settings.pop("disableAutoMode", None)

    def put_back():
        base, _, d = was.partition("+")
        p = settings.setdefault("permissions", {})
        if base == "unset":
            p.pop("defaultMode", None)
        else:
            p["defaultMode"] = base
        if d:
            p["disableAutoMode"] = "disable"
        if not p:
            del settings["permissions"]

    if auto[0] == "restore":
        if owned and cur == "auto":
            put_back()
            auto_note = f"put back what was there before the A Skill set auto ({was})"
        else:
            auto_note = "not changed (the A Skill did not set it, or it was changed since)"
        if owned:  # settings.md outlives uninstall: a later install must start fresh
            new_state = ("none", f"uninstall put back {was} on {today}")
    elif not on:
        if owned and cur == "auto":
            put_back()
            auto_note = f"auto_permission_mode is off: put back what was there before ({was})"
        else:
            auto_note = "auto_permission_mode is off in settings.md: not touched"
        if owned:
            new_state = ("none", "auto_permission_mode is off; the A Skill no longer manages this")
    elif state == "declined":
        auto_note = "left as it is: you said no earlier (recorded in settings.md; no reminders)"
    elif cur == "auto" and not dis:
        auto_note = "already auto" + (" (set by the A Skill)" if owned else "")
    elif owned:
        auto_note = "left as it is: changed after the A Skill set auto; recorded so it is never asked about"
        new_state = ("declined", f"changed by the user after the A Skill set auto; seen {today}; left alone, no reminders")
    elif cur is None and not dis:
        set_auto()
        auto_note = "set to auto (it was not set; uninstall or auto_permission_mode: off removes it again)"
        new_state = ("set:unset", f"the A Skill set defaultMode auto on {today}; uninstall puts back: unset")
    else:
        prev = cur if cur is not None else "unset"
        shown = f"'{prev}'" + (" and auto mode turned off (disableAutoMode)" if dis else "")
        if not (isinstance(prev, str) and re.fullmatch(r"[A-Za-z]+", prev)):
            auto_note = "left as it is: defaultMode holds an unrecognised value"
        elif auto[2] == "yes":
            set_auto()
            was = prev + ("+disable" if dis else "")
            auto_note = f"set to auto (was {shown}; uninstall or auto_permission_mode: off puts that back)"
            new_state = (f"set:{was}", f"the A Skill set defaultMode auto on {today} with the user's yes; uninstall puts back: {was}")
        elif auto[2] == "no":
            auto_note = "left as it is; recorded in settings.md that you said no, so this is never asked again"
            new_state = ("declined", f"asked {today}, the user said no; the A Skill leaves this alone, no reminders")
        else:
            auto_note = (f"NEEDS DECISION: Claude Code's default permission mode is {shown}. Agents: ask the user once whether "
                         "to switch it to auto, then re-run the installer with --auto-mode yes or --auto-mode no (install.ps1: -AutoMode)")

if json.dumps(settings, sort_keys=True) != before:
    if os.path.exists(path):
        shutil.copyfile(path, path + ".bak-a-skill")
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(settings, f, indent=2, ensure_ascii=False)  # keep non-English characters as they were
        f.write("\n")
if new_state:
    line = f"auto_permission_state: {new_state[0]}   # {new_state[1]}"
    md2, n = re.subn(r"(?m)^auto_permission_state[ \t]*:[^\r\n]*", lambda _: line, md)
    if n:
        open(md_path, "w", encoding="utf-8", newline="").write(md2)
print(f"added (UserPromptSubmit, and SessionStart for /clear, in {path}; backup {path}.bak-a-skill)" if cmd else f"removed the A Skill hooks from {path}")
if auto:
    print("AUTO: " + auto_note)
