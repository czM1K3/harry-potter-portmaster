#!/bin/bash
# Copies the built port (work/package) to a device over ssh; the game files only when asked.
#   scripts/deploy.sh root@<device ip> [--game <PC game folder>]
# PORTS_DIR: the ports folder on the device (default /roms/ports). ssh asks for the password itself.
set -euo pipefail
cd "$(dirname "$0")/.."
host=${1:?usage: deploy.sh user@host [--game <PC game folder>]}
ports=${PORTS_DIR:-/roms/ports}
sock=$(mktemp -u /tmp/hp1-ssh.XXXXXX)
ssh=(${SSH:-ssh} -o ControlMaster=auto -o ControlPath="$sock" -o ControlPersist=60)
trap '"${ssh[@]}" -O exit "$host" 2>/dev/null || true' EXIT
"${ssh[@]}" "$host" "mkdir -p '$ports/hp1/gamedata'"
# engine/ is made equal to the build; gamedata/ (game files, saves, settings) is only added to.
rsync -rltz --chmod=D755,F644 --delete -e "${ssh[*]}" work/package/hp1/engine/ "$host:$ports/hp1/engine/"
rsync -rltz --exclude engine/ -e "${ssh[*]}" work/package/ "$host:$ports/"
if [ "${2:-}" = "--game" ]; then
    game=${3:?--game needs a folder}
    for d in Help Maps Music Sounds System Textures save; do
        [ ! -d "$game/$d" ] || rsync -rltz --info=progress2 -e "${ssh[*]}" "$game/$d" "$host:$ports/hp1/gamedata/"
    done
fi
"${ssh[@]}" "$host" "chmod +x '$ports'/'Harry Potter and the Philosophers Stone.sh' '$ports/hp1/engine/HPEngine'"
echo "deployed to $host:$ports/hp1"
