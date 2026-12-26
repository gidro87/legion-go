<#
.SYNOPSIS
Starts the game with vodka-rdna on an AMD Radeon card.
.DESCRIPTION
Run it from the folder vodka.exe is in (the extracted release). On every start it checks for
the latest replacement shaders from OG VODKA's latest release (skuza-oss/vodka), and on first
start it downloads Microsoft's Direct3D 12 runtime and AMD FidelityFX with get-runtimes.ps1.
Then it starts the game.
.PARAMETER Game
Your copy of the game: its folder (the one with MicrosoftGame.config), or its executable. Asked for once and
remembered in play.txt beside vodka.exe.
.PARAMETER Console
series-x (default) or series-s. Series S needs less card memory.
.PARAMETER Resolution
The output size, such as 1920x1080 or 2560x1440. Default: the game's own (4K on Series X).
.PARAMETER FrameRate
The frame rate cap. Default 60 (the game's own is 30). With -Preset LegionGo: 30 unless given.
.PARAMETER Preset
Default (nothing changes) or LegionGo: for a 16 GB unified-memory handheld (Ryzen Z1 Extreme, Radeon 780M).
Unless you give them yourself it sets Console series-s, Resolution 1280x800, FSR upscaling, a 30 fps cap and
a pipeline worker count (at most 4, fewer when free RAM is low). 1280x720 and 60 fps are valid choices.
.PARAMETER Workers
Pipeline compile workers (LARP_PIPELINE_WORKERS). Default: the game's own choice, or the preset's.
.PARAMETER SafeGuards
Troubleshooting for GPU hangs: LARP_GUARD_RT_DISPATCH=1 and LARP_GUARD_MESH_INDIRECT=1 (both add GPU work, so
they can cost frame rate), and LARP_REJECT_INDIRECT_RANGES=1 (already the game's default).
.PARAMETER FsrVersion
Auto (the game's choice: FSR 3.1 on RDNA 3) or 4 or 3.1. 4 sets LARP_FSR_VERSION=4. Experimental on a Radeon 780M.
.PARAMETER SkipDriverCheck
Sets LARP_SKIP_DRIVER_CHECK=1 for this run: the launcher's Adrenalin minimum becomes a warning. This script and
vodka.exe check no driver version; only vodka-launcher.exe does.
.NOTES
Saves, settings and caches are the launcher's (vodka-launcher.exe): %APPDATA%\app.vglalala.vodka-rdna\data
and \cache, or the folders its launcher-config.json names. LARP_DATA_DIR and LARP_CACHE_DIR override them.
.EXAMPLE
.\play.ps1 -Game 'D:\Games\MyGame'
#>
[CmdletBinding()]
param(
    [string]$Game,
    [ValidateSet('series-x', 'series-s')] [string]$Console = 'series-x',
    [string]$Resolution,
    [ValidateRange(20, 240)] [int]$FrameRate = 60,
    [ValidateSet('Default', 'LegionGo')] [string]$Preset = 'Default',
    [ValidateRange(1, 32)] [int]$Workers,
    [switch]$SafeGuards,
    [switch]$SkipDriverCheck,
    [ValidateSet('Auto', '4', '3.1')] [string]$FsrVersion = 'Auto'
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot

# Your own defaults, kept out of the release so an update leaves them alone: play.local.ps1 beside this script
# may set $Preset = 'LegionGo', $SafeGuards = $true, $Console, $Resolution, $Workers ...
$local = Join-Path $here 'play.local.ps1'
if (Test-Path -LiteralPath $local -PathType Leaf) { . $local }
$exe = Join-Path $here 'vodka.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "vodka.exe is not beside this script ($here)." }

$note = Join-Path $here 'play.txt'
if (-not $Game -and (Test-Path -LiteralPath $note)) { $Game = (Get-Content -LiteralPath $note -TotalCount 1).Trim() }
if (-not $Game) { $Game = (Read-Host 'The folder of your copy of the game').Trim('"', ' ') }
if (Test-Path -LiteralPath $Game -PathType Container) {
    # The executable is the one the title's manifest (MicrosoftGame.config) names.
    $manifest = Join-Path $Game 'MicrosoftGame.config'
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) { throw "No MicrosoftGame.config in '$Game'. Give the game's folder." }
    $named = [regex]::Match((Get-Content -LiteralPath $manifest -Raw), '<Executable\s[^>]*?Name\s*=\s*["'']([^"''/\\:]+\.exe)["'']', 'IgnoreCase')
    if (-not $named.Success) { throw "MicrosoftGame.config in '$Game' names no executable." }
    $Game = Join-Path $Game $named.Groups[1].Value
}
if (-not (Test-Path -LiteralPath $Game -PathType Leaf)) { throw "No game at '$Game'. Give the folder that holds MicrosoftGame.config and the executable it names." }
Set-Content -LiteralPath $note -Value $Game -Encoding utf8

# Always pull the latest replacement shaders from OG VODKA (skuza-oss/vodka), falling back
# to existing local shaders if offline.
try {
    & (Join-Path $here 'scripts\get-runtimes.ps1') -Destination $here -Components Shaders
} catch {
    $shaderDir = Join-Path $here 'shader-replace'
    if ((Test-Path -LiteralPath $shaderDir -PathType Container) -and (Get-ChildItem -LiteralPath $shaderDir -Filter '*.dxil' -File -ErrorAction SilentlyContinue | Select-Object -First 1)) {
        Write-Warning "Could not check latest OG VODKA shaders ($($_.Exception.Message)); continuing with local shader-replace/."
    } else {
        throw
    }
}

$need = @()
if (-not (Test-Path -LiteralPath (Join-Path $here 'D3D12\D3D12Core.dll'))) { $need += 'D3D12' }
if (-not (Test-Path -LiteralPath (Join-Path $here 'fsr\amd_fidelityfx_loader_dx12.dll'))) { $need += 'FSR' }
if ($need) {
    Write-Host "Downloading $($need -join ', ') from their publishers..."
    & (Join-Path $here 'scripts\get-runtimes.ps1') -Destination $here -Components $need
}

# The launcher's folders, so the two share saves and the compiled caches: its config beside
# vodka.exe (a portable install) or in its own AppData folder; without one, its defaults.
$base = if (Test-Path -LiteralPath 'F:\UserData' -PathType Container) { 'F:\UserData\vodka-rdna-launcher' } else { Join-Path $env:APPDATA 'app.vglalala.vodka-rdna' }
$paths = $null
foreach ($cfg in @((Join-Path $here 'launcher-config.json'), (Join-Path $base 'launcher-config.json'))) {
    if (Test-Path -LiteralPath $cfg -PathType Leaf) {
        $base = Split-Path -LiteralPath $cfg
        try { $paths = (Get-Content -LiteralPath $cfg -Raw -Encoding UTF8 | ConvertFrom-Json).paths } catch { }
        break
    }
}
$gameData = Join-Path (Split-Path -LiteralPath $Game) 'data'
$dataDir = if ($paths -and $paths.dataDir) { $paths.dataDir } elseif (Test-Path -LiteralPath $gameData -PathType Container) { $gameData } else { Join-Path $base 'data' }
$cacheDir = if ($paths -and $paths.cacheDir) { $paths.cacheDir } else { Join-Path $base 'cache' }

# The Legion Go preset: only what you did not choose yourself changes. Without -Preset LegionGo nothing here runs.
$fpsGiven = $PSBoundParameters.ContainsKey('FrameRate')
$presetEnv = @{}
if ($Preset -eq 'LegionGo') {
    if (-not $PSBoundParameters.ContainsKey('Console')) { $Console = 'series-s' }
    if (-not $Resolution) { $Resolution = '1280x800' }
    if (-not $fpsGiven) { $FrameRate = 30; $fpsGiven = $true }
    if (-not $env:LARP_UPSCALER) { $presetEnv['LARP_UPSCALER'] = 'fsr' }
    if (-not $Workers -and -not $env:LARP_PIPELINE_WORKERS) {
        # One worker per 4 logical CPUs and per 3 GB of free RAM, between 1 and 4: the 16 GB is shared with the GPU.
        $freeGb = 8
        try { $freeGb = [int][math]::Floor((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB) } catch { }
        $Workers = [int][math]::Max(1, [math]::Min(4, [math]::Min([math]::Floor([Environment]::ProcessorCount / 4), [math]::Floor($freeGb / 3))))
        Write-Host "Legion Go preset: $Workers pipeline worker(s) ($freeGb GB RAM free), $Console, $Resolution, $FrameRate fps, FSR."
    }
}
if ($Workers -and -not $env:LARP_PIPELINE_WORKERS) { $presetEnv['LARP_PIPELINE_WORKERS'] = "$Workers" }
if ($SafeGuards) {
    $presetEnv['LARP_GUARD_RT_DISPATCH'] = '1'
    $presetEnv['LARP_GUARD_MESH_INDIRECT'] = '1'
    $presetEnv['LARP_REJECT_INDIRECT_RANGES'] = '1'
}
if ($FsrVersion -ne 'Auto' -and -not $env:LARP_FSR_VERSION) { $presetEnv['LARP_FSR_VERSION'] = $FsrVersion }
if ($SkipDriverCheck) { $presetEnv['LARP_SKIP_DRIVER_CHECK'] = '1' }

# Set for this run only: a window that runs the script again starts clean.
$names = @('LARP_FSR_PATH', 'LARP_RESOLUTION', 'LARP_FRAME_RATE', 'LARP_DATA_DIR', 'LARP_CACHE_DIR') + @($presetEnv.Keys)
$saved = @{}
foreach ($k in $names) { $saved[$k] = [Environment]::GetEnvironmentVariable($k, 'Process') }
try {
    if (-not $env:LARP_FSR_PATH) { $env:LARP_FSR_PATH = Join-Path $here 'fsr' }
    if ($Resolution) { $env:LARP_RESOLUTION = $Resolution }
    if ($fpsGiven -or -not $env:LARP_FRAME_RATE) { $env:LARP_FRAME_RATE = "$FrameRate" }
    foreach ($k in $presetEnv.Keys) { [Environment]::SetEnvironmentVariable($k, $presetEnv[$k], 'Process') }
    if (-not $env:LARP_DATA_DIR) { $env:LARP_DATA_DIR = $dataDir }
    if (-not $env:LARP_CACHE_DIR) { $env:LARP_CACHE_DIR = $cacheDir }
    New-Item -ItemType Directory -Force -Path $env:LARP_DATA_DIR, $env:LARP_CACHE_DIR | Out-Null
    Write-Host "Saves and settings: $env:LARP_DATA_DIR"
    Write-Host 'Starting. The first start compiles shaders and pipelines: 10 to 25 minutes at the start screen.'
    Write-Host 'If the game closes during that first start, run this again: what was compiled is kept.'
    & $exe run $Game --execute --console $Console
    $code = $LASTEXITCODE
} finally {
    foreach ($k in $names) { [Environment]::SetEnvironmentVariable($k, $saved[$k], 'Process') }
}
exit $code
