#!/bin/bash
# Builds the PortMaster packages: dist/hp1.zip, dist/hp2.zip, dist/hp3.zip. Needs git, docker, python3 and a network connection.
#
#   ./build.sh            copy the hpengine submodule to work/hpengine, apply patches/, build, package
#   ./build.sh --dev      build work/hpengine as it is now (your edits); commit there and run
#                         scripts/save-patches.sh to turn them into patches/
#
# The submodule stays as upstream has it; it is fetched here if the repository was cloned without it.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$PWD
source ./versions.sh
SRC=work/hpengine
[ -e hpengine/.git ] || git submodule update --init hpengine
if [ -n "$(git -C hpengine status --porcelain)" ]; then
    echo "the hpengine submodule has local changes, which would not be built: make them in work/hpengine" >&2; exit 1
fi
COMMIT=$(git -C hpengine rev-parse HEAD)

mkdir -p work/nuget work/home dist
if [ "${1:-}" != "--dev" ]; then
    # A tree with work that is not saved in patches/ is never thrown away.
    if [ -d $SRC ] && { [ -n "$(git -C $SRC status --porcelain)" ] || ! scripts/save-patches.sh --check; }; then
        echo "work/hpengine has changes that are not in patches/: use --dev, or scripts/save-patches.sh" >&2; exit 1
    fi
    [ -d $SRC ] || git clone -q hpengine $SRC
    # The patches go into the package: they carry this name, not the builder's own.
    git -C $SRC config user.name hp1-port; git -C $SRC config user.email hp1-port@localhost
    # .NET writes the commit id and origin URL into the binaries: both are kept the same on every machine and day.
    git -C $SRC remote set-url origin "$(git config -f .gitmodules submodule.hpengine.url)"
    git -C $SRC fetch -q --tags "$ROOT/hpengine" HEAD
    git -C $SRC checkout -q -B port "$COMMIT"
    git -C $SRC am -q --committer-date-is-author-date "$ROOT"/patches/*.patch
fi

STAGE=$(mktemp -d "$ROOT/work/stage.XXXXXX")
echo "== engine ($(git -C $SRC describe --tags --always --dirty))"
docker run --rm -u "$(id -u):$(id -g)" -v "$ROOT/work:/w" -v "$STAGE:/out" -w /w/hpengine \
    -e HOME=/w/home -e NUGET_PACKAGES=/w/nuget -e DOTNET_CLI_TELEMETRY_OPTOUT=1 -e DOTNET_NOLOGO=1 \
    "$DOTNET_IMAGE" \
    dotnet publish hpengine/HPEngine.csproj -c Release -r linux-arm64 --self-contained true \
        -p:DebugType=none -p:DebugSymbols=false -p:PathMap=/w/hpengine=/_/ -p:SatelliteResourceLanguages=en \
        -o /out/engine -nologo -v q > work/publish.log 2>&1 || { tail -40 work/publish.log; exit 1; }

echo "== packages"
# Diagnostics-only parts of the .NET runtime (debugger, crash dumps, tracing).
for f in libmscordaccore.so libmscordbi.so libcoreclrtraceptprovider.so createdump; do rm -f "$STAGE/engine/$f"; done
chmod +x "$STAGE/engine/HPEngine"
# Each package is complete by itself: package/<id>/<title>.sh and package/<id>/<id>/ with its own engine (the same files,
# hard-linked here).
package() {
    local id=$1 out="$STAGE/$1" script
    mkdir -p "$out"
    cp -r "port/$id" "$out/$id"
    rm "$out/$id/game.sh"
    cp -al "$STAGE/engine" "$out/$id/engine"
    script=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["items"][0])' "port/$id/port.json")
    # The launch script: port/launch.sh.in with the game's own part (port/<id>/game.sh) in it.
    sed -e "/^#@GAME@\$/{r port/$id/game.sh
d}" port/launch.sh.in | sed -e "s/@ID@/$id/g" -e "s/@SCRIPT@/$script/g" > "$out/$script"
    bash -n "$out/$script"
    chmod 755 "$out/$script"
    mkdir -p "$out/$id/licenses/hpengine-patches"
    cp $SRC/LICENSE "$out/$id/licenses/LICENSE.HPEngine.txt"
    cp $SRC/THIRD_PARTY_NOTICES.md "$out/$id/licenses/THIRD_PARTY_NOTICES.HPEngine.md"
    cp patches/*.patch "$out/$id/licenses/hpengine-patches/"
    echo "Applied to $(git config -f .gitmodules submodule.hpengine.url) at commit $(git -C $SRC merge-base HEAD "$COMMIT")" \
        > "$out/$id/licenses/hpengine-patches/UPSTREAM.txt"
    # No game files in the package, ever.
    if find "$out" -type f | grep -iE '\.(u|unr|utx|uax|umx|usx|ukx|int|usa|bik|ogg|bmp)$'; then echo "game files in the package" >&2; return 1; fi
    python3 scripts/zip.py "$out" "dist/$id.zip"
}
pids=(); for id in hp1 hp2 hp3; do package $id & pids+=($!); done
for p in "${pids[@]}"; do wait "$p"; done
rm -rf "$STAGE/engine"

# The previous staging folder is replaced only after a good build.
mkdir -p work/old && { [ ! -d work/package ] || mv work/package "work/old/$(date +%s)"; } && mv "$STAGE" work/package && chmod 755 work/package
rm -rf "$ROOT/work/old"
ls -la dist/*.zip; sha256sum dist/*.zip
