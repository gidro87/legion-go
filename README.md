# legion-go

Setup notes and scripts for running [vodka-rdna](https://github.com/VGLALALA/vodka-rdna) on a Lenovo Legion Go (Ryzen Z1 Extreme, Radeon 780M, 16 GB shared RAM, Adrenalin 26.11.1).

Not tested on a real device by whoever wrote them. Read the files before running them.

## What is here (`vodka-rdna/`)

| File | What it does |
| --- | --- |
| `play.ps1` | vodka-rdna 1.4.2's `play.ps1` plus `-Preset LegionGo` (series-s, 1280x800, FSR, 30 fps, pipeline workers from free RAM), `-Workers`, `-SafeGuards` (hang guards), `-SkipDriverCheck`, `-FsrVersion`. Without `-Preset LegionGo` nothing changes. |
| `play.local.ps1` | Your own defaults. `play.ps1` reads it if it sits beside it, so an update that replaces `play.ps1` leaves your choices alone. |
| `Play-LegionGo.bat` | Double-click start. |
| `Manual-Install-NoExcuse.ps1` / `.bat` | Runs NoExcuse-FG's own installer on vodka's `fsr` folder with explicit paths and writes `noexcuse-install.log`. |
| `Uninstall-NoExcuse-FG.bat` | Restores AMD's DLL through the same installer. |
| `patches/legion-go-vodka-rdna.patch` | Source patch for the launcher: `LARP_SKIP_DRIVER_CHECK=1` turns the Adrenalin 26.11.2 minimum into a warning. Applies to the repo's `main` of the time (1.5.0-pre.2). Not built. |

Only `vodka.exe` run through `play.ps1` skips the driver gate; the gate lives in `vodka-launcher.exe`.

## NoExcuse-FG is not in this repo

NoExcuse-FG (2x-6x FSR frame generation) is all-rights-reserved: its license forbids re-uploading its files, modified or not. Download it from the author's releases: <https://github.com/versodv/noexcuse-fg/releases>, extract it anywhere, then run `Manual-Install-NoExcuse.bat` from the vodka folder.

A single DLL swap is not enough on RDNA 3: the installer builds shader packs from AMD's own FSR 4.0.2 DLL into `%LOCALAPPDATA%\RDNA3-MLFG`.

## Steps

1. Extract vodka-rdna's release zip. Copy `play.ps1`, `play.local.ps1` and `Play-LegionGo.bat` into the folder with `vodka.exe` (overwrite `play.ps1`).
2. Run `Play-LegionGo.bat` once (downloads AMD FidelityFX into `fsr`), close the game.
3. Download and extract NoExcuse-FG. Copy `Manual-Install-NoExcuse.*` into the vodka folder and run the `.bat`.
4. Run `Play-LegionGo.bat`, turn on FSR Frame Generation in the game, press `Home`.

Do not use "Repair" on the launcher's Runtimes page afterwards: it restores AMD's DLL.

## License

`play.ps1` and the patch derive from vodka-rdna and are under GPL-3.0 (`vodka-rdna/LICENSE`).
