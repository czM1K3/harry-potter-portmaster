#!/bin/bash
# Copies the built ports (work/package) to a device over ssh; the game files only when asked.
#   scripts/deploy.sh root@<device ip> [hp1] [hp2] [hp3]              the ports named (default: all three)
#   scripts/deploy.sh root@<device ip> hp2 --game <PC game folder>    one port and its game files
# PORTS_DIR: the ports folder on the device (default /roms/ports). ssh asks for the password itself.
set -euo pipefail
usage="usage: deploy.sh user@host [hp1] [hp2] [hp3] [--game <PC game folder>]"
host=${1:?$usage}; shift
ids=(); game=""
while [ $# -gt 0 ]; do
    case $1 in
        hp1 | hp2 | hp3) ids+=("$1") ;;
        --game) game=$(cd "${2:?--game needs a folder}" && pwd); shift ;;
        *) echo "$usage" >&2; exit 1 ;;
    esac
    shift
done
if [ -n "$game" ] && [ ${#ids[@]} -ne 1 ]; then echo "--game: name the one port the files are for" >&2; exit 1; fi
[ ${#ids[@]} -gt 0 ] || ids=(hp1 hp2 hp3)
cd "$(dirname "$0")/.."
ports=${PORTS_DIR:-/roms/ports}
sock=$(mktemp -u /tmp/hp1-ssh.XXXXXX)
ssh=(${SSH:-ssh} -o ControlMaster=auto -o ControlPath="$sock" -o ControlPersist=60)
trap '"${ssh[@]}" -O exit "$host" 2>/dev/null || true' EXIT
for id in "${ids[@]}"; do
    pkg=work/package/$id
    "${ssh[@]}" "$host" "mkdir -p '$ports/$id/gamedata'"
    # engine/ is made equal to the build; gamedata/ (game files, saves, settings) is only added to.
    rsync -rltz --chmod=D755,F644 --delete -e "${ssh[*]}" "$pkg/$id/engine/" "$host:$ports/$id/engine/"
    rsync -rltz --exclude engine/ -e "${ssh[*]}" "$pkg/" "$host:$ports/"
    if [ -n "$game" ]; then
        folders="Help Maps Music Sounds System Textures"
        [ "$id" != hp1 ] || folders="$folders save"
        [ "$id" != hp3 ] || folders="$folders Animations Movies StaticMeshes"
        for d in $folders; do
            from=$(find "$game" -mindepth 1 -maxdepth 1 -type d -iname "$d" | head -n 1)
            [ -z "$from" ] || rsync -rltz --info=progress2 -e "${ssh[*]}" "$from/" "$host:$ports/$id/gamedata/$d/"
        done
    fi
    "${ssh[@]}" "$host" "chmod +x '$ports/$id/engine/HPEngine' '$ports'/Harry*.sh"
    echo "deployed to $host:$ports/$id"
done
