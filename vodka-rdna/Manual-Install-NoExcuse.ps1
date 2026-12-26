# Downloads and runs the official NoExcuse installers. Both installers target VODKA's
# own fsr folder; they download/cache their AMD runtime, shaders and support files.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$fsr = Join-Path $here 'fsr'
$cache = Join-Path $env:LOCALAPPDATA 'Vodka-NoExcuse-Install'
$packages = Join-Path $cache 'packages'
$log = Join-Path $here 'noexcuse-install.log'
$nl = [Environment]::NewLine

$releases = @(
    @{
        Name = 'NoExcuse-FG'; Version = '1.7.0'
        Url = 'https://github.com/versodv/NoExcuse-FG/releases/download/v1.7.0/noexcuse-fg-v1.7.0-release.zip'
        Sha256 = 'bb1624ce3480e4370fbb76d6e6a1348c6fce9e6df06f96de1007e4a664ac4958'
        Zip = 'noexcuse-fg-v1.7.0-release.zip'; Extract = 'NoExcuse-FG-v1.7.0'
    },
    @{
        Name = 'NoExcuse-SR'; Version = '2.2.6'
        Url = 'https://github.com/versodv/NoExcuse-SR/releases/download/v2.2.6/noexcuse-sr-v2.2.6-release.zip'
        Sha256 = 'e02b6f091bb24bd58103083d5ce8443ef6f51fabda0581e9df89ebe7a8ec3839'
        Zip = 'noexcuse-sr-v2.2.6-release.zip'; Extract = 'NoExcuse-SR-v2.2.6'
    }
)

function Get-VerifiedPackage($release) {
    $zip = Join-Path $packages $release.Zip
    $folder = Join-Path $packages $release.Extract
    if (Test-Path -LiteralPath $zip -PathType Leaf) {
        $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($hash -ne $release.Sha256) { Remove-Item -LiteralPath $zip -Force }
    }
    if (!(Test-Path -LiteralPath $zip -PathType Leaf)) {
        Write-Host "Downloading $($release.Name) v$($release.Version) from its official GitHub release..."
        $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
        if (Test-Path -LiteralPath $curl) {
            & $curl -fL --retry 3 --retry-delay 2 --connect-timeout 30 -o $zip $release.Url
            if ($LASTEXITCODE -ne 0) { throw "Download failed: $($release.Url)" }
        } else {
            Invoke-WebRequest -Uri $release.Url -OutFile $zip -UseBasicParsing
        }
    }
    $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $release.Sha256) {
        Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
        throw "SHA-256 verification failed for $($release.Name) v$($release.Version)."
    }
    $installer = Get-ChildItem -LiteralPath $folder -Filter 'install_game.ps1' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$installer) {
        if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
        New-Item -ItemType Directory -Force -Path $folder | Out-Null
        Expand-Archive -LiteralPath $zip -DestinationPath $folder -Force
        $installer = Get-ChildItem -LiteralPath $folder -Filter 'install_game.ps1' -File -Recurse | Select-Object -First 1
    }
    if (!$installer) { throw "The official $($release.Name) package did not contain install_game.ps1." }
    return $installer.FullName
}

function Invoke-OfficialInstaller([string]$Installer, [string]$Name) {
    Write-Host ''
    Write-Host "Running official $Name installer; target folder: $fsr" -ForegroundColor Cyan
    # Deliberately omit -Fsr402Dll / -OfficialDll: the official installers download
    # and prepare their own AMD FidelityFX dependencies and global caches.
    & powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $Installer -GameDir $fsr -NoGui -ExactDir
    if ($LASTEXITCODE -ne 0) { throw "$Name installer failed with exit code $LASTEXITCODE." }
}

