[CmdletBinding()]
param([Parameter(Mandatory)][string]$PluginDirectory)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$target = [IO.Path]::GetFullPath($PluginDirectory)
if (Get-Process DSPGAME -ErrorAction SilentlyContinue) { Write-Warning 'DSPGAME is running; file replacement may fail if this installation is in use.' }
$manifest = Get-Content -LiteralPath (Join-Path $target 'manifest.json') -Raw | ConvertFrom-Json
$inputs = [ordered]@{
    'DSPAAMod.dll' = Join-Path $root 'managed/bin/Release/net48/DSPAAMod.dll'
    'DSPAANative.dll' = Join-Path $root 'build/native/Release/DSPAANative.dll'
}
$backup = Join-Path $root ('artifacts/deployments/' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $backup
$before = @()
foreach ($name in $inputs.Keys) {
    $installed = Join-Path $target $name
    Copy-Item -LiteralPath $installed -Destination (Join-Path $backup $name)
    $before += [ordered]@{ File = $name }
}
[ordered]@{Target=$target;Files=$before} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $backup 'before.json') -Encoding utf8NoBOM
if (Get-Process DSPGAME -ErrorAction SilentlyContinue) { Write-Warning 'DSPGAME is running; continuing with the selected installation.' }
try {
    foreach ($name in $inputs.Keys) {
        $installed = Join-Path $target $name
        Copy-Item -LiteralPath $inputs[$name] -Destination $installed -Force
    }
} catch {
    foreach ($name in $inputs.Keys) { Copy-Item -LiteralPath (Join-Path $backup $name) -Destination (Join-Path $target $name) -Force }
    throw
}
$result = [ordered]@{
    Target = $target
    Backup = $backup
    Version = $manifest.version_number
    Files = @($inputs.Keys)
}
$result | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $backup 'result.json') -Encoding utf8NoBOM
$result | ConvertTo-Json -Depth 4
Write-Output 'Replaced only the two plugin DLLs. Runtime, other package files, other mods and saves were not modified. Game was not launched.'
