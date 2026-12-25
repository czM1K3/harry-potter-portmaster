#!/bin/bash
# Writes the commits of work/hpengine on top of the hpengine submodule's commit to patches/.
#   --check   only tell (exit code) whether patches/ already matches them
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(git -C hpengine rev-parse HEAD)
git -C work/hpengine fetch -q --tags "$PWD/hpengine" HEAD   # the submodule may have moved to a newer commit
new=$(mktemp -d work/patches.XXXXXX)
git -C work/hpengine format-patch -q --zero-commit --no-signature -N -o "$PWD/$new" "$base"
if [ "${1:-}" = "--check" ]; then
    code=0; diff -rq "$new" patches > /dev/null || code=1
else
    code=0; mkdir -p patches
    find patches -name '*.patch' -delete
    cp "$new"/*.patch patches/ && ls patches
fi
find "$new" -name '*.patch' -delete; rmdir "$new"
exit $code
