[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$pins = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'streamline-pins.json') -Raw | ConvertFrom-Json -AsHashtable
. (Join-Path $PSScriptRoot 'verified-download.ps1')
$files = @(,@('LICENSE.txt','LICENSE.txt'))
foreach ($header in $pins.headers) { $files += ,@("include/$header","include/$header") }
Invoke-PinnedDownload -BaseUri "https://raw.githubusercontent.com/NVIDIA-RTX/Streamline/$($pins.commit)" -Destination (Join-Path $root 'external/streamline') -Files $files
$runtime = Join-Path $root 'external/streamline-runtime/rel'
$missing = @()
foreach ($name in $pins.runtime) {
    $target = Join-Path $runtime $name
    if (!(Test-Path -LiteralPath $target)) { $missing += $name }
}
if ($missing.Count) {
    Invoke-PinnedDownload -BaseUri "https://github.com/NVIDIA-RTX/Streamline/releases/download/v$($pins.version)" -Destination (Join-Path $root 'external') -Files @(,@($pins.archive,$pins.archive))
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $root "external/$($pins.archive)"))
    try {
        $null = New-Item -ItemType Directory -Path $runtime -Force
        foreach ($name in $missing) {
            # Production files are bin/x64; bin/x64/development is NEVER selected.
            $entry = $archive.GetEntry("bin/x64/$name")
            if (!$entry) { throw "Pinned production archive is missing $name" }
            $target = Join-Path $runtime $name
            $stage = $target + '.stage-' + [guid]::NewGuid().ToString('N')
            try {
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$stage,$false)
                [IO.File]::Move($stage,$target) # Do not overwrite a file which appeared concurrently.
            } finally { if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage } }
        }
    } finally { $archive.Dispose() }
}
foreach ($name in $pins.runtime) {
    Write-Output "Available production Streamline $name"
}
Write-Output 'Streamline 2.14.1 production files available. Preserve the distinct Streamline, DLSS-G and Reflex licenses. No development plugins, OTA or driver configuration changes.'
