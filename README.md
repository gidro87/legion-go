# legion-go

Setup notes and scripts for running [vodka-rdna](https://github.com/VGLALALA/vodka-rdna) on a Lenovo Legion Go (Ryzen Z1 Extreme, Radeon 780M, 16 GB shared RAM, Adrenalin 26.11.1).

Not tested on a real device by whoever wrote them. Read the files before running them.

## What is here (`vodka-rdna/`)

| File | What it does |
| --- | --- |
| `play.ps1` | vodka-rdna 1.4.2's `play.ps1` plus `-Preset LegionGo` (series-s, 1280x800, FSR, 30 fps, pipeline workers from free RAM), `-Workers`, `-SafeGuards`, `-SkipDriverCheck`, and `-FsrVersion`. |
| `play.local.ps1` | Your own defaults. `play.ps1` reads it if it sits beside it, so an update that replaces `play.ps1` leaves your choices alone. |
| `Play-LegionGo.bat` | Double-click start. |
| `Manual-Install-NoExcuse.ps1` / `.bat` | Downloads the official NoExcuse-FG and NoExcuse-SR release archives, verifies their SHA-256 hashes, then runs each project's own installer with VODKA's `fsr` directory as the exact target. |
| `Uninstall-NoExcuse-FG.bat` | Runs the official NoExcuse-FG uninstaller against VODKA's `fsr` directory. |
| `patches/legion-go-vodka-rdna.patch` | Source patch for the launcher: `LARP_SKIP_DRIVER_CHECK=1` turns the Adrenalin minimum into a warning. Not built. |

Only `vodka.exe` run through `play.ps1` skips the driver gate; the gate lives in `vodka-launcher.exe`.

## NoExcuse installers

The combined installer downloads the official release packages directly from the authors' GitHub releases. It does not mirror or include their binaries in this repository.

- [NoExcuse-FG releases](https://github.com/versodv/NoExcuse-FG/releases)
- [NoExcuse-SR releases](https://github.com/versodv/NoExcuse-SR/releases)

The projects publish source code, but their current licenses are **Source-Available / All Rights Reserved**, not OSI-approved open-source licenses. Their terms permit downloading and using official release packages for personal, non-commercial use, while restricting redistribution and repackaging. The installer therefore downloads the original archives and invokes their own `install_game.ps1` scripts unchanged.

Each installer receives `-GameDir <VODKA folder>\fsr -NoGui -ExactDir`. The target is VODKA's runtime folder, not the game's installation directory. The official installers handle their own AMD FidelityFX SDK downloads, shader compilation, and per-user caches. The combined script then sets NoExcuse-SR's `noexcuse_sr.ini` to `Mode=FSR4- Lite`.

## Steps

1. Extract vodka-rdna's release zip.
2. Copy the files in `vodka-rdna/` beside `vodka.exe`.
3. Run `Play-LegionGo.bat` once so VODKA prepares its `fsr` runtime folder; close the game.
4. Run `Manual-Install-NoExcuse.bat`. It downloads and verifies the two official packages, then invokes their installers into VODKA's `fsr` folder.
5. Run `Play-LegionGo.bat`, enable FSR Frame Generation in the game, and press `Home` for the NoExcuse menu.

Do not use "Repair" on the launcher's Runtimes page afterwards: it may restore the original AMD runtime DLLs. If you do, rerun `Manual-Install-NoExcuse.bat`.

## License

`play.ps1` and the patch derive from vodka-rdna and are under GPL-3.0 (`vodka-rdna/LICENSE`). The NoExcuse projects and their release packages remain under their own separate licenses; they are not included in this repository.
