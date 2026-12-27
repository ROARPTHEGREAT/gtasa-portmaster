#!/bin/bash
# GTA: San Andreas (Android wrapper) - PortMaster launcher

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
  controlfolder="/roms/ports/PortMaster"
  # Stock-style layouts keep PortMaster beside the port scripts or on the SD card
  for c in "$SCRIPT_DIR/PortMaster" /mnt/mmc/ports/PortMaster /mnt/mmc/Roms/PORTS/PortMaster /roms/ports/PortMaster; do
    if [ -f "$c/control.txt" ]; then controlfolder="$c"; break; fi
  done
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# Folder next to this script first (StockOS MOD), then the firmware ports folder
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/gtasa" ]; then GAMEDIR="$SCRIPT_DIR/gtasa"
else GAMEDIR="/$directory/ports/gtasa"; fi
cd "$GAMEDIR" || exit 1

[ -f log.txt ] && mv -f log.txt log.prev.txt
exec > >(tee log.txt) 2>&1
echo "controlfolder=$controlfolder gamedir=$GAMEDIR"
echo "CFW=$CFW_NAME device=$DEVICE_NAME ram=$DEVICE_RAM sticks=$ANALOG_STICKS"

fail() {
  echo "ERROR: $1"
  type pm_message >/dev/null 2>&1 && pm_message "$1"
  sleep 8
  type pm_finish >/dev/null 2>&1 && pm_finish
  exit 1
}

[ -f gtasa ] || fail "gtasa binary is missing from $GAMEDIR"
$ESUDO chmod +x gtasa 2>/dev/null

# Game data check (only before the first-run setup has unpacked it)
shopt -s nullglob nocaseglob
apks=(*.apk)
obbs=(*.obb)
shopt -u nocaseglob
if [ ! -f libGTASA.so ]; then
  [ ${#apks[@]} -gt 0 ] || fail "Copy your GTA SA v2.10 APK and OBB files into the gtasa folder"
  [ ${#obbs[@]} -gt 0 ] || fail "OBB files are missing from the gtasa folder"
  if command -v unzip >/dev/null 2>&1; then
    found=0
    for a in "${apks[@]}"; do
      unzip -l "$a" 2>/dev/null | grep -q 'lib/arm64-v8a/libGTASA.so' && found=1
    done
    [ $found = 1 ] || fail "This APK has no 64-bit (arm64-v8a) libGTASA.so"
  fi
fi

for o in main patch; do
  for f in ${o}.*.com.rockstargames.gtasa.obb; do
    [ -e "${o}.obb" ] || ln -sf "$f" "${o}.obb" 2>/dev/null
  done
done
shopt -u nullglob

# Folder name case aliases (no effect on FAT/exFAT)
for d in audio data models texdb anim res obb; do
  u=${d^^}
  [ -d "$d" ] && [ ! -e "$u" ] && ln -sf "$d" "$u" 2>/dev/null
  [ -d "$u" ] && [ ! -e "$d" ] && ln -sf "$u" "$d" 2>/dev/null
  [ -d "assets/$d" ] && [ ! -e "$d" ] && ln -sf "assets/$d" "$d" 2>/dev/null
  [ -d "assets/$u" ] && [ ! -e "$u" ] && ln -sf "assets/$u" "$u" 2>/dev/null
done

export LD_LIBRARY_PATH="$GAMEDIR:$LD_LIBRARY_PATH"
[ -d libs ] && export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export SDL_AUDIODRIVER=alsa
export ALSOFT_DRIVERS=alsa
export SDL_NO_SIGNAL_HANDLERS=1
# ROCKNIX (tested by an RG34XXSP owner) needs Wayland plus libbsd/libmd.
# Other firmware: SDL_VIDEODRIVER is left as the CFW set it.
if [ "${CFW_NAME^^}" = "ROCKNIX" ]; then
  export SDL_VIDEODRIVER=wayland
  export LD_LIBRARY_PATH="$GAMEDIR/libs.ROCKNIX:$LD_LIBRARY_PATH"
fi

# User overrides win over everything above
if [ -f gtasa.env ]; then
  set -a
  . ./gtasa.env
  set +a
fi

# Performance governor while playing, restored afterwards
declare -A oldgov
for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
  [ -f "$g" ] || continue
  oldgov[$g]=$(cat "$g")
  echo performance | $ESUDO tee "$g" >/dev/null 2>&1
done

type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/gtasa"

# Controller details for bug reports
grep -E '^(I:|N:|H:|B: (KEY|ABS))' /proc/bus/input/devices 2>/dev/null

# Record any library this firmware lacks
ldd ./gtasa 2>/dev/null | grep "not found"

# Stock OS names the pad "ANBERNIC-keys", which the game does not recognise.
# Two-stick models only. Set GTASA_PAD_ALIAS= in gtasa.env to disable.
if [ "${ANALOG_STICKS:-0}" = "2" ] && [ -f "$GAMEDIR/padalias.so" ]; then
  export GTASA_PAD_ALIAS="${GTASA_PAD_ALIAS-Anbernic RG34XX-SP}"
  LD_PRELOAD="$GAMEDIR/padalias.so${LD_PRELOAD:+ $LD_PRELOAD}" ./gtasa
else
  ./gtasa
fi
rc=$?
echo "exit code: $rc"

for g in "${!oldgov[@]}"; do
  echo "${oldgov[$g]}" | $ESUDO tee "$g" >/dev/null 2>&1
done
[ $rc -ne 0 ] && command -v dmesg >/dev/null 2>&1 && dmesg | grep -iE 'out of memory|killed process|mali|panfrost' | tail -n 15

type pm_finish >/dev/null 2>&1 && pm_finish
exit $rc
