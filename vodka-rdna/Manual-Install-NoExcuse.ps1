# Put this file in the vodka folder (the one with vodka.exe). It runs NoExcuse-FG's own installer with explicit
# paths, no pop-up windows and no auto-search, and writes everything to noexcuse-install.log.
param([string]$NoExcuse)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
Start-Transcript -Path (Join-Path $here 'noexcuse-install.log') -Force | Out-Null
try {
    $fsr = Join-Path $here 'fsr'
    $fg = Join-Path $fsr 'amd_fidelityfx_framegeneration_dx12.dll'
    if (-not (Test-Path -LiteralPath $fg)) { throw "No $fg. Run Play-LegionGo.bat once first: it downloads AMD's FidelityFX into the fsr folder." }
    $mb = [math]::Round((Get-Item -LiteralPath $fg).Length / 1MB, 1)
    if ($mb -lt 15) { throw "The DLL in fsr is $mb MB, not AMD's original (about 28 MB). Is NoExcuse already installed? Run Uninstall first." }
    if (-not $NoExcuse) { $NoExcuse = (Read-Host 'Folder of the extracted NoExcuse-FG package (has install_game.ps1)').Trim('"', ' ') }
    $inst = Join-Path $NoExcuse 'install_game.ps1'
    if (-not (Test-Path -LiteralPath $inst)) { throw "No install_game.ps1 in '$NoExcuse'." }
    if (-not (Test-Path -LiteralPath (Join-Path $NoExcuse 'amd_fidelityfx_framegeneration_dx12.dll'))) { throw "The NoExcuse folder lacks its amd_fidelityfx_framegeneration_dx12.dll. Extract the whole zip." }
    Write-Host "AMD's original DLL ($mb MB) found. Installing NoExcuse-FG into $fsr ..."
    & powershell -NoProfile -STA -ExecutionPolicy Bypass -File $inst -GameDir $fsr -Fsr402Dll $fg -NoGui -ExactDir
    Write-Host '--- Check ---'
    $now = [math]::Round((Get-Item -LiteralPath $fg).Length / 1MB, 1)
    $old = Test-Path -LiteralPath ($fg + '.old')
    $core = Join-Path $env:LOCALAPPDATA 'RDNA3-MLFG\fsr402_core.dll'
    Write-Host "wrapper in fsr: $now MB (about 7 means installed); backup .old: $old; core cache: $(Test-Path -LiteralPath $core)"
    if ($now -lt 15 -and $old -and (Test-Path -LiteralPath $core)) { Write-Host 'OK. Now run Play-LegionGo.bat.' -ForegroundColor Green }
    else { Write-Host 'Not complete. Send noexcuse-install.log.' -ForegroundColor Yellow }
} catch { Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red }
finally { Stop-Transcript | Out-Null }
