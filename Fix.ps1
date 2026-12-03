[CmdletBinding()]
param(
    [ValidateSet('Install','Uninstall','Status')]
    [string]$Action = 'Status',
    [string]$AppVersion
)
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'Discord'
$marker = '/* DFNF PATCH START */'
$legacy = '/* FULLSCREEN NOTIFICATION FIX START */'
$needle = 'module.exports = nativeUtils;'
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Get-VersionNumber($name, $prefix) {
    [version]($name.Substring($prefix.Length))
}
function Write-PatchedFile($file, $content) {
    $temp = "$file.dfnf.tmp"
    try {
        [IO.File]::WriteAllText($temp, $content, $utf8)
        [IO.File]::Copy($temp, $file, $true)
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
    }
}
try {
    if (-not (Test-Path -LiteralPath $root)) { throw 'Discord Stable was not found.' }
    $apps = @(Get-ChildItem -LiteralPath $root -Directory | Where-Object { $_.Name -match '^app-\d+(\.\d+){1,3}$' } | Sort-Object { Get-VersionNumber $_.Name 'app-' } -Descending)
    if ($AppVersion) { $apps = @($apps | Where-Object { $_.Name -eq "app-$AppVersion" }) }
    if (-not $apps.Count) { throw 'No matching Discord app version found.' }
    $p = $null
    foreach ($app in $apps) {
        $modules = Join-Path $app.FullName 'modules'
        if (-not (Test-Path -LiteralPath $modules)) { continue }
        $utils = @(Get-ChildItem -LiteralPath $modules -Directory | Where-Object { $_.Name -match '^discord_utils-\d+$' } | Sort-Object { [int]($_.Name -replace '^discord_utils-','') } -Descending)
        foreach ($u in $utils) {
            $candidate = Join-Path $u.FullName 'discord_utils\index.js'
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $p = $candidate; break }
        }
        if ($p) { break }
    }
    if (-not $p) { throw 'Compatible discord_utils/index.js not found.' }
    $backup = "$p.dfnf.bak"
    $oldBackup = "$p.notification-debug.bak"
    $current = [IO.File]::ReadAllText($p)
    $isPatched = $current.Contains($marker)
    $isLegacy = $current.Contains($legacy) -or $current.Contains('/* NOTIFICATION DEBUG START */')
    Write-Host "Target: $p"
    if ($Action -eq 'Status') {
        $state = if ($isPatched) { 'Installed' } elseif ($isLegacy) { 'Previous experimental patch' } else { 'Not installed' }
        Write-Host "Status: $state"
        Write-Host "Backup exists: $(Test-Path -LiteralPath $backup)"
        exit 0
    }
    if (Get-Process -Name Discord -ErrorAction SilentlyContinue) {
        throw 'Quit Discord completely from the system tray, then retry.'
    }
    if ($Action -eq 'Uninstall') {
        if (-not $isPatched -and -not $isLegacy) { Write-Host 'No recognized patch to uninstall.'; exit 0 }
        $restore = if ($isPatched) { $backup } else { $oldBackup }
        if (-not (Test-Path -LiteralPath $restore)) { throw 'Original backup missing. No files changed.' }
        $original = [IO.File]::ReadAllText($restore)
        if (-not $original.Contains($needle) -or $original.Contains($marker) -or $original.Contains($legacy) -or $original.Contains('/* NOTIFICATION DEBUG START */')) { throw 'Backup does not look like an original file. No files changed.' }
        # Refuse to overwrite subsequent edits to our installed patch.
        if ($isPatched) {
            $patch = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'patch.js'))
            $expected = $original.Replace($needle, $patch + "`n" + $needle)
            if ($current -cne $expected) { throw 'Patched file differs from this release. Restore manually after reviewing local changes.' }
        }
        Copy-Item -LiteralPath $restore -Destination $p -Force
        Write-Host 'Restored original file. Restart Discord.' -ForegroundColor Green
        exit 0
    }
    if ($isPatched) {
        if (-not (Test-Path -LiteralPath $backup)) { throw 'Patch exists but original backup is missing.' }
        Write-Host 'Already installed. Restart Discord if needed.'
        exit 0
    }
    $source = $current
    $sourcePath = $p
    if ($isLegacy) {
        if (-not (Test-Path -LiteralPath $oldBackup)) { throw 'Previous patch detected but its original backup is missing.' }
        $sourcePath = $oldBackup
        $source = [IO.File]::ReadAllText($sourcePath)
    }
    if ([regex]::Matches($source, [regex]::Escape($needle)).Count -ne 1 -or
        $source -notmatch 'const\s+nativeUtils\s*=\s*require\(' -or
        $source.Contains($marker) -or $source.Contains($legacy) -or
        $source.Contains('/* NOTIFICATION DEBUG START */')) {
        throw 'Unrecognized module layout. No files changed.'
    }
    if (Test-Path -LiteralPath $backup) {
        if ([IO.File]::ReadAllText($backup) -cne $source) { throw 'Existing backup differs from original. No files changed.' }
    } else {
        Copy-Item -LiteralPath $sourcePath -Destination $backup
    }
    $patch = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'patch.js'))
    if (-not $patch.Contains($marker)) { throw 'Patch file is invalid.' }
    $patched = $source.Replace($needle, $patch + "`n" + $needle)
    Write-PatchedFile $p $patched
    Write-Host 'Patch installed. Restart Discord and test.' -ForegroundColor Green
    Write-Host "Original backup: $backup"
    if ($isLegacy) { Write-Host 'Previous experimental index.js patch migrated.' }
    exit 0
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
