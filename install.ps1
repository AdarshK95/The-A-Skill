<#
  Installs The A Skill. Run:   powershell -File .\install.ps1
  It looks for what is on this machine, shows a menu (arrows move, space ticks, Enter installs, Esc quits),
  and installs only what you leave ticked:
    Claude Code      CLI and the VS Code extension share ~\.claude, so one install serves both. Registers this folder
                     as the marketplace "a-skill" and installs the plugin "a" (commands /a:plan, /a:build ...).
    Status line      Claude Code only: runs install-statusline.ps1.
    Antigravity      one skill per command in ~\.gemini\config\skills, the method in ~\.gemini\config\a-skill,
                     and an always-on rule in ~\.gemini\config\plugins\a-skill-rules. (The Claude-only hooks are not used.)
    Remove old       the previous A Skill (global): its uninstall.ps1 is run. It keeps documentation, board, project
                     records, ~\.a\projects.md and your subskills. A list is shown and you are asked first.
  Nothing is written for GitHub Copilot or the VS Code Copilot chat, by design.
  Options:
    -Targets claude,statusline,antigravity,old   skip the menu and take exactly these
    -DryRun      say what would be done, change nothing
    -Uninstall   take The A Skill out of the chosen targets (same menu, same -Targets)
    -OldUninstaller <file>   the old A Skill's uninstall.ps1 if it cannot be found by itself
