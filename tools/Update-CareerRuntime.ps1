param([Parameter(Mandatory=$true)][string]$PackageRoot)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Safe-Child([string]$Root, [string]$Relative) {
    if ([IO.Path]::IsPathRooted($Relative) -or $Relative -match '(^|[\\/])\.\.([\\/]|$)') { throw 'Invalid relative path' }
    $candidate = [IO.Path]::GetFullPath((Join-Path $Root $Relative))
    if (-not $candidate.StartsWith($Root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Path leaves package directory' }
    $cursor = $candidate
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            if ((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Linked path is not supported: $cursor" }
        }
        $parent = Split-Path -Parent $cursor
        if ($parent -eq $cursor) { break }
        $cursor = $parent
    }
    return $candidate
}

$root = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $PackageRoot).ProviderPath).TrimEnd('\')
$payloadRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'payload'))
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'PATCH.json') -Raw | ConvertFrom-Json
if ($manifest.schema_version -ne 1) { throw 'Unsupported patch format' }
foreach ($required in @('backend/CareerBackend.exe', 'game/project.godot', 'backend/_internal/data/cs2_runtime_compat.json')) {
    if (-not (Test-Path -LiteralPath (Safe-Child $root $required) -PathType Leaf)) { throw 'Choose the extracted career simulator folder, not the CS2 installation.' }
}
$current = Get-Content -LiteralPath (Safe-Child $root 'backend/_internal/data/cs2_runtime_compat.json') -Raw | ConvertFrom-Json
if ($current.revision -notin @('windows-20261025.1-improver147', 'windows-20261108.1-improver148')) {
    throw 'This package revision has not been verified for this patch. No files were changed.'
}
foreach ($process in @(Get-CimInstance Win32_Process -Filter "Name='CareerBackend.exe' OR Name='Godot.exe'")) {
    if ($process.ExecutablePath -and $process.ExecutablePath.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Close this career simulator before applying the update.'
    }
}
$files = @($manifest.files.PSObject.Properties)
foreach ($record in $files) {
    $source = Safe-Child $payloadRoot $record.Name
    $target = Safe-Child $root $record.Name
    if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash.ToLowerInvariant() -ne $record.Value) { throw "Patch checksum mismatch: $($record.Name)" }
    if ($record.Name -notlike 'mod/*' -and (Test-Path -LiteralPath $target) -and -not (Test-Path -LiteralPath $target -PathType Leaf)) {
        throw "A target file is occupied by a directory: $($record.Name)"
    }
}
# Refuse to overwrite an unknown customized career plugin with the 3D baseline.
# A recovered 2D package must pass these same binary ancestry checks first.
foreach ($record in $manifest.compatible_plugin_hashes.PSObject.Properties) {
    $target = Safe-Child $root $record.Name
    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) { throw "Missing career plugin: $($record.Name)" }
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant() -notin @($record.Value)) {
        throw "Unrecognized customized plugin; no files changed: $($record.Name)"
    }
}
$mod = Safe-Child $root 'mod'
if (-not (Test-Path -LiteralPath $mod -PathType Container)) { throw 'The original bundled mod folder is missing.' }
foreach ($entry in Get-ChildItem -LiteralPath $mod -Force -Recurse) {
    if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'The original mod contains a linked path.' }
}
$stamp = [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,8)
$backup = Safe-Child $root ('runtime-update-backups/' + $stamp)
$stage = Safe-Child $root ('.runtime-update-' + $stamp)
New-Item -ItemType Directory -Path $backup, $stage | Out-Null
$stagedMod = Safe-Child $stage 'mod'
Copy-Item -LiteralPath (Safe-Child $payloadRoot 'mod') -Destination $stagedMod -Recurse
$overlays = @($files | Where-Object { $_.Name -notlike 'mod/*' })
$before = @{}
foreach ($record in $overlays) {
    $target = Safe-Child $root $record.Name
    $before[$record.Name] = Test-Path -LiteralPath $target -PathType Leaf
    if ($before[$record.Name]) {
        $saved = Safe-Child $backup ('files/' + $record.Name)
        New-Item -ItemType Directory -Path (Split-Path -Parent $saved) -Force | Out-Null
        Copy-Item -LiteralPath $target -Destination $saved
        if ((Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath $saved).Hash) { throw 'Backup verification failed; package unchanged.' }
    }
}
$before | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Safe-Child $backup 'FILES_BEFORE.json') -Encoding UTF8
$oldMod = Safe-Child $backup 'mod'
$moved = $false
$changed = @()
try {
    # Both resolved destinations are below the selected package; no game or save paths are moved.
    Move-Item -LiteralPath $mod -Destination $oldMod
    $moved = $true
    Move-Item -LiteralPath $stagedMod -Destination $mod
    foreach ($record in $overlays) {
        $target = Safe-Child $root $record.Name
        New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
        $changed += $record.Name
        Copy-Item -LiteralPath (Safe-Child $payloadRoot $record.Name) -Destination $target -Force
    }
    foreach ($record in $files) {
        if ((Get-FileHash -LiteralPath (Safe-Child $root $record.Name)).Hash.ToLowerInvariant() -ne $record.Value) { throw "Installed checksum mismatch: $($record.Name)" }
    }
} catch {
    $originalError = $_
    foreach ($name in $changed) {
        $target = Safe-Child $root $name
        if ($before[$name]) {
            Copy-Item -LiteralPath (Safe-Child $backup ('files/' + $name)) -Destination $target -Force
        } elseif (Test-Path -LiteralPath $target -PathType Leaf) {
            Remove-Item -LiteralPath $target
        }
    }
    if ($moved) {
        if (Test-Path -LiteralPath $mod) { Move-Item -LiteralPath $mod -Destination (Safe-Child $backup 'failed-new-mod') }
        Move-Item -LiteralPath $oldMod -Destination $mod
    }
    throw $originalError
}
Remove-Item -LiteralPath $stage
Write-Output "Updated to Bot Improver 1.4.8 / CounterStrikeSharp 1.0.379. Backup: $backup"
Write-Output 'Open the simulator and prepare/install its bundled runtime before the next CS2 match.'
