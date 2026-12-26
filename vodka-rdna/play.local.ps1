# Your Legion Go defaults. play.ps1 reads this file on every start; updates do not touch it.
$Preset = 'LegionGo'      # series-s, 1280x800, FSR, 30 fps, workers chosen from free RAM
$SkipDriverCheck = $true  # Adrenalin 26.11.1 is fine: the launcher's minimum becomes a warning
# $FrameRate = 60         # remove the # for a 60 fps cap
# $FsrVersion = '4'      # try FSR 4 upscaling (experimental on 780M)
# $Resolution = '1280x720'
# $SafeGuards = $true     # only if the GPU hangs
