$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'verified-download.ps1')
$root = Split-Path $PSScriptRoot -Parent
$directory = Join-Path $root ('artifacts/download-test-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $directory
try {
    $file = Join-Path $directory 'existing.data'
    $bytes = [byte[]](13, 10, 32, 0, 255, 123)
    [IO.File]::WriteAllBytes($file, $bytes)
    $entries = ,@('not-requested', 'existing.data')
    # Deliberately unreachable: an existing file must not cause any network access.
    Invoke-PinnedDownload -BaseUri 'http://127.0.0.1:1' -Destination $directory -Files $entries
    if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($file)) -ne [Convert]::ToBase64String($bytes)) { throw 'The original dependency was overwritten.' }
    if ((Get-ChildItem -LiteralPath $directory -File).Count -ne 1) { throw 'Unexpected download side effect.' }
    Write-Output 'Cached dependency and no-clobber behavior passed.'
} finally { Remove-Item -LiteralPath $directory -Recurse -Force }
