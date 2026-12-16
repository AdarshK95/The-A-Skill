<#
  Shows and switches the learning mechanism of The A Skill. You run this; it is PowerShell on purpose.
      powershell -File .\learning.ps1            show the status (default)
      powershell -File .\learning.ps1 -Off       switch learning off (creates the file "off")
      powershell -File .\learning.ps1 -On        switch it on again (removes that file)
      powershell -File .\learning.ps1 -Report    the failure queue only: incidents per state, global and project (works with learning off)
      add -Project <folder> to count another project's incidents (default: the current folder or the nearest one above it with .a\project.md)
  Learning is on by default. Its files are at the user level, so they carry across projects:
      <claude folder>\a-skill\learning\
  It never prints the contents of your failure records, only counts.
#>
param(
    [string]$ConfigDir = $(if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }),
    [switch]$On,
    [switch]$Off,
    [switch]$Report,
    [string]$Project = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$ld = Join-Path $ConfigDir 'a-skill\learning'
$offFile = Join-Path $ld 'off'
if ($Off) { New-Item -ItemType Directory -Force -Path $ld | Out-Null; New-Item -ItemType File -Force -Path $offFile | Out-Null; Write-Host "Learning is OFF ($offFile created)."; exit 0 }
if ($On) { if (Test-Path $offFile) { Remove-Item -LiteralPath $offFile -Force }; Write-Host "Learning is ON."; exit 0 }

function Get-Queue([string]$dir) {
    $c = [ordered]@{ 'pending' = 0; 'in-progress' = 0; 'processed' = 0; 'needs-input' = 0; 'failed' = 0; 'unreadable' = 0 }
    if ($dir -and (Test-Path -LiteralPath $dir)) {
        Get-ChildItem -LiteralPath $dir -Filter 'F-*.md' -File -Recurse | ForEach-Object {
            $m = Select-String -LiteralPath $_.FullName -Pattern '^State:\s*(\S+)' | Select-Object -First 1
            $st = if ($m) { $m.Matches[0].Groups[1].Value } else { 'unreadable' }
            if ($c.Contains($st)) { $c[$st]++ } else { $c['unreadable']++ }
        }
    }
    $c
}
function Show-Queue {
    $groot = Join-Path $env:USERPROFILE '.a-skill\failures\raw'
    $proot = $null; $dir = $Project
    while ($dir -and -not (Test-Path -LiteralPath (Join-Path $dir '.a\project.md'))) { $dir = Split-Path $dir }
    if ($dir) {
        $docs = ''; $docsRoot = ''
        foreach ($l in Get-Content -LiteralPath (Join-Path $dir '.a\project.md') -Encoding UTF8) {
            if ($l -match '^docs:\s*(\S.*)$') { $docs = $Matches[1].Trim() }
            elseif ($l -match '^docs_root:\s*(\S.*)$') { $docsRoot = $Matches[1].Trim().TrimEnd('/') }
        }
        if (-not $docs) { $docs = if ($docsRoot) { $docsRoot } else { '_docs' } }
        $proot = Join-Path $dir (Join-Path $docs 'failures\raw')
    }
    Write-Host 'Failure queue (raw incidents per State):'
    foreach ($scope in @(@('Global', $groot), @('Project', $proot))) {
        if (-not $scope[1]) { Write-Host ('  {0,-8} no project found from {1}' -f $scope[0], $Project); continue }
        $q = Get-Queue $scope[1]
        Write-Host ('  {0,-8} pending {1}, in-progress {2}, processed {3}, needs-input {4}, failed {5}, unreadable {6}   ({7})' -f $scope[0], $q['pending'], $q['in-progress'], $q['processed'], $q['needs-input'], $q['failed'], $q['unreadable'], $scope[1])
    }
}
if ($Report) { Show-Queue; exit 0 }

function Count-Lines($name, [switch]$Entries) {
    $p = Join-Path $ld $name
    if (-not (Test-Path $p)) { return 0 }
    @(Get-Content -LiteralPath $p -Encoding UTF8 | Where-Object { $_.Trim() -ne '' -and -not $_.StartsWith('#') }).Count
}
if (-not (Test-Path $ld)) { Write-Host "Nothing yet: $ld does not exist. It is created at the next session start."; exit 0 }
$state = if (Test-Path $offFile) { 'OFF' } else { 'ON' }
$claude = ''
if (Test-Path (Join-Path $ld 'claude-path')) { $claude = (Get-Content -Raw -LiteralPath (Join-Path $ld 'claude-path')).Trim() }
$claudeOk = if ($claude -and (Test-Path $claude)) { 'found' } else { 'NOT FOUND (analysis cannot run)' }
Write-Host "Learning is $state. Folder: $ld"
Show-Queue
Write-Host ("Correction analyses kept (analysed.md lines): {0}" -f (Count-Lines 'analysed.md'))
Write-Host ("Instincts (instincts.md):                     {0}" -f (Count-Lines 'instincts.md'))
Write-Host ("Correction phrases (phrases.txt):             {0}" -f (Count-Lines 'phrases.txt'))
Write-Host ("Tool calls in the log, not yet analysed:      {0}" -f (Count-Lines 'tool-log.txt'))
Write-Host "Claude Code program for the analysis: $claudeOk"
$runs = Join-Path $ld 'runs.log'
if (Test-Path $runs) { Write-Host "Last analysis runs (newest last):"; Get-Content -LiteralPath $runs -Tail 5 -Encoding UTF8 | ForEach-Object { Write-Host "  $_" } }
else { Write-Host "No analysis has run yet (it starts after 20 logged tool calls and 5 minutes since the last run)." }
