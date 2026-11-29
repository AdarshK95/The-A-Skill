<#
  Installs The A Skill's status line. Run it ONCE, after the plugin is installed, from the plugin folder:
      powershell -File .\install-statusline.ps1
  After that nothing needs doing again: the status line entry in settings.json points at a stable file
  (<claude folder>\a-skill\statusline.sh), and the plugin refreshes the pointer to its own folder at every
  session start, so a plugin update that moves the plugin folder is handled by itself.
  Options:
      -SettingsPath <file>   another settings.json (default: ~\.claude\settings.json). The stable files go beside it.
      -Remove                take our status line out again (only if it is ours)
      -Force                 replace a status line that is not ours (never done without this switch)
  It also adds two scoped permission rules, so the skill can write and read its global failure records without a
  prompt each time: Read, Edit and Write on ~/.a-skill/failures/** (and -Remove takes them out again). They live
  outside the claude folder because Claude Code refuses writes there even with an allow rule.
  It never prints the contents of your settings file. It writes a backup first.
  Why a script at all: a plugin cannot set a status line itself; Claude Code reads it from settings.json.
#>
param(
    [string]$SettingsPath = (Join-Path $env:USERPROFILE '.claude\settings.json'),
    [string]$PluginRoot = $PSScriptRoot,
    [switch]$Remove,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
$marker = 'a-skill/statusline.sh'
$cfgDir = Split-Path $SettingsPath
$stableDir = Join-Path $cfgDir 'a-skill'
$stable = Join-Path $stableDir 'statusline.sh'
$shim = Join-Path $PluginRoot 'hooks\statusline-shim.sh'
if (-not $Remove -and -not (Test-Path $shim)) { Write-Host "NOT done: $shim was not found. Run this from the plugin folder."; exit 1 }

# Git's bash, not another one on the path (a WSL bash would keep its files in a different place from the hooks).
$bash = 'bash'
$git = Get-Command git -ErrorAction SilentlyContinue
if ($git) {
    for ($dir = Split-Path $git.Source; $dir -and ($bash -eq 'bash'); $dir = Split-Path $dir) {
        foreach ($rel in 'bin\bash.exe', 'usr\bin\bash.exe') {
            $candidate = Join-Path $dir $rel
            if (Test-Path $candidate) { $bash = $candidate; break }
        }
    }
}
$cmd = '"' + ($bash -replace '\\', '/') + '" "' + ($stable -replace '\\', '/') + '"'

$raw = ''
if (Test-Path $SettingsPath) { $raw = (Get-Content -Raw -LiteralPath $SettingsPath -Encoding UTF8) }
if ([string]::IsNullOrWhiteSpace($raw)) { $raw = '{}' }
try { $settings = $raw | ConvertFrom-Json } catch { Write-Host "NOT done: $SettingsPath is not plain JSON; left untouched."; exit 1 }

$existing = $settings.PSObject.Properties['statusLine']
$ours = $false
if ($existing -and $existing.Value -and $existing.Value.command -and ($existing.Value.command -like "*$marker*")) { $ours = $true }

# the scoped rules for the global failure records
$rulePath = '~/.a-skill/failures/**'
$rules = @("Read($rulePath)", "Edit($rulePath)", "Write($rulePath)")
function Set-FailureRules([switch]$Take) {
    $perm = $settings.PSObject.Properties['permissions']
    if (-not $perm) { if ($Take) { return }; $settings | Add-Member -NotePropertyName permissions -NotePropertyValue ([pscustomobject]@{}); $perm = $settings.PSObject.Properties['permissions'] }
    $allowProp = $perm.Value.PSObject.Properties['allow']
    $allow = @(); if ($allowProp -and $allowProp.Value) { $allow = @($allowProp.Value) }
    if ($Take) { $allow = @($allow | Where-Object { $rules -notcontains $_ }) } else { foreach ($r in $rules) { if ($allow -notcontains $r) { $allow += $r } } }
    if ($allowProp) { $perm.Value.allow = $allow } else { $perm.Value | Add-Member -NotePropertyName allow -NotePropertyValue $allow }
}

if ($Remove) {
    Set-FailureRules -Take
    if (-not $existing) { Write-Host "Nothing to remove: no statusLine in $SettingsPath."; exit 0 }
    if (-not $ours -and -not $Force) { Write-Host "NOT removed: the statusLine in $SettingsPath is not ours. Use -Force to remove it anyway."; exit 1 }
    $settings.PSObject.Properties.Remove('statusLine')
    $action = 'removed'
}
else {
    if ($existing -and -not $ours -and -not $Force) {
        Write-Host "NOT done: $SettingsPath already has a statusLine that is not ours. It was left as it is. Use -Force to replace it."
        exit 1
    }
    Set-FailureRules
    $entry = [pscustomobject]@{ type = 'command'; command = $cmd }
    if ($existing) { $settings.statusLine = $entry } else { $settings | Add-Member -NotePropertyName statusLine -NotePropertyValue $entry }
    $action = if ($ours) { 'updated' } else { 'added' }
}

if (Test-Path $SettingsPath) { Copy-Item -LiteralPath $SettingsPath -Destination ($SettingsPath + '.bak-a-skill') -Force }
else { New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null }
$json = $settings | ConvertTo-Json -Depth 100
[System.IO.File]::WriteAllText($SettingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding $false))

if ($action -eq 'removed') {
    foreach ($f in 'statusline.sh', 'plugin-root') { $p = Join-Path $stableDir $f; if (Test-Path $p) { Remove-Item -LiteralPath $p -Force } }
    if ((Test-Path $stableDir) -and -not (Get-ChildItem -LiteralPath $stableDir)) { Remove-Item -LiteralPath $stableDir -Force }
}
else {
    New-Item -ItemType Directory -Force -Path $stableDir | Out-Null
    Copy-Item -LiteralPath $shim -Destination $stable -Force
    [System.IO.File]::WriteAllText((Join-Path $stableDir 'plugin-root'), ($PluginRoot -replace '\\', '/'), (New-Object System.Text.UTF8Encoding $false))
}
Write-Host "statusLine $action in $SettingsPath (backup: $SettingsPath.bak-a-skill)."
if ($action -ne 'removed') { Write-Host ("Permission rules for the global failure records: " + ($rules -join ', ')); Write-Host "Command: $cmd"; Write-Host "Nothing more to do: the plugin keeps the pointer current at every session start." }
