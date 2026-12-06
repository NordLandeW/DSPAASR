[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$destination = Join-Path $root 'external/fsr-sdk'
$commit = '60f4ea81909200d8542eca14dccb2628b763a9a3'
$base = "https://raw.githubusercontent.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/$commit"
$files = @(
    @('Kits/FidelityFX/api/include/ffx_api.h', 'Kits/FidelityFX/api/include/ffx_api.h'),
    @('Kits/FidelityFX/api/include/ffx_api_types.h', 'Kits/FidelityFX/api/include/ffx_api_types.h'),
    @('Kits/FidelityFX/api/include/ffx_api_loader.h', 'Kits/FidelityFX/api/include/ffx_api_loader.h'),
    @('Kits/FidelityFX/api/include/dx12/ffx_api_dx12.h', 'Kits/FidelityFX/api/include/dx12/ffx_api_dx12.h'),
    @('Kits/FidelityFX/upscalers/include/ffx_upscale.h', 'Kits/FidelityFX/upscalers/include/ffx_upscale.h'),
    @('Kits/FidelityFX/framegeneration/include/ffx_framegeneration.h', 'Kits/FidelityFX/framegeneration/include/ffx_framegeneration.h'),
    @('Kits/FidelityFX/framegeneration/include/dx12/ffx_api_framegeneration_dx12.h', 'Kits/FidelityFX/framegeneration/include/dx12/ffx_api_framegeneration_dx12.h'),
    @('Kits/FidelityFX/signedbin/amd_fidelityfx_framegeneration_dx12.dll', 'Kits/FidelityFX/signedbin/amd_fidelityfx_framegeneration_dx12.dll'),
    @('docs/license.md', 'docs/license.md'),
    @('Kits/FidelityFX/signedbin/amd_fidelityfx_loader_dx12.dll', 'Kits/FidelityFX/signedbin/amd_fidelityfx_loader_dx12.dll'),
    @('Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_dx12.dll', 'Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_dx12.dll')
)
. (Join-Path $PSScriptRoot 'verified-download.ps1')
Invoke-PinnedDownload -BaseUri $base -Destination $destination -Files $files
Write-Output 'FSR SDK 2.3.0 files available. Analytical upscaler 3.1.5 / frame generation 3.1.6 and swapchain 3.1.7 are explicitly selected at runtime; ML is excluded. Read external/fsr-sdk/docs/license.md.'
