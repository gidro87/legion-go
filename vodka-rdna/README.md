# Legion Go VODKA Add-on

A small add-on for an **existing VODKA installation**. It configures the Legion Go preset and installs the official NoExcuse-FG and NoExcuse-SR components into VODKA's own `fsr` runtime folder.

> **This is not a standalone VODKA installer.** You must already have a working VODKA folder containing `vodka.exe` and VODKA's `scripts\\get-runtimes.ps1`. This package does not include or redistribute VODKA itself.

## Before you start

- Windows 10 or Windows 11, 64-bit.
- An existing, extracted VODKA installation.
- Internet access for the first setup (the add-on downloads the official NoExcuse packages and required runtimes).
- Enough free disk space for the downloaded archives, runtime files, and shader/pipeline caches.
- Close the game and VODKA before installing or uninstalling.

**Make a backup first.** At minimum, keep a copy of your original VODKA folder, especially its `fsr` folder and any personal configuration.

## Download

Download **`LegionGo-VODKA-Addon.zip`** from the Assets section of this project's GitHub Release. Extract the ZIP, then copy its contents directly into your existing VODKA folder — the same folder where `vodka.exe` is located.

The folder should look similar to this:

```text
Your-VODKA-folder/
  vodka.exe
  play.ps1
  Play-LegionGo.bat
  Manual-Install-NoExcuse.ps1
  Manual-Install-NoExcuse.bat
  Uninstall-NoExcuse-FG.bat
  README.md
  scripts/
  fsr/
```

Do **not** put the files in a new nested folder such as `VODKA/LegionGo-VODKA-Addon/`. The BAT files must sit beside `vodka.exe`.

## Install and launch

1. Close any running game or VODKA process.
2. Copy the add-on files beside `vodka.exe` as described above.
3. Double-click **`Play-LegionGo.bat`**.
4. On first run, the launcher checks for the installation marker. If the NoExcuse components have not been installed yet, it automatically runs the combined setup first.
5. Wait for setup to finish. Do not close the PowerShell window while downloads or installers are running. The script verifies both downloaded ZIP files with SHA-256 before running the original project installers.
6. When setup succeeds, VODKA starts. On the first game launch, follow the prompt to select your game folder (the folder containing `MicrosoftGame.config`). The selected game path is saved in `play.txt` for later launches.
7. The Legion Go preset is applied by `play.local.ps1`. In the game, enable its supported FSR Frame Generation option if available. Press **Home** to open the NoExcuse menu.

The first game start may spend **10–25 minutes** compiling shaders and pipelines. This is expected; if the game closes during the first compilation, launch it again. Completed compilation work is retained.

### What gets downloaded

The add-on does not bundle the NoExcuse binaries. The installer downloads these official release archives directly from their publishers:

| Component | Version | Official release |
| --- | --- | --- |
| NoExcuse-FG | 1.7.0 | [GitHub release](https://github.com/versodv/NoExcuse-FG/releases/tag/v1.7.0) |
| NoExcuse-SR | 2.2.6 | [GitHub release](https://github.com/versodv/NoExcuse-SR/releases/tag/v2.2.6) |

The downloaded archives are cached under:

```text
%LOCALAPPDATA%\\Vodka-NoExcuse-Install\\packages
```

VODKA's own runtime preparation may also download AMD FidelityFX and Direct3D runtime components into the VODKA folder. The first launch checks/downloads replacement shaders as described by the VODKA launcher scripts.

The combined installer runs each project's own `install_game.ps1` unchanged, targeting **VODKA\\fsr**, not the game's installation directory. It then sets the NoExcuse-SR mode to `FSR4- Lite`.

## Reinstall or repair

If setup was interrupted or failed:

1. Close VODKA and the game.
2. Check `noexcuse-install.log` in the VODKA folder for the error.
3. Double-click `Manual-Install-NoExcuse.bat` to run the combined installer again.
4. If you want the launcher to trigger setup automatically on the next start, remove `.noexcuse-installed.json` from the VODKA folder, then run `Play-LegionGo.bat`.

If you use VODKA's **Repair** option for runtimes, it may replace the NoExcuse proxy files with the original runtime files. After a runtime repair, run `Manual-Install-NoExcuse.bat` again.

## Uninstall NoExcuse / restore VODKA's original FSR runtime

The safest way to remove the NoExcuse overrides is to restore the original FSR runtime files using the runtime script supplied by your VODKA installation:

1. Close the game and VODKA completely.
2. Open PowerShell in the VODKA folder (the folder containing `vodka.exe`).
3. Run:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\\scripts\\get-runtimes.ps1" -Destination "." -Components FSR
   ```

4. Wait for the runtime download/restore to finish. This restores VODKA's FSR runtime components and replaces the NoExcuse runtime overrides where the VODKA runtime script manages those files.
5. Delete `.noexcuse-installed.json` from the VODKA folder so the add-on does not treat the NoExcuse setup as installed.
6. Start VODKA again and test the game.

The cached NoExcuse download files are optional. To remove them and reclaim disk space, delete:

```text
%LOCALAPPDATA%\\Vodka-NoExcuse-Install
```

This only removes the downloaded installer archives/cache; it does not restore VODKA runtime files by itself.

### Remove the add-on completely

If you want to remove the whole add-on rather than only disable NoExcuse, the cleanest method is to restore your **pre-installation VODKA folder backup**. If you did not make a backup, obtain a clean copy of the same VODKA release and restore your personal settings/game data separately.

Do not blindly delete the entire `fsr` folder: VODKA needs its runtime files. Do not delete `play.ps1`, `scripts`, or other VODKA files unless you are intentionally replacing the whole VODKA installation.

## Troubleshooting

- **`vodka.exe was not found`:** The add-on files are not beside `vodka.exe`. Move them into the correct VODKA folder.
- **VODKA runtime script missing:** This package expects an existing VODKA installation with `scripts\\get-runtimes.ps1`. Reinstall/restore VODKA before using this add-on.
- **Download or hash verification failed:** Check your internet connection and try again. The installer rejects an archive whose SHA-256 does not match the expected official release.
- **Setup failed:** Read `noexcuse-install.log` in the VODKA folder, then retry with `Manual-Install-NoExcuse.bat`.
- **Game does not start after a runtime repair:** Run the combined installer again, then launch with `Play-LegionGo.bat`.
- **Need a clean baseline:** Restore your backed-up VODKA folder.

## Files in this package

| File | Purpose |
| --- | --- |
| `Play-LegionGo.bat` | Main entry point. Runs first-time setup when needed, then starts VODKA. |
| `Manual-Install-NoExcuse.bat` | Manually reruns the combined NoExcuse setup. |
| `Manual-Install-NoExcuse.ps1` | Downloads, verifies, and invokes the official NoExcuse installers. |
| `play.ps1` | Starts VODKA with the configured game and Legion Go options. |
| `play.local.ps1` | Local Legion Go preset and user defaults. |
| `Uninstall-NoExcuse-FG.bat` | Helper for the NoExcuse-FG project's own uninstaller; the restore procedure above is the recommended way to return VODKA's FSR runtime to its original state. |

## Credits and licensing

- VODKA / `vodka-rdna`: [upstream project](https://github.com/VGLALALA/vodka-rdna).
- NoExcuse-FG: [versodv/NoExcuse-FG](https://github.com/versodv/NoExcuse-FG).
- NoExcuse-SR: [versodv/NoExcuse-SR](https://github.com/versodv/NoExcuse-SR).

Each project retains its own license and distribution terms. This add-on downloads the NoExcuse release archives from their official publishers and does not include those binaries in this ZIP. Review the upstream license/terms before use or redistribution.