Start-Transcript -Path $log -Append | Out-Null
try {
    if (!(Test-Path -LiteralPath (Join-Path $here 'vodka.exe') -PathType Leaf)) {
        throw 'Place this installer beside vodka.exe in the extracted VODKA folder.'
    }
    New-Item -ItemType Directory -Force -Path $fsr, $packages | Out-Null

    $loader = Join-Path $fsr 'amd_fidelityfx_loader_dx12.dll'
    if (!(Test-Path -LiteralPath $loader -PathType Leaf)) {
        $runtimeScript = Join-Path $here 'scripts\get-runtimes.ps1'
        if (!(Test-Path -LiteralPath $runtimeScript -PathType Leaf)) {
            throw "VODKA's scripts\get-runtimes.ps1 was not found."
        }
        Write-Host 'Preparing VODKA FSR runtime folder...'
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runtimeScript -Destination $here -Components FSR
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $loader -PathType Leaf)) {
            throw 'Could not prepare VODKA fsr folder. Run Play-LegionGo.bat once and retry.'
        }
    }

    $fgInstaller = Get-VerifiedPackage $releases[0]
    $srInstaller = Get-VerifiedPackage $releases[1]

    # Install FG first, then SR. Each official installer is pointed at VODKA's fsr
    # directory, never at the game installation directory.
    Invoke-OfficialInstaller $fgInstaller 'NoExcuse-FG'
    Invoke-OfficialInstaller $srInstaller 'NoExcuse-SR'

    $fgProxy = Join-Path $fsr 'amd_fidelityfx_framegeneration_dx12.dll'
    $srCandidates = @(
        (Join-Path $fsr 'amd_fidelityfx_upscaler_dx12.dll'),
        (Join-Path $fsr 'amd_fidelityfx_dx12.dll')
    )
    $srProxy = $srCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (!(Test-Path -LiteralPath $fgProxy -PathType Leaf)) { throw "NoExcuse-FG did not install its proxy in $fsr." }
    if (!$srProxy) { throw "NoExcuse-SR did not install its upscaler proxy in $fsr." }

    # Select the Lite preset using the setting understood by NoExcuse-SR itself.
    $ini = Join-Path $fsr 'noexcuse_sr.ini'
    if (Test-Path -LiteralPath $ini) { $iniText = Get-Content -LiteralPath $ini -Raw } else { $iniText = '' }
    if ($iniText -match '(?im)^\s*Mode\s*=') {
        $iniText = [regex]::Replace($iniText, '(?im)^\s*Mode\s*=.*$', 'Mode=FSR4- Lite')
    } elseif ($iniText -match '(?im)^\[NoExcuseSR\]\s*$') {
        $iniText = [regex]::Replace($iniText, '(?im)^\[NoExcuseSR\]\s*$', ('[NoExcuseSR]' + $nl + 'Mode=FSR4- Lite'))
    } else {
        $iniText = $iniText.TrimEnd() + $nl + '[NoExcuseSR]' + $nl + 'Mode=FSR4- Lite' + $nl
    }
    Set-Content -LiteralPath $ini -Value $iniText -Encoding ASCII

    # Mark success only after both official installers and proxy checks completed.
    $state = [ordered]@{ NoExcuseFG = '1.7.0'; NoExcuseSR = '2.2.6'; UpscalingMode = 'FSR4- Lite'; InstalledUtc = [DateTime]::UtcNow.ToString('o') }
    $state | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $here '.noexcuse-installed.json') -Encoding UTF8

    Write-Host ''
    Write-Host 'SUCCESS: both official NoExcuse installers completed.' -ForegroundColor Green
    Write-Host "NoExcuse-FG proxy: $fgProxy" -ForegroundColor Green
    Write-Host "NoExcuse-SR proxy: $srProxy" -ForegroundColor Green
    Write-Host "FSR mode: FSR4- Lite (saved in $ini)" -ForegroundColor Green
    Write-Host 'The game folder was not modified by this combined installer.' -ForegroundColor Cyan
} catch {
    Write-Host ''
    Write-Host "INSTALL FAILED: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Log: $log" -ForegroundColor Yellow
    exit 1
} finally {
    Stop-Transcript | Out-Null
}
