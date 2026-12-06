function Invoke-PinnedDownload {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$BaseUri,
        [Parameter(Mandatory)][string]$Destination,
        [Parameter(Mandatory)][array]$Files
    )
    foreach ($entry in $Files) {
        $target = Join-Path $Destination $entry[1]
        if (!(Test-Path -LiteralPath $target)) {
            $null = New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent)
            $temporary = "$target.download-$([guid]::NewGuid().ToString('N'))"
            try {
                Invoke-WebRequest "$BaseUri/$($entry[0])" -OutFile $temporary -TimeoutSec 120
                Move-Item -LiteralPath $temporary -Destination $target
            } finally {
                if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
            }
        }
        Write-Output "Available $($entry[1])"
    }
}
