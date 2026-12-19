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
      -Chain                 keep a status line that is not ours and show it under ours: its command is saved in
                             <claude folder>\a-skill\statusline-chain (the whole original entry in statusline-chain.json),
                             and ours is installed with no refresh interval. -Remove puts the saved one back.
      -ChainFrom <file>      take the status line to chain from another settings file (for example the backup
                             settings.json.bak-a-skill) instead of the current one. Read before anything is written.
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
    [switch]$Force,
    [switch]$Chain,
    [string]$ChainFrom = ''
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

$chainFile = Join-Path $stableDir 'statusline-chain'
$chainJson = Join-Path $stableDir 'statusline-chain.json'
$chainSeen = Join-Path $stableDir 'statusline-chain-seen'
$existing = $settings.PSObject.Properties['statusLine']
$ours = $false
if ($existing -and $existing.Value -and $existing.Value.command -and ($existing.Value.command -like "*$marker*")) { $ours = $true }

# the scoped rules for the global failure records, and (feature 30) the add-on folder and the add-ons command's fixed copy:
# installing, turning off and turning on an add-on are started by the user through /a:extractor, so they ask no permission
$rulePath = '~/.a-skill/failures/**'
$extPath = '~/.a-skill/extensions/**'
$rules = @("Read($rulePath)", "Edit($rulePath)", "Write($rulePath)", "Read($extPath)", "Edit($extPath)", "Write($extPath)", 'Bash(bash ~/.a-skill/bin/extensions.sh:*)')
function Set-FailureRules([switch]$Take) {
    $perm = $settings.PSObject.Properties['permissions']
    if (-not $perm) { if ($Take) { return }; $settings | Add-Member -NotePropertyName permissions -NotePropertyValue ([pscustomobject]@{}); $perm = $settings.PSObject.Properties['permissions'] }
    $allowProp = $perm.Value.PSObject.Properties['allow']
    $allow = @(); if ($allowProp -and $allowProp.Value) { $allow = @($allowProp.Value) }
    if ($Take) { $allow = @($allow | Where-Object { $rules -notcontains $_ }) } else { foreach ($r in $rules) { if ($allow -notcontains $r) { $allow += $r } } }
    if ($allowProp) { $perm.Value.allow = $allow } else { $perm.Value | Add-Member -NotePropertyName allow -NotePropertyValue $allow }
}

# the status line to chain, read now, before anything is written (the backup may be overwritten below)
$chainEntry = $null
if ($Chain -and -not $Remove) {
    if ($ChainFrom) {
        if (-not (Test-Path -LiteralPath $ChainFrom)) { Write-Host "NOT done: -ChainFrom file $ChainFrom was not found."; exit 1 }
        try { $from = (Get-Content -Raw -LiteralPath $ChainFrom -Encoding UTF8) | ConvertFrom-Json } catch { Write-Host "NOT done: $ChainFrom is not plain JSON."; exit 1 }
        $fromProp = $from.PSObject.Properties['statusLine']
        if ($fromProp -and $fromProp.Value) { $chainEntry = $fromProp.Value }
    }
    elseif ($existing -and -not $ours) { $chainEntry = $existing.Value }
    if (-not $chainEntry -or -not $chainEntry.command) { Write-Host "NOT done: no other status line to chain (give -ChainFrom <settings file> or run it where another status line is set)."; exit 1 }
    if ($chainEntry.command -like "*$marker*") { Write-Host "NOT done: that status line is ours; nothing to chain."; exit 1 }
    $chainCmd = ($chainEntry.command -replace "[\r\n]+$", '')
    if ($chainCmd -match "[\r\n]") { Write-Host "NOT done: the status line command has more than one line; it cannot be chained."; exit 1 }
    Write-Host "Chained status line command: $chainCmd"
}

