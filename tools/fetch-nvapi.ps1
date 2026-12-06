[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$destination = Join-Path $root 'external/nvapi'
$base = 'https://raw.githubusercontent.com/NVIDIA/nvapi/70d337db9186e968eab622f7e786de7e437faf3d'
$files = @(
    @('License.txt', 'License.txt'),
    @('nvapi.h', 'nvapi.h'),
    @('NvApiDriverSettings.h', 'NvApiDriverSettings.h'),
    @('nvapi_lite_common.h', 'nvapi_lite_common.h'),
    @('nvapi_lite_d3dext.h', 'nvapi_lite_d3dext.h'),
    @('nvapi_lite_salend.h', 'nvapi_lite_salend.h'),
    @('nvapi_lite_salstart.h', 'nvapi_lite_salstart.h'),
    @('nvapi_lite_sli.h', 'nvapi_lite_sli.h'),
    @('nvapi_lite_stereo.h', 'nvapi_lite_stereo.h'),
    @('nvapi_lite_surround.h', 'nvapi_lite_surround.h'),
    @('amd64/nvapi64.lib', 'nvapi64.lib')
)
. (Join-Path $PSScriptRoot 'verified-download.ps1')
Invoke-PinnedDownload -BaseUri $base -Destination $destination -Files $files
Write-Output 'Optional NVAPI diagnostics SDK files available; this script does not modify driver settings.'
