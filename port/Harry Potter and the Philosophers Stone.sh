#!/bin/bash
# PORTMASTER: hp1.zip, Harry Potter and the Philosophers Stone.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/hp1"
DATADIR="$GAMEDIR/gamedata"
BINARY="HPEngine"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
cd "$GAMEDIR" || exit 1

fail() {
  echo "ERROR: $1"
  if type pm_show_error > /dev/null 2>&1; then pm_show_error "$1"; else pm_message "$1"; sleep 8; fi
  pm_finish
  exit 1
}

# The engine opens these folders by their exact names; copies made on other systems may differ in case.
for want in System Maps Textures Sounds Music Help; do
  [ -d "$DATADIR/$want" ] && continue
  found=$(find "$DATADIR" -mindepth 1 -maxdepth 1 -type d -iname "$want" | head -n 1)
  # Two steps: a direct case-only rename does nothing on FAT / exFAT cards.
  [ -n "$found" ] && mv "$found" "$DATADIR/$want.tmp" && mv "$DATADIR/$want.tmp" "$DATADIR/$want"
done
for want in System Maps Textures Sounds Music Help; do
  [ -d "$DATADIR/$want" ] || fail "Game files missing: folder '$want' not found. Copy your installed PC game (Help, Maps, Music, Sounds, System, Textures) into ports/hp1/gamedata."
done

# A copy of a multilingual CD keeps each language in numbered folders (System/0, Textures/0, ...); the PC installer moves the
# chosen one a level up. The same is done here, for the language in gamedata/language.txt (eng, fre, ger, ...; default eng,
# or the disc's first). An installed copy has no such folders and is left alone.
ini_language() { sed -n 's/^Language=\([A-Za-z]*\).*/\1/p' "$1" 2> /dev/null | head -n 1 | tr 'A-Z' 'a-z'; }
wanted=$(head -n 1 "$DATADIR/language.txt" 2> /dev/null | tr 'A-Z' 'a-z' | tr -cd 'a-z')
pick=""
for ini in "$DATADIR"/System/[0-9]*/Default.ini; do
  [ -f "$ini" ] || continue
  [ -z "$pick" ] && pick="$ini"
  [ "$(ini_language "$ini")" = "${wanted:-eng}" ] && pick="$ini" && break
done
if [ -n "$pick" ] && [ "$(ini_language "$pick")" != "$(ini_language "$DATADIR/System/Default.ini")" ]; then
  number=$(basename "$(dirname "$pick")")
  echo "Setting up language: $(ini_language "$pick") (disc folder $number)"
  for d in Textures Sounds Help System; do
    [ -d "$DATADIR/$d/$number" ] && cp -f "$DATADIR/$d/$number"/* "$DATADIR/$d/"
  done
fi

# First start: settings for handhelds. Later changes, from the in-game menu or by hand, are kept.
CONFIG="$DATADIR/HPEngineData/Default.ini"
if [ ! -f "$CONFIG" ]; then
  mkdir -p "$DATADIR/HPEngineData"
  cp "$GAMEDIR/conf/Default.ini" "$CONFIG"
  # Fast devices: leave the logic rate automatic (60 Hz when the CPU can hold it).
  case "${DEVICE_CPU,,}" in
    rk3588*|sm8*|sdm845*|sd8*|x86*) sed -i '/^LogicHz=/d' "$CONFIG" ;;
  esac
fi

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/engine:$LD_LIBRARY_PATH"
if [ -n "$WAYLAND_DISPLAY" ]; then
  export SDL_VIDEO_DRIVER="${SDL_VIDEO_DRIVER:-wayland}"   # Vulkan drivers here have no X11 surface
fi

# .NET runtime
export DOTNET_EnableWriteXorExecute=0          # cheaper JIT: shorter start, fewer hitches
export DOTNET_TieredPGO=0                      # no instrumented code tier: less stutter while the game warms up
export HPE_STAY_AWAKE=0                        # no busy waiting between game ticks: saves battery
if ! ls /usr/lib*/libicuuc.so.* /usr/lib/*/libicuuc.so.* > /dev/null 2>&1; then
  export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1   # firmware without ICU
fi

$ESUDO chmod +x "$GAMEDIR/engine/$BINARY"

$GPTOKEYB "$BINARY" &                          # Select+Start quits; the engine reads the gamepad itself
pm_platform_helper "$GAMEDIR/engine/$BINARY"

./engine/$BINARY --root "$DATADIR" --launched-by-launcher
code=$?
echo "HPEngine exit code: $code"

case $code in
  2) grep -q "No supported SDL_GPU backend" "$GAMEDIR/log.txt" \
       && fail "This game needs a Vulkan graphics driver, and none that fits was found. On ROCKNIX, choose the libmali GPU driver in the system settings." ;;
  4) fail "Harry Potter files not recognised. See ports/hp1/log.txt." ;;
esac

pm_finish
