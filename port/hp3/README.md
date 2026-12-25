# Harry Potter and the Prisoner of Azkaban

The 2004 PC game, run natively by [HPEngine](https://github.com/artemnikonov/hpengine), an open-source replacement for
its engine. The port starts the game directly, without HPEngine's desktop launcher. No game files are included.

## Installing

Copy these folders of your installed PC game into `ports/hp3/gamedata`:
`Animations`, `Help`, `Maps`, `Movies`, `Music`, `Sounds`, `StaticMeshes`, `System`, `Textures`.

## Requirements

- a 64-bit ARM device with 2 GB of RAM
- a Vulkan graphics driver. On ROCKNIX devices with a Mali GPU: the libmali driver.
- a fast processor: this is the heaviest of the three games. See "Speed".

## Speed

Odroid Go Ultra (S922X, 2 GB), 854x480: the picture runs at about 60 frames per second. The game's own logic (movement,
animation, input) runs at 17 to 30 steps per second, lowest in the open areas of Hogwarts and its grounds. The game keeps
its normal speed then, but reacts less directly. Faster processors do better.

To get there the port starts with "High Detail" effects off and simple shadows; both can be changed in Options, Advanced.

## Controls

| Button | Action |
|--|--|
| Left stick | Run, sidestep |
| Right stick | Camera |
| A, L2 | Jump; select in menus |
| B | Use, skip a cutscene; back in menus |
| X, R2 | Cast |
| L1 | Walk |
| D-pad | Menus |
| Select | Map |
| Start | Menu (pause, status, options) |
| Select + Start | Quit |

The names are the engine's (Xbox positions may differ from the print on your device); the game's Options page shows and
changes them.

## Files

- the game saves at its save books and at the start of a level
- saves: `gamedata/HPEngineData/Save`; settings: `gamedata/HPEngineData`; log: `log.txt`

## Thanks

Artem Nikonov for HPEngine (GPL-3.0; the changes made for this port are in `licenses/hpengine-patches`), and the
PortMaster team.
