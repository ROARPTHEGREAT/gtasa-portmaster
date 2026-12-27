## Notes
Original port by [r36swiki.com](https://r36swiki.com/wiki-gtasa.html) (R36S / ArkOS).
Made compatible with the Anbernic RG34XXSP and similar Anbernic devices by
[ROARPTHEGREAT](https://github.com/ROARPTHEGREAT): launcher, controller fix (`padalias`) and ROCKNIX libraries.

No game data is included. Use files from a copy you own.

**The `gtasa` program is not included**, because its page doesn't say it may be re-shared. Download `gtasa_port.zip`
from the [original page](https://r36swiki.com/wiki-gtasa.html) and copy only its `gtasa/gtasa` file. Keep the `.sh`
from this repository: it has the Anbernic changes. The page's current version may be newer than the one tested here.

## Devices
- Target: Anbernic RG34XX-SP (H700, 2 GB, two sticks).
- Likely: other H700 Anbernic models with two sticks (RG35XX H, RG40XX H, RG CubeXX). 1 GB models may run out of memory.
- Not covered: models with no stick or one stick (RG34XX, RG35XX Plus/SP/2024, RG28XX, RG40XX V).

## Firmware status (RG34XXSP)
- ROCKNIX: owner found Wayland + libbsd/libmd are needed; the launcher now does both.
- KNULLI: launches, but controls are broken and a new game cannot be started. Unresolved.

## Install
**Modified stock OS:** copy both the `.sh` and the `gtasa/` folder into `Roms/PORTS`. Game files go in `Roms/PORTS/gtasa`.

Other firmware:
1. Copy the `.sh` to your Ports scripts folder and `gtasa/` to `ports/`.
   (muOS: script in `ROMS/Ports`, folder in `ports`.)
2. Copy into `ports/gtasa`:
   - the `gtasa` program from the original port
   - the v2.10 APK containing `lib/arm64-v8a/libGTASA.so` (32-bit will not work)
   - `main.8.com.rockstargames.gtasa.obb`
   - `patch.8.com.rockstargames.gtasa.obb`
3. Keep a backup of those files and several GB free for unpacking.
4. Launch, then follow the setup screen (A to install). Wait for it to finish.

## Controls
Read directly by the game binary; PortMaster remapping and gptokeyb have no effect.
Exit: hold Menu + Start.
If buttons or sticks are wrong, edit `gtasa.env`.

## Troubleshooting
See `log.txt` in the gtasa folder. The line `[GTASA-PROFILE] device=... profile=...` shows the detected controller.

## Thanks
ROCKNIX fix found by the RG34XXSP tester. libbsd/libmd from the PortMaster OpenMW port.
