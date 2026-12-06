[CmdletBinding()]
param(
    [string]$GameManagedPath = $env:DSP_GAME_MANAGED_PATH,
    [string]$BepInExPath = '',
    [string]$Configuration = 'Release'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
if (!$GameManagedPath) { throw 'Specify -GameManagedPath (or DSP_GAME_MANAGED_PATH) pointing to the unmodified DSPGAME_Data/Managed directory.' }
. (Join-Path $PSScriptRoot 'local-paths.ps1')
$BepInExPath = Resolve-DspLocalPath -Name BepInExPath -Value $BepInExPath -RepositoryRoot $root
$game = (Resolve-Path -LiteralPath $GameManagedPath).Path
$bepInEx = (Resolve-Path -LiteralPath $BepInExPath).Path
# Recompile every production source file, including the Unity UI adapter. Keep
# this check separate from the ordinary development build and its intermediates.
$output = Join-Path $root "build/game-reference-check/$Configuration"
Push-Location $root
try {
    dotnet build managed/DSPAAMod.csproj -c $Configuration --nologo -t:Rebuild `
        "-p:DspLibsPath=$game" "-p:BepInExPath=$bepInEx" `
        "-p:OutputPath=$output/bin/" "-p:IntermediateOutputPath=$output/obj/" `
        -p:AppendTargetFrameworkToOutputPath=false
    if ($LASTEXITCODE -ne 0) { throw 'Production plugin build against unmodified game references failed.' }
    Write-Output "Game-reference check passed: $output/bin/DSPAAMod.dll"
    dotnet build preloader/DSPAASR.Preloader.csproj -c $Configuration --nologo -t:Rebuild `
        "-p:BepInExPath=$bepInEx" "-p:OutputPath=$output/preloader/" `
        "-p:IntermediateOutputPath=$output/preloader-obj/" -p:AppendTargetFrameworkToOutputPath=false
    if ($LASTEXITCODE -ne 0) { throw 'Production preloader build against the selected BepInEx core failed.' }
    Write-Output "Preloader check passed: $output/preloader/DSPAASR.Preloader.dll"
} finally { Pop-Location }
