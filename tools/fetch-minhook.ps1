[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$destination = Join-Path $root 'external/minhook'
$commit = 'c3fcafdc10146beb5919319d0683e44e3c30d537'
if (!(Test-Path -LiteralPath $destination)) {
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $destination -Parent)
    $temporary = $destination + '.download-' + [Guid]::NewGuid().ToString('N')
    try {
        & git clone --filter=blob:none --no-checkout https://github.com/TsudaKageyu/minhook.git $temporary
        if ($LASTEXITCODE) { throw 'MinHook clone failed.' }
        & git -C $temporary checkout --detach $commit
        if ($LASTEXITCODE) { throw 'MinHook fixed checkout failed.' }
        Move-Item -LiteralPath $temporary -Destination $destination
    } finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Recurse -Force } }
}
Write-Output 'MinHook files available. Preserve the complete external/minhook/LICENSE.txt.'
