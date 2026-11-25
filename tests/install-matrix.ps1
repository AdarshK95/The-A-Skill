# Installer matrix for the on-by-default hook. Runs the real install.ps1 / uninstall.ps1 against throwaway
# home folders and checks every case a machine can be in, other hosts included (Antigravity present, a skills
# folder given by hand). Run it with BOTH Windows PowerShell and PowerShell 7:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\install-matrix.ps1
#   pwsh -NoProfile -File tests\install-matrix.ps1
# Exit code 0 = every check passed. Never touches the real ~\.claude.
$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
$Ver = "$($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"
$Root = Join-Path ([IO.Path]::GetTempPath()) "a-install-matrix-$PID"
$Fail = 0
function Check([string]$Name, [bool]$Ok) { if ($Ok) { Write-Host "ok   $Name" } else { Write-Host "FAIL $Name"; $script:Fail++ } }
function Read-Utf8([string]$Path) { [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) }
function Write-Utf8([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function Get-OurHooks($s) { @(@($s.hooks.UserPromptSubmit) | ForEach-Object { @($_.hooks) } | Where-Object { $_ -and "$($_.command)" -like "*auto-pointer.md*" }) }
function Get-ClearHooks($s) { @(@($s.hooks.SessionStart) | Where-Object { $_ -and $_.matcher -eq "clear" } | ForEach-Object { @($_.hooks) } | Where-Object { $_ -and "$($_.command)" -like "*clear-pointer.md*" }) }
function Invoke-Hook($h) {   # run the hook the way Claude Code does: the named shell, the command as written
  # "powershell" may mean Windows PowerShell or PowerShell 7 depending on the host, so every one present must pass.
  $exes = if ($h.shell -eq "powershell") { @("powershell", "pwsh") | Where-Object { Get-Command $_ -ErrorAction SilentlyContinue } } else { @("bash") }
  foreach ($exe in $exes) {
    if ($exe -eq "bash") { $out = & bash -c $h.command 2>&1 } else { $out = & $exe -NoProfile -Command $h.command 2>&1 }
    @{ Exe = $exe; Out = ($out | Out-String); Code = $LASTEXITCODE }
  }
}
$Unicode = "caf$([char]0xE9) $([char]0x65E5)$([char]0x672C) $([char]0x2014)"   # e-acute, two CJK characters, an em dash: must survive install and uninstall
$Cases = [ordered]@{
  "missing settings.json" = $null
  "empty settings.json"   = ""
  "settings with other hook, token, non-English text" = "{`"env`":{`"FAKE_TOKEN`":`"keep-me`",`"NOTE`":`"$Unicode`"},`"hooks`":{`"UserPromptSubmit`":[{`"hooks`":[{`"type`":`"command`",`"command`":`"echo other`"}]}],`"SessionStart`":[{`"matcher`":`"clear`",`"hooks`":[{`"type`":`"command`",`"command`":`"echo mine`"}]}]}}"
  "settings that is not plain JSON" = "// a comment`n{`"env`":{}}"
}
Write-Host "install-matrix on PowerShell $Ver ($($PSVersionTable.PSEdition))"
$OldProfile = $env:USERPROFILE
try {
  foreach ($case in $Cases.Keys) {
    $H = Join-Path $Root ($case -replace '[^a-z]', '')
    New-Item -ItemType Directory -Force (Join-Path $H ".claude") | Out-Null
    $SetPath = Join-Path $H ".claude\settings.json"
    if ($null -ne $Cases[$case]) { Write-Utf8 $SetPath $Cases[$case] }
    $before = if (Test-Path $SetPath) { Read-Utf8 $SetPath } else { $null }
    $env:USERPROFILE = $H
    $log = (& "$Repo\install.ps1" *>&1 | Out-String -Width 4096) + (& "$Repo\install.ps1" *>&1 | Out-String -Width 4096)   # twice: must not duplicate
    $env:USERPROFILE = $OldProfile
    $pointer = Join-Path $H ".a\auto-pointer.md"
    Check "[$case] pointer is plain ASCII" (-not ((Read-Utf8 $pointer) -match '[^\x00-\x7F]'))
    if ($case -like "*not plain JSON*") {
      Check "[$case] settings left byte-for-byte untouched" ((Read-Utf8 $SetPath) -eq $before)
      Check "[$case] installer says NOT added" ($log -match "NOT added")
      continue
    }
    $obj = (Read-Utf8 $SetPath) | ConvertFrom-Json
    $ours = @(Get-OurHooks $obj)
    Check "[$case] exactly one A Skill hook after two installs" ($ours.Count -eq 1)
    Check "[$case] hook names its shell" ($ours[0].shell -eq "powershell")
    $r = Invoke-Hook $ours[0]
    Check "[$case] hook prints the pointer, exit 0" (($r.Out -match "^The A Skill is the default workflow") -and $r.Code -eq 0)
    Check "[$case] hook output is plain ASCII" (-not ($r.Out -match '[^\x00-\x7F]'))
    $clr = @(Get-ClearHooks $obj)
    Check "[$case] exactly one /clear hook after two installs, with its shell" (($clr.Count -eq 1) -and ($clr[0].shell -eq "powershell"))
    foreach ($r in Invoke-Hook $clr[0]) { Check "[$case] /clear hook in $($r.Exe) prints the clear pointer, plain ASCII, exit 0" (($r.Out -match "^The A Skill: this chat started after /clear") -and -not ($r.Out -match '[^\x00-\x7F]') -and -not ($r.Out -match '\{\{') -and $r.Code -eq 0) }
    if ($case -like "*other hook*") {
      Check "[$case] other hook kept" (@(@($obj.hooks.UserPromptSubmit) | ForEach-Object { @($_.hooks) } | Where-Object { $_.command -eq "echo other" }).Count -eq 1)
      Check "[$case] token kept" ($obj.env.FAKE_TOKEN -eq "keep-me")
      Check "[$case] non-English text intact" ($obj.env.NOTE -eq $Unicode)
      Check "[$case] the user's own SessionStart hook kept" (@(@($obj.hooks.SessionStart) | ForEach-Object { @($_.hooks) } | Where-Object { $_.command -eq "echo mine" }).Count -eq 1)
    }
    Check "[$case] Claude Code default mode set to auto, recorded as set by the A Skill" (($obj.permissions.defaultMode -eq "auto") -and ((Read-Utf8 (Join-Path $H ".a\settings.md")) -match "(?m)^auto_permission_state: set:unset "))
    Rename-Item $pointer "auto-pointer.md.hidden"
    foreach ($r in Invoke-Hook $ours[0]) { Check "[$case] pointer missing: hook in $($r.Exe) says so, exit 0" (($r.Out -match "pointer file missing") -and $r.Code -eq 0) }
    Rename-Item "$pointer.hidden" "auto-pointer.md"
    $env:USERPROFILE = $H
    & "$H\.a\templates\uninstall.ps1" -Yes *>&1 | Out-Null
    $env:USERPROFILE = $OldProfile
    $obj = (Read-Utf8 $SetPath) | ConvertFrom-Json
    Check "[$case] uninstall removes the hook" (@(Get-OurHooks $obj).Count -eq 0)
    Check "[$case] uninstall removes the /clear hook and its text" ((@(Get-ClearHooks $obj).Count -eq 0) -and -not (Test-Path (Join-Path $H ".a\clear-pointer.md")))
    Check "[$case] uninstall removes the default mode it set" (-not ($obj.PSObject.Properties['permissions']))
    Check "[$case] uninstall removes pointer and Copilot file" (-not (Test-Path $pointer) -and -not (Test-Path (Join-Path $H ".copilot\instructions\a-skill.instructions.md")))
    if ($case -like "*other hook*") { Check "[$case] after uninstall: other hook, token, non-English text intact" (($obj.env.NOTE -eq $Unicode) -and ($obj.env.FAKE_TOKEN -eq "keep-me") -and (@($obj.hooks.UserPromptSubmit).Count -eq 1) -and (@($obj.hooks.SessionStart).Count -eq 1)) }
  }
  # --- Claude Code's default permission mode (auto_permission_mode): a mode the user set is changed only on their yes,
  # asked once; a no is recorded so it is never asked again; uninstall and off put back what the A Skill replaced.
  $mode = { param($h) $o = (Read-Utf8 (Join-Path $h ".claude\settings.json")) | ConvertFrom-Json; if ($o.PSObject.Properties['permissions']) { $o.permissions } else { $null } }
  $state = { param($h) if ((Read-Utf8 (Join-Path $h ".a\settings.md")) -match '(?m)^auto_permission_state\s*:\s*([^\s#]+)') { $Matches[1] } }
  $run = { param($h, $a) if (-not $a) { $a = @{} }; $env:USERPROFILE = $h; try { & "$Repo\install.ps1" @a *>&1 | Out-String -Width 4096 } finally { $env:USERPROFILE = $OldProfile } }
  $unin = { param($h) $env:USERPROFILE = $h; try { & "$h\.a\templates\uninstall.ps1" -Yes *>&1 | Out-Null } finally { $env:USERPROFILE = $OldProfile } }
  $newHome = { param($n, $json) $h = Join-Path $Root "am-$n"; New-Item -ItemType Directory -Force (Join-Path $h ".claude") | Out-Null; if ($json) { Write-Utf8 (Join-Path $h ".claude\settings.json") $json }; $h }
  $h = & $newHome "plan" '{"permissions":{"defaultMode":"plan"}}'
  $log = & $run $h
  Check "[auto mode] a mode the user set is kept and the installer asks" (((& $mode $h).defaultMode -eq "plan") -and ($log -match "NEEDS DECISION: .*'plan'"))
  $log = & $run $h @{ AutoMode = "no" }
  Check "[auto mode] answer no: kept, recorded with a no-reminders note" (((& $mode $h).defaultMode -eq "plan") -and ((& $state $h) -eq "declined") -and ((Read-Utf8 (Join-Path $h ".a\settings.md")) -match "user said no.*no reminders") -and ($log -match "never asked again"))
  $log = & $run $h
  Check "[auto mode] after a no, the next update does not ask again" ((-not ($log -match "NEEDS DECISION")) -and ((& $mode $h).defaultMode -eq "plan"))
  $h = & $newHome "yes" '{"permissions":{"defaultMode":"acceptEdits","disableAutoMode":"disable"},"env":{"FAKE_TOKEN":"keep-me"}}'
  $log = & $run $h
  Check "[auto mode] auto mode turned off by the user: asks, names it" (($log -match "NEEDS DECISION: .*disableAutoMode") -and ((& $mode $h).disableAutoMode -eq "disable"))
  & $run $h @{ AutoMode = "yes" } | Out-Null
  $p = & $mode $h
  Check "[auto mode] answer yes: auto, turn-off removed, old values recorded, token kept" (($p.defaultMode -eq "auto") -and -not $p.PSObject.Properties['disableAutoMode'] -and ((& $state $h) -eq "set:acceptEdits+disable") -and ((((Read-Utf8 (Join-Path $h ".claude\settings.json")) | ConvertFrom-Json).env.FAKE_TOKEN) -eq "keep-me"))
  & $unin $h; $p = & $mode $h
  Check "[auto mode] uninstall puts back the user's mode and turn-off, record reset" (($p.defaultMode -eq "acceptEdits") -and ($p.disableAutoMode -eq "disable") -and ((& $state $h) -eq "none"))
  $h = & $newHome "off" $null
  & $run $h | Out-Null
  $md = Join-Path $h ".a\settings.md"; Write-Utf8 $md ((Read-Utf8 $md) -replace "(?m)^auto_permission_mode\s*:\s*on", "auto_permission_mode: off")
  $log = & $run $h
  Check "[auto mode] switched off after the A Skill set it: put back, record reset" (($null -eq (& $mode $h)) -and ((& $state $h) -eq "none") -and ($log -match "put back"))
  & $run $h | Out-Null
  Check "[auto mode] off: never set on a later install" ($null -eq (& $mode $h))
  $h = & $newHome "changed" $null
  & $run $h | Out-Null
  Write-Utf8 (Join-Path $h ".claude\settings.json") ((Read-Utf8 (Join-Path $h ".claude\settings.json")) -replace '"auto"', '"plan"')
  $log = & $run $h
  Check "[auto mode] changed by the user after the A Skill set it: left alone, never asked" (((& $mode $h).defaultMode -eq "plan") -and ((& $state $h) -eq "declined") -and -not ($log -match "NEEDS DECISION"))
  & $unin $h
  Check "[auto mode] uninstall leaves a mode the user changed" ((& $mode $h).defaultMode -eq "plan")
  $h = & $newHome "own" '{"permissions":{"defaultMode":"auto"}}'
  & $run $h | Out-Null; & $unin $h
  Check "[auto mode] auto the user set themselves survives uninstall" (((& $mode $h).defaultMode -eq "auto") -and ((& $state $h) -eq "none"))
  # --- the machine: settings from an older version, always_on, and which projects need /A.project.repair
  $H = Join-Path $Root "machine"; New-Item -ItemType Directory -Force (Join-Path $H ".a") | Out-Null
  $SetMd = Join-Path $H ".a\settings.md"
  Write-Utf8 $SetMd "---`n# old settings`nverbosity: normal          # the user's own value`nreview:`n  auto_tier: on`n---`n`n# About this file`n"
  $proj = { param($n) $p = Join-Path $H $n; New-Item -ItemType Directory -Force (Join-Path $p ".a") | Out-Null; $p }
  $healthy = & $proj "healthy"; $stale = & $proj "stale"; $gone = Join-Path $H "gone"; $moved = & $proj "moved"
  Write-Utf8 (Join-Path $moved ".a\project.md") (Read-Utf8 "$Repo\templates\project.md")
  Write-Utf8 (Join-Path $moved "CLAUDE.md") ((Read-Utf8 "$Repo\templates\always-on.md") -replace '\{\{skills_root\}\}', 'C:/x/.a/skills')
  Write-Utf8 (Join-Path $healthy ".a\project.md") (Read-Utf8 "$Repo\templates\project.md")
  Write-Utf8 (Join-Path $healthy "CLAUDE.md") (((Read-Utf8 "$Repo\templates\always-on.md") -replace '\{\{skills_root\}\}', (Join-Path $H ".a\skills").Replace('\', '/')) + "`n# the project's own rules`n")
  Write-Utf8 (Join-Path $stale ".a\project.md") "---`nproject_name: stale`ndocs_root: docs/`n---`n"
  Write-Utf8 (Join-Path $stale "CLAUDE.md") "# the project's own rules`n`n<!-- A-skill: begin (managed by /A.project.start) -->`nan old block`n<!-- A-skill: end -->`n"
  New-Item -ItemType Directory -Force (Join-Path $stale ".a\scripts") | Out-Null; Write-Utf8 (Join-Path $stale ".a\scripts\map_build.py") "# old copy`n"
  Write-Utf8 (Join-Path $H ".a\projects.md") "| Project | Path |`n| --- | --- |`n| healthy | $healthy |`n| stale | $stale |`n| gone | $gone |`n| moved | $moved |`n"
  $env:USERPROFILE = $H
  $log = & "$Repo\install.ps1" *>&1 | Out-String -Width 4096
  $env:USERPROFILE = $OldProfile
  $set = Read-Utf8 $SetMd; $front = ($set -split "(?m)^---\s*$")[1]
  Check "[machine] new settings keys added inside the front matter" (($front -match "(?m)^always_on\s*:") -and ($front -match "(?m)^pages_server\s*:"))
  Check "[machine] the user's own setting value kept" ($set -match "(?m)^verbosity: normal")
  Check "[machine] installer says which settings it added" ($log -match "New settings added .*always_on")
  Check "[machine] stale project named with its findings" (($log -match "stale \(.*config lacks") -and ($log -match "always-on block not at the top of CLAUDE.md") -and ($log -match "older version") -and ($log -match "old copies of the A Skill's helper scripts"))
  Check "[machine] missing project folder named" ($log -match "gone \(.*no .a/project.md there any more")
  Check "[machine] project whose block points at a missing skills folder named" ($log -match "moved \(.*points at C:/x/\.a/skills, which has no core/SKILL\.md")
  Check "[machine] healthy project not mentioned" (-not ($log -match "  healthy \("))
  Write-Utf8 $SetMd ((Read-Utf8 $SetMd) -replace "(?m)^always_on\s*:\s*on", "always_on: off")
  $env:USERPROFILE = $H; & "$Repo\install.ps1" *>&1 | Out-Null; $env:USERPROFILE = $OldProfile
  $sj = Join-Path $H ".claude\settings.json"
  Check "[machine] always_on off: no /clear hook" (-not (Test-Path $sj) -or @(Get-ClearHooks ((Read-Utf8 $sj) | ConvertFrom-Json)).Count -eq 0)
  Check "[machine] always_on off: no A Skill hook, no Copilot file" ((-not (Test-Path $sj) -or @(Get-OurHooks ((Read-Utf8 $sj) | ConvertFrom-Json)).Count -eq 0) -and -not (Test-Path (Join-Path $H ".copilot\instructions\a-skill.instructions.md")))
  Write-Utf8 $SetMd ((Read-Utf8 $SetMd) -replace "(?m)^always_on\s*:\s*off", "always_on: on")
  $env:USERPROFILE = $H; & "$Repo\install.ps1" *>&1 | Out-Null; $env:USERPROFILE = $OldProfile
  Check "[machine] always_on back on: one /clear hook" (@(Get-ClearHooks ((Read-Utf8 $sj) | ConvertFrom-Json)).Count -eq 1)
  Check "[machine] always_on back on: hook and Copilot file back" ((@(Get-OurHooks ((Read-Utf8 $sj) | ConvertFrom-Json)).Count -eq 1) -and (Test-Path (Join-Path $H ".copilot\instructions\a-skill.instructions.md")))
  # --- other hosts: Antigravity on the machine, a skills folder given by hand, a skill of the user's own named a-*
  $H = Join-Path $Root "hosts"; $Agy = Join-Path $H ".gemini\config"; $Own = Join-Path $Agy "skills\a-mine"; $Extra = Join-Path $H "other host\skills"
  New-Item -ItemType Directory -Force $Own, (Join-Path $H ".claude") | Out-Null
  Write-Utf8 (Join-Path $Own "SKILL.md") "---`nname: a-mine`ndescription: a skill the user wrote`n---`n"
  $Sub = Join-Path $H ".a\subskills"; New-Item -ItemType Directory -Force (Join-Path $Sub "demo") | Out-Null
  Write-Utf8 (Join-Path $Sub "demo\SKILL.md") "a plug-in skill the user added"; Write-Utf8 (Join-Path $Sub "INDEX.md") "| demo | listed |"
  $subSame = { ((Read-Utf8 (Join-Path $Sub "demo\SKILL.md")) -eq "a plug-in skill the user added") -and ((Read-Utf8 (Join-Path $Sub "INDEX.md")) -eq "| demo | listed |") -and (@(Get-ChildItem $Sub).Count -eq 2) }
  $nCmds = @(Get-ChildItem "$Repo\commands\copilot" -Filter "A.*.prompt.md").Count
  $version = [regex]::Escape((Read-Utf8 "$Repo\VERSION").Trim())
  $env:USERPROFILE = $H
  $log = (& "$Repo\install.ps1" -SkillsDir $Extra *>&1 | Out-String -Width 4096) + (& "$Repo\install.ps1" *>&1 | Out-String -Width 4096)   # second run without the option: the folder is remembered
  $env:USERPROFILE = $OldProfile
  $method = [regex]::Escape(((Join-Path $H ".a\skills") -replace "\\", "/"))
  foreach ($d in (Join-Path $Agy "skills"), $Extra) {
    Check "[hosts] one skill folder per command in $d" (@(Get-ChildItem $d -Directory -Filter "a-*" | Where-Object { $_.Name -ne "a-mine" }).Count -eq $nCmds)
    $plan = Read-Utf8 (Join-Path $d "a-plan\SKILL.md")
    Check "[hosts] a-plan names itself, points at the method, nothing unfilled" (($plan -match "(?m)^name: a-plan$") -and ($plan -match $method) -and -not ($plan -match "\{\{") -and -not ($plan -match "`r"))
  }
  Check "[hosts] long command name becomes a valid skill name" (Test-Path (Join-Path $Agy "skills\a-plan-lean-overcomplication-check\SKILL.md"))
  $rule = Join-Path $Agy "plugins\a-skill\rules\a-skill.md"
  Check "[hosts] Antigravity always-on rule carries the pointer and the version" ((Test-Path $rule) -and ((Read-Utf8 $rule) -match "(?m)^trigger: always_on$") -and ((Read-Utf8 $rule) -match "A Skill $version active") -and (Test-Path (Join-Path $Agy "plugins\a-skill\plugin.json")))
  $ptr = Read-Utf8 (Join-Path $H ".a\auto-pointer.md")
  Check "[hosts] pointer has its version filled in" (($ptr -match "A Skill $version active") -and -not ($ptr -match "\{\{"))
  Check "[hosts] installer says how to check it is active" ($log -match "A Skill $version active")
  Check "[hosts] two installs leave the user's subskills exactly as they were" (& $subSame)
  $env:USERPROFILE = $H; & "$H\.a\templates\uninstall.ps1" -Yes *>&1 | Out-Null; $env:USERPROFILE = $OldProfile
  Check "[hosts] uninstall leaves the user's subskills exactly as they were" (& $subSame)
  $left =@((Join-Path $Agy "skills"), $Extra | ForEach-Object { Get-ChildItem $_ -Directory -Filter "a-*" } | Where-Object { $_.Name -ne "a-mine" })
  Check "[hosts] uninstall removes every skill folder it wrote and the Antigravity rule" (($left.Count -eq 0) -and -not (Test-Path (Join-Path $Agy "plugins\a-skill")))
  Check "[hosts] the user's own a-mine skill is untouched" ((Read-Utf8 (Join-Path $Own "SKILL.md")) -match "a skill the user wrote")
  $H = Join-Path $Root "nohosts"; New-Item -ItemType Directory -Force (Join-Path $H ".claude") | Out-Null
  $env:USERPROFILE = $H; & "$Repo\install.ps1" *>&1 | Out-Null; $env:USERPROFILE = $OldProfile
  Check "[hosts] no Antigravity on the machine: nothing written under .gemini" (-not (Test-Path (Join-Path $H ".gemini")))
} finally { $env:USERPROFILE = $OldProfile; Remove-Item -Recurse -Force $Root -ErrorAction SilentlyContinue }
Write-Host $(if ($Fail) { "$Fail check(s) FAILED on PowerShell $Ver" } else { "all checks passed on PowerShell $Ver" })
exit $Fail
