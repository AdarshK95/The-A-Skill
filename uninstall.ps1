# Remove ONLY what install.ps1 created. Never touches any project's .a\project.md, .a\shared, documentation,
# board, activity files, or the always-on block in instruction files. ~\.a\projects.md (the user's index) is kept.
#   .\uninstall.ps1                       show what would be removed, remove nothing
#   .\uninstall.ps1 -Yes                  global uninstall
#   .\uninstall.ps1 -Project <dir> -Yes   project-level uninstall inside <dir>
param([string]$Project = "", [switch]$Yes)
$ErrorActionPreference = "Stop"
if ($Project) { $Dest = (Resolve-Path $Project).Path; $Global = $false } else { $Dest = $env:USERPROFILE; $Global = $true }
$targets = @((Join-Path $Dest ".a\skills"), (Join-Path $Dest ".a\templates"), (Join-Path $Dest ".a\registry.md"), (Join-Path $Dest ".a\VERSION"), (Join-Path $Dest ".a\SOURCE"))
if ($Global) { $targets += (Join-Path $Dest ".a\commands"), (Join-Path $Dest ".a\auto-pointer.md"), (Join-Path $Dest ".a\clear-pointer.md"), (Join-Path $Dest ".copilot\instructions\a-skill.instructions.md"), (Join-Path $Dest ".gemini\config\plugins\a-skill") }
# The commands written as skills into other hosts' folders (listed in .a\skills-dirs): only folders the installer wrote.
$SkillsDirsFile = Join-Path $Dest ".a\skills-dirs"
if (Test-Path $SkillsDirsFile) {
  foreach ($dir in @([IO.File]::ReadAllText($SkillsDirsFile, [Text.Encoding]::UTF8) -split "`r?`n" | Where-Object { $_ -and (Test-Path $_) })) {
    Get-ChildItem $dir -Directory -Filter "a-*" | ForEach-Object { $f = Join-Path $_.FullName "SKILL.md"; if ((Test-Path $f) -and ([IO.File]::ReadAllText($f, [Text.Encoding]::UTF8) -match "command of The A Skill")) { $targets += $_.FullName } }
  }
  $targets += $SkillsDirsFile
}
$Settings = Join-Path $Dest ".claude\settings.json"
# UTF-8 by name: Windows PowerShell 5.1 would read ANSI and damage non-English characters on write-back.
$hasHook = $Global -and (Test-Path $Settings) -and ([IO.File]::ReadAllText($Settings, [Text.Encoding]::UTF8) -match "(auto|clear)-pointer\.md")
# Auto mode the A Skill set (recorded in ~\.a\settings.md) is put back to what was there before. Same rules as
# templates/settings_hook.py --restore; keep the two in step.
$SettingsMd = Join-Path $Dest ".a\settings.md"; $was = ""
if ($Global -and (Test-Path $Settings) -and (Test-Path $SettingsMd) -and ([IO.File]::ReadAllText($SettingsMd, [Text.Encoding]::UTF8) -match '(?m)^auto_permission_state\s*:\s*set:([^\s#]+)')) { $was = $Matches[1] }
$globs = @(Join-Path $Dest ".claude\commands\A.*.md")
if (-not $Global) { $globs += (Join-Path $Dest ".github\prompts\A.*.prompt.md") }
$scope = if ($Global) { "global" } else { "project: $Dest" }
Write-Host "The A Skill uninstall ($scope) - would remove:"
$existing = @(); foreach ($t in $targets) { if (Test-Path $t) { $existing += $t } }
foreach ($g in $globs) { Get-ChildItem $g -ErrorAction SilentlyContinue | ForEach-Object { $existing += $_.FullName } }
$existing | ForEach-Object { Write-Host "  $_" }
if ($hasHook) { Write-Host "  the A Skill hooks in $Settings (only those entries; backup first)" }
if ($was) { Write-Host "  Claude Code's default permission mode auto in $Settings`: put back to what it was before the A Skill set it ($was)" }
Write-Host "Kept (yours): every project's .a\project.md, .a\shared\, documentation, board, activity files, instruction-file blocks; ~\.a\projects.md; ~\.a\subskills (your plug-in skills)"
if (-not $Yes) { Write-Host "Nothing removed (dry run). Re-run with -Yes to remove the paths above."; exit 0 }
foreach ($p in $existing) { Remove-Item -Recurse -Force $p }
if ($hasHook -or $was) {   # remove only hooks whose command mentions auto-pointer.md; never print the file (it can hold tokens)
  try {
  Copy-Item -Force $Settings "$Settings.bak-a-skill"
  $raw = [IO.File]::ReadAllText($Settings, [Text.Encoding]::UTF8)
  if ($raw -match '(?m)^\s*(//|/\*)') { throw "settings.json has comments" }   # PowerShell 7 would drop them on write-back
  $s = $raw | ConvertFrom-Json
  if ($hasHook) {
    $groups = @()
    foreach ($g in @($s.hooks.UserPromptSubmit)) {
      if ($null -eq $g) { continue }
      $kept = @(@($g.hooks) | Where-Object { $_ -and ("$($_.command)" -notlike "*auto-pointer.md*") })
      if ($kept.Count) { $g.hooks = $kept; $groups += $g }
    }
    if ($groups.Count) { $s.hooks.UserPromptSubmit = $groups } else { $s.hooks.PSObject.Properties.Remove('UserPromptSubmit') }
    $ss = @()
    foreach ($g in @($s.hooks.SessionStart)) {   # the /clear hook
      if ($null -eq $g) { continue }
      $kept = @(@($g.hooks) | Where-Object { $_ -and ("$($_.command)" -notlike "*clear-pointer.md*") })
      if ($kept.Count) { $g.hooks = $kept; $ss += $g }
    }
    if ($ss.Count) { $s.hooks.SessionStart = $ss } else { $s.hooks.PSObject.Properties.Remove('SessionStart') }
    if (-not @($s.hooks.PSObject.Properties).Count) { $s.PSObject.Properties.Remove('hooks') }
  }
  if ($was) {
    if ($s.PSObject.Properties['permissions'] -and $s.permissions.defaultMode -eq "auto") {   # changed since: left alone
      $base, $d = $was -split '\+', 2
      if ($base -eq "unset") { $s.permissions.PSObject.Properties.Remove('defaultMode') } else { $s.permissions.defaultMode = $base }
      if ($d) { $s.permissions | Add-Member -Force -NotePropertyName disableAutoMode -NotePropertyValue "disable" }
      if (-not @($s.permissions.PSObject.Properties).Count) { $s.PSObject.Properties.Remove('permissions') }
      Write-Host "Claude Code default permission mode: put back what was there before the A Skill set auto ($was)"
    } else { Write-Host "Claude Code default permission mode: not changed (it was changed since the A Skill set it)" }
  }
  [IO.File]::WriteAllText($Settings, ($s | ConvertTo-Json -Depth 100), (New-Object Text.UTF8Encoding $false))
  if ($was) {   # settings.md outlives uninstall: a later install must start fresh
    $md = [IO.File]::ReadAllText($SettingsMd, [Text.Encoding]::UTF8)
    $line = "auto_permission_state: none   # uninstall put back $was on $(Get-Date -Format 'dd MMM yy')"
    [IO.File]::WriteAllText($SettingsMd, [regex]::Replace($md, '(?m)^auto_permission_state[ \t]*:[^\r\n]*', { param($m) $line }), (New-Object Text.UTF8Encoding $false))
  }
  } catch { Write-Host "NOTE: $Settings could not be read as JSON (left untouched); remove the UserPromptSubmit entry mentioning auto-pointer.md and the SessionStart entry mentioning clear-pointer.md by hand$(if ($was) { ", and set permissions.defaultMode back to $was" })." }
}
Write-Host "Removed. Start a new chat for the commands to disappear."