#>
param(
    [string[]]$Targets,
    [switch]$DryRun,
    [switch]$Uninstall,
    [string]$OldUninstaller = ''
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$home_ = $env:USERPROFILE
$utf8 = New-Object System.Text.UTF8Encoding $false
$market = 'a-skill'
$ownMark = 'A Skill command'

function Say($t) { Write-Host $t }
function Do-It($what, [scriptblock]$act) {
    if ($DryRun) { Say "  [dry run] $what" } else { Say "  $what"; & $act }
}

# ---------- detection ----------
function Find-ClaudeBinary {
    $c = Get-Command claude -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    $best = $null
    foreach ($d in '.vscode', '.vscode-insiders') {
        $ext = Join-Path $home_ "$d\extensions"
        if (Test-Path $ext) {
            Get-ChildItem $ext -Directory -Filter 'anthropic.claude-code-*' | ForEach-Object {
                $exe = Join-Path $_.FullName 'resources\native-binary\claude.exe'
                if ((Test-Path $exe) -and (-not $best -or $_.LastWriteTime -gt $best.T)) { $best = [pscustomobject]@{ P = $exe; T = $_.LastWriteTime } }
            }
        }
    }
    if ($best) { return $best.P }
    return $null
}
$claudeBin = Find-ClaudeBinary
$claudeDir = Join-Path $home_ '.claude'
$vsExt = @('.vscode', '.vscode-insiders' | Where-Object { Test-Path (Join-Path $home_ "$_\extensions") } |
    Where-Object { Get-ChildItem (Join-Path $home_ "$_\extensions") -Directory -Filter 'anthropic.claude-code-*' -ErrorAction SilentlyContinue })
$gemini = Join-Path $home_ '.gemini'
$agyApp = @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Programs') -Directory -Filter 'Antigravity*' -ErrorAction SilentlyContinue)
# the old A Skill's footprint: everything its installer writes (documentation and project records are not in this list)
$oldMark = 'command of The A Skill'
$settingsFile = Join-Path $home_ '.claude\settings.json'
function Get-OldFootprint {
    $f = @()
    foreach ($n in 'skills', 'templates', 'commands', 'registry.md', 'VERSION', 'SOURCE', 'auto-pointer.md', 'clear-pointer.md', 'skills-dirs') { $p = Join-Path $home_ ".a\$n"; if (Test-Path $p) { $f += $p } }
    Get-ChildItem (Join-Path $home_ '.claude\commands') -Filter 'A.*.md' -ErrorAction SilentlyContinue | ForEach-Object { $f += $_.FullName }
    $g = Join-Path $home_ '.gemini\config'
    if (Test-Path (Join-Path $g 'plugins\a-skill')) { $f += (Join-Path $g 'plugins\a-skill') }
    Get-ChildItem (Join-Path $g 'skills') -Directory -Filter 'a-*' -ErrorAction SilentlyContinue | ForEach-Object {
        $s = Join-Path $_.FullName 'SKILL.md'
        if ((Test-Path $s) -and ([IO.File]::ReadAllText($s) -match [regex]::Escape($oldMark))) { $f += $_.FullName }
    }
    $c = Join-Path $home_ '.copilot\instructions\a-skill.instructions.md'
    if (Test-Path $c) { $f += $c }
    if ((Test-Path $settingsFile) -and ([IO.File]::ReadAllText($settingsFile) -match '(auto|clear)-pointer\.md')) { $f += "$settingsFile (the old hook entries)" }
    return $f
}
$oldFound = @(Get-OldFootprint)

$hasClaude = (Test-Path $claudeDir) -or [bool]$claudeBin
$hasAgy = (Test-Path $gemini) -or ($agyApp.Count -gt 0)
$hasOld = $oldFound.Count -gt 0

$claudeNote = @()
if (Get-Command claude -ErrorAction SilentlyContinue) { $claudeNote += 'CLI on PATH' }
if ($vsExt.Count) { $claudeNote += 'VS Code extension (' + (($vsExt | ForEach-Object { $_.TrimStart('.') }) -join ', ') + ')' }
if (-not $claudeBin) { $claudeNote += 'no claude program found: the two /plugin commands will be printed instead' }

$items = @(
    [pscustomobject]@{ Key = 'old';         Label = 'Remove the old A Skill from every place (keeps all documentation)'; Note = $(if ($hasOld) { "found: $($oldFound.Count) item(s) - it would run twice next to the new one" } else { 'not found' }); Found = $hasOld; On = $hasOld }
    [pscustomobject]@{ Key = 'claude';      Label = 'Claude Code (CLI + VS Code extension)'; Note = ($claudeNote -join '; '); Found = $hasClaude; On = $hasClaude }
    [pscustomobject]@{ Key = 'statusline';  Label = '  status line (model, context, cost)';    Note = 'Claude Code only';                 Found = $hasClaude; On = $hasClaude }
    [pscustomobject]@{ Key = 'antigravity'; Label = 'Antigravity';                            Note = $(if ($hasAgy) { "found in ~\.gemini" } else { 'not found' }); Found = $hasAgy; On = $hasAgy }
)
if ($Uninstall) { $items = $items | Where-Object { $_.Key -ne 'old' } }

# ---------- menu ----------
function Show-Menu($list) {
    $i = 0; $n = $list.Count
    $interactive = $true
    try { $null = [Console]::KeyAvailable } catch { $interactive = $false }
    if (-not $interactive -or [Console]::IsInputRedirected) { return $list }
    Say ''; Say ('The A Skill: ' + $(if ($Uninstall) { 'remove from' } else { 'install for' }) + ' (up/down, space ticks, a = all found, Enter = go, Esc = quit)'); Say ''
    $top = [Console]::CursorTop
    while ($true) {
        [Console]::SetCursorPosition(0, $top)
        for ($r = 0; $r -lt $n; $r++) {
            $it = $list[$r]
            $box = if ($it.On) { '[x]' } else { '[ ]' }
            $tag = if ($it.Found) { '' } else { '  (not detected)' }
            $line = ('{0} {1} {2}{3}' -f $(if ($r -eq $i) { '>' } else { ' ' }), $box, $it.Label, $tag)
            $color = if ($r -eq $i) { 'Cyan' } elseif ($it.Found) { 'White' } else { 'DarkGray' }
            Write-Host ($line.PadRight([Console]::WindowWidth - 1)) -ForegroundColor $color
            Write-Host (('      ' + $it.Note).PadRight([Console]::WindowWidth - 1)) -ForegroundColor DarkGray
        }
        $k = [Console]::ReadKey($true)
        switch ($k.Key) {
            'UpArrow'   { $i = ($i + $n - 1) % $n }
            'DownArrow' { $i = ($i + 1) % $n }
            'Spacebar'  { $list[$i].On = -not $list[$i].On }
            'A'         { foreach ($it in $list) { if ($it.Found -and $it.Key -ne 'old') { $it.On = $true } } }
            'Enter'     { return $list }
            'Escape'    { Say 'Cancelled. Nothing changed.'; exit 0 }
        }
        $top = [Math]::Max(0, [Console]::CursorTop - 2 * $n)
    }
}
if ($Targets) {
    $want = @($Targets | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() })
    foreach ($it in $items) { $it.On = ($want -contains $it.Key) }
} else {
    $items = Show-Menu $items
}
$pick = @($items | Where-Object { $_.On } | ForEach-Object { $_.Key })
if (-not $pick.Count) { Say 'Nothing selected. Nothing changed.'; exit 0 }
Say ''; Say ('Selected: ' + ($pick -join ', ') + $(if ($DryRun) { '   (dry run)' }))

