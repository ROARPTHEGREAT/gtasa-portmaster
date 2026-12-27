# Grand Theft Auto: San Andreas for PortMaster

A [PortMaster](https://portmaster.games) port for the **Anbernic RG34XXSP** and similar 64-bit handhelds, by
[ROARPTHEGREAT](https://github.com/ROARPTHEGREAT).

| | |
|---|---|
| Tested | Anbernic RG34XXSP |
| Expected to work, not confirmed | other Anbernic H700 models with two sticks (RG35XX H, RG40XX H, RG CubeXX) |
| You need | your v2.10 arm64 APK and both OBB files, and the `gtasa` program from the [original port's page](https://r36swiki.com/wiki-gtasa.html) |

**No game files are included.** Please buy the game and support its developers.

## Install

1. Download `gtasa.zip` from [Releases](../../releases/latest) and unzip it on your PC.
2. Add your files as the **[full guide](port/gtasa/README.md)** describes.
3. Copy `Grand Theft Auto San Andreas.sh` and the `gtasa` folder into your handheld's ports folder: `Roms/PORTS` on Anbernic Stock OS MOD,
   `roms/ports` on Knulli and ROCKNIX. On muOS the `.sh` goes into `ROMS/Ports` and the folder into `ports`.
4. Launch it from the Ports menu. Hold **Menu + Start** to quit.

If it doesn't start, open an issue with your device, your firmware and `gtasa/log.txt`.

## Credits and licences

- Original port: [r36swiki.com](https://r36swiki.com/wiki-gtasa.html). Made compatible with the Anbernic RG34XXSP and similar Anbernic devices by ROARPTHEGREAT
- The [PortMaster](https://portmaster.games) team

The launcher and port files are MIT ([LICENSE](LICENSE)). Bundled tools keep their own licences, listed in the port
folder. The game and its trademarks belong to their owners, who are not affiliated with this project.
