# Harry Potter and the Philosopher's Stone for PortMaster

Builds the PortMaster package `dist/hp1.zip` from [HPEngine](https://github.com/artemnikonov/hpengine) at a pinned
commit (a git submodule) plus the patches here. For installing, controls and settings see [port/hp1/README.md](port/hp1/README.md).
This repository and the package contain no game files.

## Building

Needs git, docker, python3 and a network connection.

    git clone --recurse-submodules <this repository>
    ./build.sh

In a clone made without `--recurse-submodules`, `build.sh` fetches the submodule itself.

| Path | |
|--|--|
| `hpengine/` | submodule: upstream HPEngine, unmodified |
| `versions.sh` | pinned .NET SDK image |
| `patches/` | changes to HPEngine, applied in order |
| `port/` | launch script, `port.json`, default settings: copied into the package as is |
| `scripts/` | deploy, patch and zip helpers |
| `work/`, `dist/` | build output, not in git |

## Changing the engine

Edit and commit in `work/hpengine`, try it with `./build.sh --dev`, then run `scripts/save-patches.sh` and commit
`patches/`. A plain `./build.sh` refuses to run while `work/hpengine` has changes that are not in `patches/`.
Do not edit the `hpengine` submodule: the build copies it to `work/hpengine` and patches the copy.

To move to a newer HPEngine: `git -C hpengine fetch && git -C hpengine checkout <tag or commit>`, then `./build.sh`. If a
patch no longer applies, resolve it in `work/hpengine` (`git am --continue`). Run `scripts/save-patches.sh`, then commit
`hpengine` and `patches/`.

## Copying to a device

    scripts/deploy.sh root@<device ip>                       # the port; saves and settings are kept
    scripts/deploy.sh root@<device ip> --game <game folder>  # the game files too

## Patches

1. **Vulkan drivers without clip distance**: mobile Mali lacks features SDL_GPU asks for by default (clip distance, depth
   clamp, first instance in indirect draws, storage writes in vertex shaders). The engine does without them.
2. **Gamepad defaults**: some discs ship joystick lines in `System/DefUser.ini` (`Joy13=InventoryNext`, `Joy3=Fire`...)
   that hid HPEngine's gamepad defaults: no running forward, wrong X, Y, L1, R1, R2.

## Tested

Odroid Go Ultra (S922X, 2 GB), ROCKNIX 20261201 with libmali, European English/French/German CD: about 60 fps with
logic at 30 Hz, 1.2-1.4 GB of memory plus up to 0.5 GB of zram over seven levels in a row. Other devices are untested.