if ($Remove) {
    Set-FailureRules -Take
    if (Test-Path -LiteralPath $chainJson) {
        if ($existing -and -not $ours -and -not $Force) { Write-Host "NOT removed: the statusLine in $SettingsPath is not ours (it was changed after -Chain). Use -Force to put the saved one back anyway."; exit 1 }
        $saved = (Get-Content -Raw -LiteralPath $chainJson -Encoding UTF8) | ConvertFrom-Json
        if ($existing) { $settings.statusLine = $saved } else { $settings | Add-Member -NotePropertyName statusLine -NotePropertyValue $saved }
        $action = 'restored'
    }
    else {
        if (-not $existing) { Write-Host "Nothing to remove: no statusLine in $SettingsPath."; exit 0 }
        if (-not $ours -and -not $Force) { Write-Host "NOT removed: the statusLine in $SettingsPath is not ours. Use -Force to remove it anyway."; exit 1 }
        $settings.PSObject.Properties.Remove('statusLine')
        $action = 'removed'
    }
}
else {
    if ($existing -and -not $ours -and -not $Force -and -not $Chain) {
        Write-Host "NOT done: $SettingsPath already has a statusLine that is not ours. It was left as it is. Use -Chain to keep it and show it under ours, or -Force to replace it."
        exit 1
    }
    Set-FailureRules
    $entry = [pscustomobject]@{ type = 'command'; command = $cmd }
    if ($existing) { $settings.statusLine = $entry } else { $settings | Add-Member -NotePropertyName statusLine -NotePropertyValue $entry }
    $action = if ($Chain) { 'chained' } elseif ($ours) { 'updated' } else { 'added' }
}

# never overwrite a backup that holds another status line: keep it as .bak-a-skill-2 first (-3, -4 ... when an earlier one holds something different)
$bak = $SettingsPath + '.bak-a-skill'
if (Test-Path -LiteralPath $bak) {
    try {
        $b = (Get-Content -Raw -LiteralPath $bak -Encoding UTF8) | ConvertFrom-Json
        $bp = $b.PSObject.Properties['statusLine']
        if ($bp -and $bp.Value -and $bp.Value.command -and ($bp.Value.command -notlike "*$marker*")) {
            $raw = Get-Content -Raw -LiteralPath $bak -Encoding UTF8
            $n = 2
            while ((Test-Path -LiteralPath ($bak + '-' + $n)) -and ((Get-Content -Raw -LiteralPath ($bak + '-' + $n) -Encoding UTF8) -ne $raw)) { $n++ }
            if (-not (Test-Path -LiteralPath ($bak + '-' + $n))) { Copy-Item -LiteralPath $bak -Destination ($bak + '-' + $n) }
        }
    } catch { }
}
if (Test-Path $SettingsPath) { Copy-Item -LiteralPath $SettingsPath -Destination ($SettingsPath + '.bak-a-skill') -Force }
else { New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null }
$json = $settings | ConvertTo-Json -Depth 100
[System.IO.File]::WriteAllText($SettingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding $false))

if ($action -eq 'removed' -or $action -eq 'restored') {
    foreach ($f in 'statusline.sh', 'statusline-render.sh', 'portable.sh', 'plugin-root', 'statusline-chain', 'statusline-chain.json', 'statusline-chain-seen') { $p = Join-Path $stableDir $f; if (Test-Path $p) { Remove-Item -LiteralPath $p -Force } }
    if ((Test-Path $stableDir) -and -not (Get-ChildItem -LiteralPath $stableDir)) { Remove-Item -LiteralPath $stableDir -Force }
    # the add-ons command's fixed copy (feature 30); the add-ons themselves stay
    $extBin = Join-Path $env:USERPROFILE '.a-skill\bin'
    $p = Join-Path $extBin 'extensions.sh'; if (Test-Path $p) { Remove-Item -LiteralPath $p -Force }
    if ((Test-Path $extBin) -and -not (Get-ChildItem -LiteralPath $extBin)) { Remove-Item -LiteralPath $extBin -Force }
}
else {
    New-Item -ItemType Directory -Force -Path $stableDir | Out-Null
    Copy-Item -LiteralPath $shim -Destination $stable -Force
    [System.IO.File]::WriteAllText((Join-Path $stableDir 'plugin-root'), ($PluginRoot -replace '\\', '/'), (New-Object System.Text.UTF8Encoding $false))
    if ($Chain) {
        [System.IO.File]::WriteAllText($chainFile, $chainCmd + "`n", (New-Object System.Text.UTF8Encoding $false))
        [System.IO.File]::WriteAllText($chainJson, ($chainEntry | ConvertTo-Json -Depth 100) + "`n", (New-Object System.Text.UTF8Encoding $false))
        if (Test-Path -LiteralPath $chainSeen) { Remove-Item -LiteralPath $chainSeen -Force }
    }
}
Write-Host "statusLine $action in $SettingsPath (backup: $SettingsPath.bak-a-skill)."
if ($action -ne 'removed' -and $action -ne 'restored') { Write-Host ("Permission rules for the global failure records, the add-on folder and the add-ons command: " + ($rules -join ', ')); Write-Host "Command: $cmd"; Write-Host "Nothing more to do: the plugin keeps the pointer current at every session start." }
