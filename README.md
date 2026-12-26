# The first three Harry Potter PC games for PortMaster

Builds three PortMaster packages from [HPEngine](https://github.com/artemnikonov/hpengine) at a pinned commit (a git
submodule) plus the patches here:

| Package | Game | |
|--|--|--|
| `dist/hp1.zip` | Harry Potter and the Philosopher's Stone | [installing, controls, settings](port/hp1/README.md) |
| `dist/hp2.zip` | Harry Potter and the Chamber of Secrets | [installing, controls, settings](port/hp2/README.md) |
| `dist/hp3.zip` | Harry Potter and the Prisoner of Azkaban | [installing, controls, settings](port/hp3/README.md) |

**The hard part is HPEngine**, the open-source engine by Artem Nikonov and contributors that makes these games run without
the original one. This project only packages and adapts it for handhelds; see [Credits](#credits). The adaptation was made
[with AI](#use-of-ai).

Each package works without the others. This repository and the packages contain no game files.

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
| `port/launch.sh.in` | the launch script of all three ports |
| `port/<game>/` | `game.sh` (the game's own part of the launch script), `port.json`, README, default settings |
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

    scripts/deploy.sh root@<device ip>                           # all three ports; saves and settings are kept
    scripts/deploy.sh root@<device ip> hp2 --game <game folder>  # one port and its game files

## Patches

1. **Vulkan drivers without clip distance**: mobile Mali lacks features SDL_GPU asks for by default (clip distance, depth
   clamp, first instance in indirect draws, storage writes in vertex shaders). The engine does without them.
2. **Gamepad defaults**: some discs ship joystick lines in `System/DefUser.ini` (`Joy13=InventoryNext`, `Joy3=Fire`...)
   that hid HPEngine's gamepad defaults: no running forward, wrong X, Y, L1, R1, R2.
3. **HP3 on Mali**: patch 1 for HP3's own renderer, and its DXT textures decoded on the CPU, as Mali has no such formats.
4. **HP3 memory and speed**: cached meshes are drawn through index buffers instead of being copied out for every frame.
5. **HP2 start screen**: the game chooses its save slot before it starts, in a Windows dialog; `--hp2-menu` shows the same
   pages (New Game, Load Game, Exit) with a gamepad.
6. **File name case**: the HP3 disc has `defuser.ini`, HPEngine opened `DefUser.ini`. On Linux it was not found, so no key
   or button did anything but jump.

## Tested

Odroid Go Ultra (S922X, 2 GB), ROCKNIX 20261201 with libmali. Other devices are untested.

Started from the ports menu and played for a few minutes each, not from beginning to end:

| Game | Checked | Speed |
|--|--|--|
| Philosopher's Stone | menu, new game, loading, walking, camera, casting | 60 fps |
| Chamber of Secrets | start screen, new game, cutscenes, walking, jumping, casting, menu, autosave, loading | about 60 fps, logic 28 steps/s |
| Prisoner of Azkaban | movies, menus, new game, cutscenes, walking, camera, casting, doors, autosave, loading | about 60 fps, logic 17 to 30 steps/s |

## Credits

- **[HPEngine](https://github.com/artemnikonov/hpengine)**: Artem Nikonov and
  [contributors](https://github.com/artemnikonov/hpengine/graphs/contributors). All of the engine is their work, apart
  from the changes in `patches/`. If you like these ports, give their project a star.
- **[PortMaster](https://portmaster.games)**: the PortMaster team, for the launcher, the runtime scripts and gptokeyb.
- **Original games**: KnowWonder, published by Electronic Arts; Unreal Engine 1 and 2 by Epic Games.
- Libraries that HPEngine ships with: [THIRD_PARTY_NOTICES.md](hpengine/THIRD_PARTY_NOTICES.md).

These ports are unofficial. Please report problems with them here, not to the HPEngine developers, unless the problem also
happens with an unmodified HPEngine.

HPEngine is under the GNU General Public License, version 3 or later ([LICENSE](hpengine/LICENSE)), and so are the changes in
`patches/`. Every package carries the license, the third-party notices and the patches.

## Use of AI

This port was created with AI. Claude, Anthropic's AI model, used through Claude Code, wrote the engine patches, the build
and launch scripts and the documentation, and ran the tests listed above on the device. A person set the goals, supplied
the games and the device, and reported problems found while playing.

Expect mistakes, and review the patches before reusing them. This describes this repository only, not HPEngine itself.

## Legal

A fan project, not affiliated with, endorsed by or sponsored by Warner Bros. Entertainment, Wizarding World Digital,
Electronic Arts, KnowWonder, Epic Games or J.K. Rowling. Harry Potter names and marks are trademarks of their owners. You need
your own copy of each game.