# ---------- helpers ----------
function Run-Claude([string[]]$a) {
    $out = & $claudeBin @a 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Out = $out.Trim() }
}
function Copy-Method($dest) {
    # the skills, templates and the three rule texts (session, turn, plan), with the Claude plugin variable replaced by the real folder
    $rootFwd = ($dest -replace '\\', '/')
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    New-Item -ItemType Directory -Force -Path $dest, (Join-Path $dest 'hooks') | Out-Null
    Copy-Item -Recurse (Join-Path $root 'skills') (Join-Path $dest 'skills')
    Copy-Item -Recurse (Join-Path $root 'templates') (Join-Path $dest 'templates')
    foreach ($f in 'session.md', 'turn.md', 'plan.md') { Copy-Item (Join-Path $root "hooks\$f") (Join-Path $dest "hooks\$f") }
    # the known failure patterns: the read-only fallback when ~\.a-skill\patterns-path is missing
    if (Test-Path (Join-Path $root 'patterns.md')) { Copy-Item (Join-Path $root 'patterns.md') (Join-Path $dest 'patterns.md') }
    Get-ChildItem $dest -Recurse -Filter '*.md' | ForEach-Object {
        $t = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8)
        if ($t.Contains('${CLAUDE_PLUGIN_ROOT}')) { [IO.File]::WriteAllText($_.FullName, $t.Replace('${CLAUDE_PLUGIN_ROOT}', $rootFwd), $utf8) }
    }
}

