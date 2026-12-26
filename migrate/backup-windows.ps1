<#
.SYNOPSIS
  Copies browser profiles and dev config from Windows to a drive Linux can read.

.DESCRIPTION
  Run this on Windows right before moving to Linux. Close Zen, Chrome and Brave first:
  a browser that is still running holds its databases open and the copy can come out broken,
  so the script skips any browser it finds running.

  What moves and what does not:
    Zen     whole profile: cookies, logins, history, bookmarks, extensions, workspaces.
    Chrome  bookmarks only. Cookies and saved passwords are encrypted with a Windows key
    Brave   and cannot be read on Linux. Turn on Sync (or export passwords) before you leave.

.EXAMPLE
  pwsh -File migrate\backup-windows.ps1 -Dest E:\linux-migration
#>
param(
    [string]$Dest = 'E:\linux-migration'
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Dest | Out-Null

function Copy-Tree($From, $To, [string[]]$ExcludeDirs = @(), [string[]]$ExcludeFiles = @()) {
    $roboArgs = @($From, $To, '/E', '/R:1', '/W:1', '/NFL', '/NDL', '/NP', '/XJ')
    if ($ExcludeDirs)  { $roboArgs += '/XD'; $roboArgs += $ExcludeDirs }
    if ($ExcludeFiles) { $roboArgs += '/XF'; $roboArgs += $ExcludeFiles }
    robocopy @roboArgs | Out-Null
    # robocopy: 0-7 is success, 8 and above means files failed to copy
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE) copying $From" }
}

$skipped = @()

# --- Zen: full profile -------------------------------------------------------
$zen = Join-Path $env:APPDATA 'zen'
if (Get-Process zen -ErrorAction SilentlyContinue) {
    $skipped += 'Zen (still running - close it and run again)'
} elseif (Test-Path $zen) {
    Write-Host 'Copying Zen profiles...'
    Copy-Tree $zen (Join-Path $Dest 'zen') `
        -ExcludeDirs @('cache2', 'startupCache', 'crashes', 'minidumps', 'datareporting') `
        -ExcludeFiles @('parent.lock', 'lock')
}

# --- Chrome and Brave: bookmarks only ---------------------------------------
$chromium = @{
    chrome = @{ Proc = 'chrome'; Dir = Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data' }
    brave  = @{ Proc = 'brave';  Dir = Join-Path $env:LOCALAPPDATA 'BraveSoftware\Brave-Browser\User Data' }
}
foreach ($name in $chromium.Keys) {
    $b = $chromium[$name]
    if (-not (Test-Path $b.Dir)) { continue }
    if (Get-Process $b.Proc -ErrorAction SilentlyContinue) {
        $skipped += "$name (still running - close it and run again)"
        continue
    }
    Write-Host "Copying $name bookmarks..."
    Get-ChildItem $b.Dir -Directory | Where-Object { $_.Name -match '^(Default|Profile \d+)$' } | ForEach-Object {
        $bookmarks = Join-Path $_.FullName 'Bookmarks'
        if (Test-Path $bookmarks) {
            $target = Join-Path $Dest "$name\$($_.Name)"
            New-Item -ItemType Directory -Force $target | Out-Null
            Copy-Item $bookmarks $target -Force
        }
    }
}

# --- Dev config --------------------------------------------------------------
Write-Host 'Copying dev config...'
$homeDest = Join-Path $Dest 'home'
New-Item -ItemType Directory -Force $homeDest | Out-Null
foreach ($f in '.gitconfig') {
    $src = Join-Path $env:USERPROFILE $f
    if (Test-Path $src) { Copy-Item $src $homeDest -Force }
}
$ssh = Join-Path $env:USERPROFILE '.ssh'
if (Test-Path $ssh) { Copy-Tree $ssh (Join-Path $homeDest '.ssh') }

# Claude Code: instructions, settings, skills, agents and commands. Not caches or transcripts.
$claude = Join-Path $env:USERPROFILE '.claude'
if (Test-Path $claude) {
    $claudeDest = Join-Path $homeDest '.claude'
    New-Item -ItemType Directory -Force $claudeDest | Out-Null
    foreach ($f in 'CLAUDE.md', 'settings.json', 'keybindings.json') {
        $src = Join-Path $claude $f
        if (Test-Path $src) { Copy-Item $src $claudeDest -Force }
    }
    foreach ($d in 'skills', 'agents', 'commands') {
        $src = Join-Path $claude $d
        if (Test-Path $src) { Copy-Tree $src (Join-Path $claudeDest $d) }
    }
}

Write-Host ''
Write-Host "Backup written to $Dest"
if ($skipped) {
    Write-Warning 'Skipped:'
    $skipped | ForEach-Object { Write-Warning "  $_" }
    exit 1
}
