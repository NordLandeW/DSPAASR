[CmdletBinding()]
param([switch]$IncludeDevelopment)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$destination = Join-Path $root 'external/ngx'
$commit = '374959484e79a640feaba44c93ac8cfb0a03f5b5'
$base = "https://raw.githubusercontent.com/NVIDIA/DLSS/$commit"
$files = @(
    @('include/nvsdk_ngx.h', 'include/nvsdk_ngx.h'),
    @('include/nvsdk_ngx_defs.h', 'include/nvsdk_ngx_defs.h'),
    @('include/nvsdk_ngx_params.h', 'include/nvsdk_ngx_params.h'),
    @('include/nvsdk_ngx_helpers_d3d.h', 'include/nvsdk_ngx_helpers_d3d.h'),
    @('include/nvsdk_ngx_helpers.h', 'include/nvsdk_ngx_helpers.h'),
    @('include/nvsdk_ngx_helpers_cuda.h', 'include/nvsdk_ngx_helpers_cuda.h'),
    @('lib/Windows_x86_64/x64/nvsdk_ngx_s.lib', 'lib/nvsdk_ngx_s.lib'),
    @('LICENSE.txt', 'LICENSE.txt'),
    @('lib/Windows_x86_64/rel/nvngx_dlss.dll', 'runtime/rel/nvngx_dlss.dll')
)
if ($IncludeDevelopment) {
    $files += ,@('lib/Windows_x86_64/dev/nvngx_dlss.dll', 'runtime/dev/nvngx_dlss.dll')
}
. (Join-Path $PSScriptRoot 'verified-download.ps1')
Invoke-PinnedDownload -BaseUri $base -Destination $destination -Files $files
Write-Output 'NGX SDK 310.9.1 files available. Read external/ngx/LICENSE.txt; development DLLs must not be distributed.'