# ---------- 1. the old A Skill ----------
function Remove-OldBuiltIn {
    # used when the old uninstall.ps1 cannot be found: removes exactly the footprint listed above, nothing else
    foreach ($f in $oldFound) { if ($f -notlike '*(the old hook entries)') { Remove-Item -Recurse -Force -LiteralPath $f -ErrorAction SilentlyContinue } }
    if ((Test-Path $settingsFile) -and ([IO.File]::ReadAllText($settingsFile) -match '(auto|clear)-pointer\.md')) {
        try {
            Copy-Item -Force $settingsFile "$settingsFile.bak-a-skill"
            $s = [IO.File]::ReadAllText($settingsFile) | ConvertFrom-Json
            foreach ($ev in 'UserPromptSubmit', 'SessionStart') {
                if (-not $s.hooks -or -not $s.hooks.PSObject.Properties[$ev]) { continue }
                $keep = @()
                foreach ($g in @($s.hooks.$ev)) {
                    $h = @(@($g.hooks) | Where-Object { $_ -and ("$($_.command)" -notmatch '(auto|clear)-pointer\.md') })
                    if ($h.Count) { $g.hooks = $h; $keep += $g }
                }
                if ($keep.Count) { $s.hooks.$ev = $keep } else { $s.hooks.PSObject.Properties.Remove($ev) }
            }
            [IO.File]::WriteAllText($settingsFile, ($s | ConvertTo-Json -Depth 100), $utf8)
        } catch { Say "  NOTE: could not edit $settingsFile as JSON (left as it is). Remove the two hook entries that mention auto-pointer.md and clear-pointer.md by hand." }
    }
}
if ($pick -contains 'old') {
    Say ''; Say '== Remove the old A Skill'
    if (-not $oldFound.Count) { Say '  Nothing of the old A Skill found.' }
    else {
        Say '  Found (these are the only things that will be removed):'; $oldFound | ForEach-Object { Say "    $_" }
        Say '  Kept, never touched: every project''s .a\project.md and _docs\ records, the board, ~\.a\projects.md, ~\.a\settings.md, ~\.a\subskills, project instruction files (CLAUDE.md blocks), and the old repo folder with its documentation.'
        $un = $OldUninstaller
        if (-not $un) {
            $cands = @()
            try { $cands = @(git -C $root worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) }) } catch {}
            $cands += (Join-Path (Split-Path $root) 'The-A-Skill'), 'D:\The-A-Skill'
            foreach ($c in $cands) { $f = Join-Path $c 'uninstall.ps1'; if (Test-Path $f) { $un = $f; break } }
        }
        $how = if ($un -and (Test-Path $un)) { "the old skill's own uninstall.ps1 ($un; it also puts Claude Code's permission mode back)" } else { 'the built-in cleanup (the old uninstall.ps1 was not found; the permission mode, if the old skill changed it, is not touched)' }
        Say "  How: $how"
        $go = $false
        if ($DryRun) { Say '  [dry run] nothing removed.' }
        elseif ([Console]::IsInputRedirected) { Say '  Not removed: no keyboard to ask. Re-run interactively.' }
        else { $go = ((Read-Host '  Remove the items above? (y/N)') -match '^(y|yes)$') }
        if ($go) {
            if ($un -and (Test-Path $un)) { & powershell -NoProfile -File $un -Yes | Out-Null } else { Remove-OldBuiltIn }
            $left = @(Get-OldFootprint)
            if ($left.Count) { Say '  STILL THERE after cleanup (remove by hand):'; $left | ForEach-Object { Say "    $_" } } else { Say '  Old A Skill is gone from every place checked: ~\.a, ~\.claude (commands and hook), ~\.gemini, ~\.copilot.' }
        } elseif (-not $DryRun) { Say '  Old A Skill left as it is.' }
    }
}
elseif ($oldFound.Count -and -not $Uninstall) {
    Say ''; Say "WARNING: the old A Skill is still installed ($($oldFound.Count) item(s)). Its hook in settings.json will also run on every message next to the new one, so rules and pointers are injected twice. Re-run and tick 'Remove the old A Skill'."
}
# ---------- 2. Claude Code ----------
if ($pick -contains 'claude') {
    Say ''; Say ('== Claude Code ' + $(if ($Uninstall) { 'remove' } else { 'install' }))
    $manual = @("/plugin marketplace add $root", "/plugin install a@$market")
    if (-not $claudeBin) {
        Say '  No claude program found. In Claude Code (terminal or VS Code panel) type these two lines:'
        if ($Uninstall) { Say "    /plugin uninstall a@$market"; Say "    /plugin marketplace remove $market" } else { $manual | ForEach-Object { Say "    $_" } }
    } elseif ($Uninstall) {
        Do-It "claude plugin uninstall a@$market" { $r = Run-Claude 'plugin', 'uninstall', "a@$market"; Say "    $($r.Out)" }
        Do-It "claude plugin marketplace remove $market" { $r = Run-Claude 'plugin', 'marketplace', 'remove', $market; Say "    $($r.Out)" }
    } else {
        Say "  Using $claudeBin"
        Do-It "claude plugin marketplace add $root" {
            $r = Run-Claude 'plugin', 'marketplace', 'add', $root
            if ($r.Code -ne 0) { Say "    add said: $($r.Out)"; $r = Run-Claude 'plugin', 'marketplace', 'update', $market; Say "    update said: $($r.Out)" } else { Say "    $($r.Out)" }
        }
        Do-It "claude plugin install a@$market (scope user: every project)" {
            $r = Run-Claude 'plugin', 'install', "a@$market", '--scope', 'user'
            Say "    $($r.Out)"
            if ($r.Code -ne 0) { Say ("    NOT installed. Type in Claude Code:  /plugin install a@$market") }
        }
        if (-not $DryRun) { $l = Run-Claude 'plugin', 'list'; Say '  Check (claude plugin list):'; ($l.Out -split "`n" | Where-Object { $_ -match "a@$market|^\s*$market" -or $_ -match '\ba\b' } | Select-Object -First 4) | ForEach-Object { Say "    $_" } }
    }
}

# ---------- 3. status line ----------
if ($pick -contains 'statusline') {
    Say ''; Say '== Status line'
    $sl = Join-Path $root 'install-statusline.ps1'
    $args_ = @(); if ($Uninstall) { $args_ += '-Remove' }
    Do-It ("install-statusline.ps1 " + ($args_ -join ' ')) { & powershell -NoProfile -File $sl @args_ }
}

