# Install The A Skill. Default: once per machine (global). Then run /A.project.start in each folder you want as a project.
#   .\install.ps1                    global: method in ~\.a, commands in ~\.claude\commands and ~\.a\commands\copilot
#   .\install.ps1 -Project <dir>     project-level: everything inside <dir> (for a repository that must carry the method)
#   -SkillsDir <dir>                 also write the commands as skills (<name>\SKILL.md) into <dir>: the skills folder of a
#                                    host that discovers skills instead of command files (hosts.md says how to find it)
# Idempotent: re-running updates the method and commands, never a project's documents or config.
#   -AutoMode yes|no                 the user's answer when the installer printed NEEDS DECISION for Claude Code's default
#                                    permission mode (a mode they set themselves); asked once, recorded in ~\.a\settings.md
param([string]$Project = "", [string]$SkillsDir = "", [ValidateSet("", "yes", "no")][string]$AutoMode = "")
$ErrorActionPreference = "Stop"
# Every text read and write is UTF-8 (no byte-order mark) by name: Windows PowerShell 5.1 would otherwise read ANSI and PowerShell 7 UTF-8.
function Read-Utf8([string]$Path) { [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) }
function Write-Utf8([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
# Where this repository is: the script's folder, or the current folder when run as a script block (managed machines).
$Src = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }
if (-not (Test-Path (Join-Path $Src "skills\core\SKILL.md"))) { throw "Run this from the cloned The-A-Skill folder (skills\core\SKILL.md not found under $Src)." }
if ($Project) {
  $Dest = (Resolve-Path $Project).Path; $Global = $false
  $SkillsRoot = ".a/skills"; $CopilotDir = Join-Path $Dest ".github\prompts"
} else {
  $Dest = $env:USERPROFILE; $Global = $true
  $SkillsRoot = (Join-Path $Dest ".a\skills") -replace "\\","/"; $CopilotDir = Join-Path $Dest ".a\commands\copilot"
}
foreach ($d in (Join-Path $Dest ".a\skills"), (Join-Path $Dest ".a\templates"), (Join-Path $Dest ".claude\commands"), $CopilotDir) {
  New-Item -ItemType Directory -Force -Path $d | Out-Null
}
Write-Host "Installing The A Skill from $Src into $Dest"

Copy-Item -Recurse -Force "$Src\skills\*"    (Join-Path $Dest ".a\skills")
Copy-Item -Recurse -Force "$Src\templates\*" (Join-Path $Dest ".a\templates")
Copy-Item -Force "$Src\install.sh","$Src\install.ps1","$Src\uninstall.sh","$Src\uninstall.ps1" (Join-Path $Dest ".a\templates")
Copy-Item -Force "$Src\registry.md"          (Join-Path $Dest ".a\registry.md")
Copy-Item -Force "$Src\VERSION"              (Join-Path $Dest ".a\VERSION")
$scope = if ($Global) { "global" } else { "project" }
$commit = "unknown"; try { $commit = (git -C $Src rev-parse HEAD 2>$null).Trim(); if (-not $commit) { $commit = "unknown" } } catch {}
"repository: https://github.com/AdarshK95/The-A-Skill`ninstalled: $(Get-Date -Format 'dd MMM yy, hh:mm tt')`nscope: $scope`ncommit: $commit" | Set-Content (Join-Path $Dest ".a\SOURCE")
if ($Global -and -not (Test-Path (Join-Path $Dest ".a\projects.md"))) { Copy-Item "$Src\templates\projects.md" (Join-Path $Dest ".a\projects.md") }
$SettingsMd = Join-Path $Dest ".a\settings.md"
if (-not (Test-Path $SettingsMd)) { Copy-Item "$Src\templates\settings.md" $SettingsMd }
# Settings a newer version adds reach an existing settings.md: each missing top-level key is inserted with its default and
# comment lines before the closing ---; a value the user set is never changed.
# ponytail: top-level keys only; a key added later under an existing block (review:) is not merged. A YAML-aware merge is the upgrade.
$have = Read-Utf8 $SettingsMd; $tpl = (Read-Utf8 "$Src\templates\settings.md") -split "`r?`n"; $add = @(); $newKeys = @(); $take = $false
foreach ($l in $tpl) {
  if ($l -match '^([a-z_]+)\s*:') { $k = $Matches[1]; $take = $have -notmatch "(?m)^$k\s*:"; if ($take) { $newKeys += $k; $add += $l } }
  elseif ($take -and $l -match '^\s+(#|[a-z_]+\s*:)') { $add += $l }
  else { $take = $false }
}
if ($add.Count) {
  $lines = $have -split "`r?`n"; $close = @(0..($lines.Count - 1) | Where-Object { $lines[$_] -match '^---\s*$' })[1]
  $ins = @("# Added by the installer ($((Read-Utf8 "$Src\VERSION").Trim())): new settings with their defaults") + $add
  $lines = if ($null -ne $close) { $lines[0..($close - 1)] + $ins + $lines[$close..($lines.Count - 1)] } else { $lines + $ins }
  Write-Utf8 $SettingsMd ($lines -join "`n")
}
$AlwaysOn = -not ((Read-Utf8 $SettingsMd) -match '(?m)^always_on\s*:\s*off\b')
Get-ChildItem (Join-Path $Dest ".claude\commands") -Filter "A.*.md" -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem $CopilotDir -Filter "A.*.prompt.md" -ErrorAction SilentlyContinue | Remove-Item -Force
Get-ChildItem "$Src\commands\claude" -Filter "A.*.md" | ForEach-Object {
  Write-Utf8 (Join-Path $Dest ".claude\commands\$($_.Name)") ((Read-Utf8 $_.FullName) -replace "\{\{SKILLS_ROOT\}\}", $SkillsRoot)
}
Get-ChildItem "$Src\commands\copilot" -Filter "A.*.prompt.md" | ForEach-Object {
  Write-Utf8 (Join-Path $CopilotDir $_.Name) ((Read-Utf8 $_.FullName) -replace "\{\{SKILLS_ROOT\}\}", $SkillsRoot)
}

# The same commands as skills (<name>\SKILL.md) for hosts that discover skills instead of command files. Every folder
# listed in .a\skills-dirs gets them, so a folder given once with -SkillsDir stays current on every later run.
# Antigravity's global skills folder is added on its own when Antigravity is on this machine.
# ponytail: the list holds absolute paths; a project-level install moved to another machine needs -SkillsDir given again there.
$SkillsDirsFile = Join-Path $Dest ".a\skills-dirs"
$SkillsDirs = @(); if (Test-Path $SkillsDirsFile) { $SkillsDirs = @((Read-Utf8 $SkillsDirsFile) -split "`r?`n" | Where-Object { $_ }) }
if ($SkillsDir) { New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null; $SkillsDirs += (Resolve-Path $SkillsDir).Path }
if ($Global -and (Test-Path (Join-Path $Dest ".gemini"))) { $SkillsDirs += (Join-Path $Dest ".gemini\config\skills") }
$SkillsDirs = @($SkillsDirs | Select-Object -Unique)
Write-Utf8 $SkillsDirsFile ((($SkillsDirs + "") -join "`n"))
foreach ($dir in $SkillsDirs) {
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  # Only folders this installer wrote are replaced; a skill of the user's own named a-something is left alone.
  Get-ChildItem $dir -Directory -Filter "a-*" | Where-Object { $f = Join-Path $_.FullName "SKILL.md"; (Test-Path $f) -and ((Read-Utf8 $f) -match "command of The A Skill") } | Remove-Item -Recurse -Force
  Get-ChildItem "$Src\commands\copilot" -Filter "A.*.prompt.md" | ForEach-Object {
    $cmd = $_.Name -replace '\.prompt\.md$', ''; $name = ($cmd -replace '[._]', '-').ToLower()
    $parts = (Read-Utf8 $_.FullName) -split '(?m)^---[ \t]*\r?\n', 3
    $desc = if ($parts[1] -match '(?m)^description:\s*"(.*)"\s*$') { $Matches[1] } else { $cmd }
    $text = "---`nname: $name`ndescription: `"$desc. The A Skill command /$($cmd): use when the user types /$cmd or $name.`"`n---`n" + (($parts[2] -replace "`r`n", "`n") -replace "\{\{SKILLS_ROOT\}\}", $SkillsRoot)
    if ($text -match "\{\{SKILLS_ROOT\}\}") { throw "$dir\$name\SKILL.md still has an unfilled {{SKILLS_ROOT}}; install incomplete." }
    New-Item -ItemType Directory -Force -Path (Join-Path $dir $name) | Out-Null
    Write-Utf8 (Join-Path $dir "$name\SKILL.md") $text
  }
}

if (Get-ChildItem (Join-Path $Dest ".claude\commands"),$CopilotDir -Filter "A.*" -File | Select-String -Pattern "{{SKILLS_ROOT}}" -List) { throw "A command file still has an unfilled {{SKILLS_ROOT}}; install incomplete." }

# On by default (global only): a pointer every message starts with, so a message with no /A.* command runs auto mode.
# ponytail: project-level installs get no hook (no path that works for every clone); their always-on block stays at the top of CLAUDE.md instead.
$HookNote = "not added (project-level install)"; $AutoNote = ""
if ($Global) {
  $Pointer = (Join-Path $Dest ".a\auto-pointer.md") -replace "\\","/"
  $PointerTemplate = Read-Utf8 "$Src\templates\auto-pointer.md"
  # The pointer is printed by a shell before every message; plain ASCII survives every shell's output encoding.
  # ponytail: only the template is checked; a non-ASCII user folder name can still show garbled in the path on Windows PowerShell 5.1 (cosmetic; the instructions stay readable).
  if ($PointerTemplate -match '[^\x00-\x7F]') { throw "templates\auto-pointer.md has non-ASCII characters; the hook output would be garbled on some shells." }
  $PointerText = ($PointerTemplate -replace "\{\{SKILLS_ROOT\}\}", $SkillsRoot) -replace "\{\{VERSION\}\}", (Read-Utf8 "$Src\VERSION").Trim()
  Write-Utf8 $Pointer $PointerText
  # The /clear text (handoff tasks), printed by a SessionStart hook with matcher clear: same command, other file name.
  $ClearTemplate = Read-Utf8 "$Src\templates\clear-pointer.md"
  if ($ClearTemplate -match '[^\x00-\x7F]') { throw "templates\clear-pointer.md has non-ASCII characters; the hook output would be garbled on some shells." }
  Write-Utf8 (Join-Path $Dest ".a\clear-pointer.md") ($ClearTemplate -replace "\{\{SKILLS_ROOT\}\}", $SkillsRoot)
  $CopilotInstr = Join-Path $Dest ".copilot\instructions"
  New-Item -ItemType Directory -Force -Path $CopilotInstr | Out-Null
  $CopilotFile = Join-Path $CopilotInstr "a-skill.instructions.md"
  if ($AlwaysOn) { Write-Utf8 $CopilotFile "---`napplyTo: '**'`ndescription: The A Skill is the default workflow`n---`n`n$PointerText" } else { Remove-Item -Force $CopilotFile -ErrorAction SilentlyContinue }
  # Antigravity (only when it is on this machine): the same pointer as an always-on rule, in a plugin folder of its own
  # so nothing of the user's is touched and uninstall removes one folder.
  $AgyPlugin = Join-Path $Dest ".gemini\config\plugins\a-skill"; $AgyNote = ""
  if (Test-Path (Join-Path $Dest ".gemini")) {
    if ($AlwaysOn) {
      New-Item -ItemType Directory -Force -Path (Join-Path $AgyPlugin "rules") | Out-Null
      Write-Utf8 (Join-Path $AgyPlugin "plugin.json") "{`n  `"name`": `"a-skill`"`n}`n"
      Write-Utf8 (Join-Path $AgyPlugin "rules\a-skill.md") "---`ntrigger: always_on`n---`n`n$PointerText"
      $AgyNote = Join-Path $AgyPlugin "rules\a-skill.md"
    } else { Remove-Item -Recurse -Force $AgyPlugin -ErrorAction SilentlyContinue; $AgyNote = "off (always_on: off)" }
  }
  # The hook names its shell: PowerShell exists on every Windows machine, Git Bash may not. Exits 0 either way;
  # a missing pointer says so on every message instead of switching the skill off silently.
  $HookCmd = "`$p = '$Pointer'; if (Test-Path -LiteralPath `$p) { Get-Content -LiteralPath `$p -Raw } else { 'The A Skill: pointer file missing (' + `$p + '). Run /A.skill.repair.' }"
  # Merge the hook into ~/.claude/settings.json. Never print that file: it can hold tokens.
  $Settings = Join-Path $Dest ".claude\settings.json"
  New-Item -ItemType Directory -Force -Path (Split-Path $Settings) | Out-Null
  try {
    $raw = if (Test-Path $Settings) { Read-Utf8 $Settings } else { "" }
    # PowerShell 7 parses // and /* */ comments and would drop them on write-back: leave such a file alone.
    # ponytail: catches comments that start a line, not ones trailing a value; a strict JSON parser is the upgrade.
    if ($raw -match '(?m)^\s*(//|/\*)') { throw "settings.json has comments" }
    $s = if ([string]::IsNullOrWhiteSpace($raw)) { [pscustomobject]@{} } else { $raw | ConvertFrom-Json }
    if (Test-Path $Settings) { Copy-Item -Force $Settings "$Settings.bak-a-skill" }
    if (-not $s.PSObject.Properties['hooks']) { $s | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{}) }
    $groups = @()
    foreach ($g in @($s.hooks.UserPromptSubmit)) {   # drop an older A Skill hook, keep everything else
      if ($null -eq $g) { continue }
      $kept = @(@($g.hooks) | Where-Object { $_ -and ("$($_.command)" -notlike "*auto-pointer.md*") })
      if ($kept.Count) { $g.hooks = $kept; $groups += $g }
    }
    if ($AlwaysOn) { $groups += [pscustomobject]@{ hooks = @([pscustomobject]@{ type = "command"; shell = "powershell"; command = $HookCmd }) } }
    if ($groups.Count) {
      if ($s.hooks.PSObject.Properties['UserPromptSubmit']) { $s.hooks.UserPromptSubmit = $groups } else { $s.hooks | Add-Member -NotePropertyName UserPromptSubmit -NotePropertyValue $groups }
    } else { $s.hooks.PSObject.Properties.Remove('UserPromptSubmit') }
    $ss = @()
    foreach ($g in @($s.hooks.SessionStart)) {   # the same for the /clear hook
      if ($null -eq $g) { continue }
      $kept = @(@($g.hooks) | Where-Object { $_ -and ("$($_.command)" -notlike "*clear-pointer.md*") })
      if ($kept.Count) { $g.hooks = $kept; $ss += $g }
    }
    if ($AlwaysOn) { $ss += [pscustomobject]@{ matcher = "clear"; hooks = @([pscustomobject]@{ type = "command"; shell = "powershell"; command = $HookCmd.Replace("auto-pointer.md", "clear-pointer.md") }) } }
    if ($ss.Count) {
      if ($s.hooks.PSObject.Properties['SessionStart']) { $s.hooks.SessionStart = $ss } else { $s.hooks | Add-Member -NotePropertyName SessionStart -NotePropertyValue $ss }
    } else { $s.hooks.PSObject.Properties.Remove('SessionStart') }
    if (-not @($s.hooks.PSObject.Properties).Count) { $s.PSObject.Properties.Remove('hooks') }
    # Claude Code's default permission mode, per auto_permission_mode in settings.md. settings.json cannot hold a comment, so
    # what the A Skill did, or that the user said no, is recorded in settings.md (auto_permission_state) for the next run.
    # Same rules as templates/settings_hook.py (used by install.sh); keep the two in step.
    $md = Read-Utf8 $SettingsMd
    $amOn = $md -notmatch '(?m)^auto_permission_mode\s*:\s*off\b'
    $amState = if ($md -match '(?m)^auto_permission_state\s*:\s*([^\s#]+)') { $Matches[1] } else { "none" }
    $perms = if ($s.PSObject.Properties['permissions'] -and $s.permissions -is [System.Management.Automation.PSCustomObject]) { $s.permissions } else { $null }
    $cur = if ($perms -and $perms.PSObject.Properties['defaultMode']) { $perms.defaultMode } else { $null }
    $dis = ($perms -and $perms.PSObject.Properties['disableAutoMode']) -or [bool]$s.PSObject.Properties['disableAutoMode']
    $owned = $amState.StartsWith("set:"); $was = if ($owned) { $amState.Substring(4) } else { "" }
    $today = Get-Date -Format 'dd MMM yy'; $newState = $null
    $setAuto = {
      if (-not $s.PSObject.Properties['permissions']) { $s | Add-Member -NotePropertyName permissions -NotePropertyValue ([pscustomobject]@{}) }
      $s.permissions | Add-Member -Force -NotePropertyName defaultMode -NotePropertyValue "auto"
      $s.permissions.PSObject.Properties.Remove('disableAutoMode'); $s.PSObject.Properties.Remove('disableAutoMode')
    }
    $putBack = {
      $base, $d = $was -split '\+', 2
      if ($base -eq "unset") { $s.permissions.PSObject.Properties.Remove('defaultMode') } else { $s.permissions.defaultMode = $base }
      if ($d) { $s.permissions | Add-Member -Force -NotePropertyName disableAutoMode -NotePropertyValue "disable" }
      if (-not @($s.permissions.PSObject.Properties).Count) { $s.PSObject.Properties.Remove('permissions') }
    }
    if (-not $amOn) {
      if ($owned -and $cur -eq "auto") { . $putBack; $AutoNote = "auto_permission_mode is off: put back what was there before ($was)" }
      else { $AutoNote = "auto_permission_mode is off in settings.md: not touched" }
      if ($owned) { $newState = @("none", "auto_permission_mode is off; the A Skill no longer manages this") }
    } elseif ($amState -eq "declined") { $AutoNote = "left as it is: you said no earlier (recorded in settings.md; no reminders)" }
    elseif ($cur -eq "auto" -and -not $dis) { $AutoNote = "already auto" + $(if ($owned) { " (set by the A Skill)" } else { "" }) }
    elseif ($owned) {
      $AutoNote = "left as it is: changed after the A Skill set auto; recorded so it is never asked about"
      $newState = @("declined", "changed by the user after the A Skill set auto; seen $today; left alone, no reminders")
    } elseif ($null -eq $cur -and -not $dis) {
      . $setAuto; $AutoNote = "set to auto (it was not set; uninstall or auto_permission_mode: off removes it again)"
      $newState = @("set:unset", "the A Skill set defaultMode auto on $today; uninstall puts back: unset")
    } else {
      $prev = if ($null -ne $cur) { "$cur" } else { "unset" }
      $shown = "'$prev'" + $(if ($dis) { " and auto mode turned off (disableAutoMode)" } else { "" })
      if ($prev -notmatch '^[A-Za-z]+$') { $AutoNote = "left as it is: defaultMode holds an unrecognised value" }
      elseif ($AutoMode -eq "yes") {
        . $setAuto; $was = $prev + $(if ($dis) { "+disable" } else { "" })
        $AutoNote = "set to auto (was $shown; uninstall or auto_permission_mode: off puts that back)"
        $newState = @("set:$was", "the A Skill set defaultMode auto on $today with the user's yes; uninstall puts back: $was")
      } elseif ($AutoMode -eq "no") {
        $AutoNote = "left as it is; recorded in settings.md that you said no, so this is never asked again"
        $newState = @("declined", "asked $today, the user said no; the A Skill leaves this alone, no reminders")
      } else { $AutoNote = "NEEDS DECISION: Claude Code's default permission mode is $shown. Agents: ask the user once whether to switch it to auto, then re-run the installer with -AutoMode yes or -AutoMode no (install.sh: --auto-mode)" }
    }
    Write-Utf8 $Settings ($s | ConvertTo-Json -Depth 100)
    if ($newState) {
      $line = "auto_permission_state: $($newState[0])   # $($newState[1])"
      Write-Utf8 $SettingsMd ([regex]::Replace($md, '(?m)^auto_permission_state[ \t]*:[^\r\n]*', { param($m) $line }))
    }
    $HookNote = if ($AlwaysOn) { "added (UserPromptSubmit, and SessionStart for /clear, in $Settings; backup $Settings.bak-a-skill)" } else { "removed: always_on is off in $SettingsMd" }
  } catch { $HookNote = "NOT added: $Settings could not be read as JSON (left untouched); add it by hand (SETUP.md)"; $AutoNote = "not checked: settings.json is not plain JSON (left untouched)" }
}
# Projects that need /A.project.repair - only those are named; a healthy project is not mentioned.
# Same checks as templates/project_check.py (used by install.sh); keep the two in step.
$Repair = @()
$Index = Join-Path $Dest ".a\projects.md"
if ($Global -and (Test-Path $Index)) {
  $tplKeys = @([regex]::Matches((Read-Utf8 "$Src\templates\project.md"), '(?m)^([a-z_]+):') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
  $blockTpl = ((Read-Utf8 "$Src\templates\always-on.md") -replace '\s+', ' ').Trim()
  $blockParts = [regex]::Escape($blockTpl) -split [regex]::Escape([regex]::Escape('{{skills_root}}'))
  $blockRx = '^' + $blockParts[0] + '(.+?)' + (($blockParts | Select-Object -Skip 1) -join '.+?') + '$'   # group 1: the skills path
  foreach ($row in ((Read-Utf8 $Index) -split "`r?`n")) {
    $cells = @($row.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
    if (-not $row.StartsWith('|') -or $cells.Count -lt 2 -or $cells[1] -notmatch '^([A-Za-z]:[\\/]|/|~)') { continue }
    $name = $cells[0]; $path = $cells[1]; $found = @()
    $cfgFile = Join-Path $path ".a\project.md"
    if (-not (Test-Path $cfgFile)) { $Repair += "  $name ($path): no .a/project.md there any more (moved or deleted?); see /A.project.list"; continue }
    $cfg = Read-Utf8 $cfgFile
    $miss = @($tplKeys | Where-Object { $cfg -notmatch "(?m)^$_\s*:" })
    if ($miss.Count) { $found += "config lacks $($miss -join ', ')" }
    $names = if ($cfg -match '(?m)^always_on_files\s*:\s*(.+)$') { @($Matches[1].Split(',') | ForEach-Object { $_.Trim() }) } else { @('CLAUDE.md', 'AGENTS.md', '.github/copilot-instructions.md') }
    $withBlock = @($names | ForEach-Object { Join-Path $path $_ } | Where-Object { (Test-Path $_) -and ((Read-Utf8 $_) -match 'A-skill: begin') })
    if (-not $withBlock.Count) { $found += "no always-on block in $($names -join ', ')" }
    foreach ($f in $withBlock) {
      $t = Read-Utf8 $f; $leaf = Split-Path $f -Leaf
      if (-not ($t -replace '(?s)\A---\r?\n.*?\r?\n---\r?\n', '').TrimStart().StartsWith('<!-- A-skill: begin')) { $found += "always-on block not at the top of $leaf" }
      $span = [regex]::Match($t, '(?s)<!-- A-skill: begin.*?A-skill: end -->')
      if ($span.Success -and (($span.Value -replace '\s+', ' ').Trim() -notmatch $blockRx)) { $found += "always-on block in $leaf is from an older version" }
      elseif ($span.Success) {
        $sk = $Matches[1]; $skFull = if ($sk.StartsWith('~')) { $HOME + $sk.Substring(1) } elseif ([IO.Path]::IsPathRooted($sk)) { $sk } else { Join-Path $path $sk }
        if (-not (Test-Path (Join-Path $skFull 'core\SKILL.md'))) { $found += "always-on block in $leaf points at $sk, which has no core/SKILL.md" }
      }
    }
    $old = @('page_build.py', 'map_build.py' | Where-Object { Test-Path (Join-Path $path ".a\scripts\$_") })
    if ($old.Count) { $found += "old copies of the A Skill's helper scripts in .a/scripts/ ($($old -join ', '); they now run from the install)" }
    if ($found.Count) { $Repair += "  $name ($path): $($found -join '; ')" }
  }
}
$Detected = "PowerShell $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor) ($($PSVersionTable.PSEdition)); Python: not needed" + $(if ($Global) { "; hook shell: powershell" } else { "" })
$nSkills  = (Get-ChildItem (Join-Path $Dest ".a\skills") -Recurse -Filter *.md -File).Count
$nClaude  = (Get-ChildItem (Join-Path $Dest ".claude\commands") -Filter "A.*.md" -File).Count
$nCopilot = (Get-ChildItem $CopilotDir -Filter "A.*.prompt.md" -File).Count
$ver = (Get-Content (Join-Path $Dest ".a\VERSION")).Trim()
Write-Host "Installed (version $ver, commit $($commit.Substring(0, [Math]::Min(7, $commit.Length)))):"
Write-Host "  $Dest\.a\skills                  $nSkills files   (the skills; the method folder is $Dest\.a)"
Write-Host "  $Dest\.claude\commands\A.*.md    $nClaude files   (Claude Code: /A.plan, /A.show, ...)"
Write-Host "  $CopilotDir\A.*.prompt.md       $nCopilot files   (Copilot in VS Code)"
foreach ($dir in $SkillsDirs) { Write-Host "  $dir\a-*\SKILL.md       $(@(Get-ChildItem $dir -Directory -Filter 'a-*').Count) folders   (the commands as skills: /A.plan is a-plan)" }
Write-Host "  On by default (auto mode every message): Claude Code hook $HookNote"
Write-Host "  Detected: $Detected"
if ($Global) { Write-Host "                                   Copilot: $(if ($AlwaysOn) { "$CopilotInstr\a-skill.instructions.md" } else { 'off (always_on: off)' })" }
if ($Global -and $AgyNote) { Write-Host "                                   Antigravity: $AgyNote" }
if ($Global -and $AutoNote) { Write-Host "  Claude Code default permission mode (auto_permission_mode): $AutoNote" }
if ($newKeys.Count) { Write-Host "  New settings added to $SettingsMd with their defaults: $($newKeys -join ', ')" }
Write-Host ""
if ($Global) {
  Write-Host "INSTALLATION COMPLETE. The A Skill $ver is installed for this machine (global)."
  Write-Host ""
  Write-Host "To check it is active in any agent: start a NEW chat and ask `"Is the A Skill active?`""
  Write-Host "  The reply must start with: A Skill $ver active. Anything else means that agent is not loading it (SETUP.md, Verify)."
  Write-Host "  Another agent (Cursor, OpenCode, Codex, ...): see $Dest\.a\skills\core\references\hosts.md, then re-run with -SkillsDir <its skills folder>."
  Write-Host ""
  Write-Host "To see the /A.* shortcuts in VS Code (Copilot), two steps remain:"
  Write-Host "  1. Settings -> chat.promptFilesLocations -> add: $CopilotDir"
  Write-Host "  2. Developer: Reload Window"
  Write-Host "  3. The IDE will ask before reading the method files (they live in $Dest\.a, outside your workspace)."
  Write-Host "     Agents: follow $Dest\.a\skills\core\references\ide-permissions.md - search the IDE settings for a permanent"
  Write-Host "     allowance first; if none, test the prompt once with the user; if still nothing permanent, offer a local mirror of the method inside the workspace. Ask before each change."
  Write-Host "Claude Code needs nothing. (Agents: ask the user for approval, do 1 and 2, confirm /A.help appears, then do 3.)"
  Write-Host ""
  Write-Host "The skill remembers work PER PROJECT: in any folder you want to work in, run /A.project.start once."
  Write-Host "Everything done there (board, logs, decisions) becomes that project's memory, separate from every other project. /A.project.list shows them all."
  if ($Repair.Count) {
    Write-Host ""
    Write-Host "PROJECTS TO BRING UP TO DATE - open each one and run /A.project.repair (it shows what it will change and asks first):"
    $Repair | ForEach-Object { Write-Host $_ }
  }
} else {
  Write-Host "This was a PROJECT-LEVEL install into $Dest`: the commands are read from this folder, so it must be the workspace root for them to appear (the global install has no such limit)."
  Write-Host "Open this folder, start a new chat, and run /A.project.start (required; nothing is remembered without it)."
}