# ---------- 4. Antigravity ----------
if ($pick -contains 'antigravity') {
    Say ''; Say ('== Antigravity ' + $(if ($Uninstall) { 'remove' } else { 'install' }))
    $cfg = Join-Path $gemini 'config'
    $method = Join-Path $cfg 'a-skill'
    $skillsDir = Join-Path $cfg 'skills'
    $plug = Join-Path $cfg 'plugins\a-skill-rules'
    # The commit skills are left out: this wrapper drops disable-model-invocation, and Antigravity has no background wake-up for the review wait.
    $names = @(Get-ChildItem (Join-Path $root 'skills') -Directory | Where-Object { $_.Name -ne 'docs' -and $_.Name -notlike 'commit*' } | ForEach-Object { $_.Name })
    if ($Uninstall) {
        foreach ($n in $names) {
            $f = Join-Path $skillsDir "a-$n\SKILL.md"
            if ((Test-Path $f) -and ([IO.File]::ReadAllText($f, [Text.Encoding]::UTF8) -match [regex]::Escape($ownMark))) { Do-It "remove $skillsDir\a-$n" { Remove-Item -Recurse -Force (Join-Path $skillsDir "a-$n") } }
        }
        foreach ($p in $method, $plug) { if (Test-Path $p) { Do-It "remove $p" { Remove-Item -Recurse -Force $p } } }
    } else {
        Do-It "method copy -> $method (skills, templates, the three rule texts, patterns.md)" { Copy-Method $method }
        $mFwd = $method -replace '\\', '/'
        foreach ($n in $names) {
            $src = [IO.File]::ReadAllText((Join-Path $root "skills\$n\SKILL.md"), [Text.Encoding]::UTF8)
            $desc = if ($src -match "(?m)^description:\s*(.+)$") { $Matches[1].Trim() } else { "The A Skill: $n" }
            $desc = ($desc.Trim("'", '"')) -replace '"', "'"
            $body = "---`nname: a-$n`ndescription: `"$desc ($ownMark, a-$n)`"`n---`n`nRun the $n $ownMark.`n`n1. Read ``$mFwd/skills/$n/SKILL.md`` and follow it. It names the other files it needs; they are all under ``$mFwd``.`n2. Do only what that file says; stop at every gate it defines.`n`nThe user's request, if any, follows this prompt.`n"
            Do-It "skill a-$n" { New-Item -ItemType Directory -Force -Path (Join-Path $skillsDir "a-$n") | Out-Null; [IO.File]::WriteAllText((Join-Path $skillsDir "a-$n\SKILL.md"), $body, $utf8) }
        }
        Do-It "always-on rule -> $plug\rules\a-skill-rules.md" {
            New-Item -ItemType Directory -Force -Path (Join-Path $plug 'rules') | Out-Null
            [IO.File]::WriteAllText((Join-Path $plug 'plugin.json'), "{`n  `"name`": `"a-skill-rules`"`n}`n", $utf8)
            $rule = [IO.File]::ReadAllText((Join-Path $method 'hooks\session.md'), [Text.Encoding]::UTF8) + "`n`n" + [IO.File]::ReadAllText((Join-Path $method 'hooks\turn.md'), [Text.Encoding]::UTF8) + "`n`n" + [IO.File]::ReadAllText((Join-Path $method 'hooks\plan.md'), [Text.Encoding]::UTF8)
            [IO.File]::WriteAllText((Join-Path $plug 'rules\a-skill-rules.md'), $rule, $utf8)
        }
        if (-not $DryRun) {
            $miss = @($names | Where-Object { -not (Test-Path (Join-Path $skillsDir "a-$_\SKILL.md")) })
            if ($miss.Count) { Say "  PROBLEM: missing $($miss -join ', ')" } else { Say "  Check: $($names.Count) skills present in $skillsDir" }
        }
    }
}

# ---------- 5. the known failure patterns ----------
# The skills read and write the list at its real path in the main checkout (never the plugin's cached copy):
# ~\.a-skill\patterns-path holds that path, one line. Written for every target; left on uninstall (one harmless line).
if (($pick -contains 'claude') -or ($pick -contains 'antigravity')) {
    Say ''; Say '== Known failure patterns'
    $pp = Join-Path $home_ '.a-skill\patterns-path'
    if ($Uninstall) {
        if (Test-Path $pp) { Say "  Left in place: $pp (one line naming the pattern list; delete it by hand if you like)." }
    } else {
        $main = $null
        try { $wl = @(git -C $root worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' }); if ($LASTEXITCODE -eq 0 -and $wl.Count) { $main = $wl[0].Substring(9) } } catch {}
        $pf = if ($main) { Join-Path $main 'patterns.md' } else { $null }
        if (-not $pf -or -not (Test-Path $pf)) {
            Say "  No pointer written: $root is not a git checkout with patterns.md (for example the plugin's cached copy). Run install.ps1 from the repository."
        } else {
            $pfFwd = (Resolve-Path $pf).Path -replace '\\', '/'
            Do-It "pattern list pointer -> $pp ($pfFwd)" {
                New-Item -ItemType Directory -Force -Path (Split-Path $pp) | Out-Null
                [IO.File]::WriteAllText($pp, "$pfFwd`n", $utf8)
            }
        }
    }
}

Say ''
Say $(if ($DryRun) { 'Dry run finished. Nothing was changed.' } else { 'Done. Start a new chat (Claude Code: also reload the VS Code window) for the commands to appear.' })
