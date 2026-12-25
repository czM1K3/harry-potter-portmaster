# Harry Potter and the Chamber of Secrets

The 2002 PC game, run natively by [HPEngine](https://github.com/artemnikonov/hpengine), an open-source replacement for
its engine. The port starts the game directly, without HPEngine's desktop launcher. No game files are included.

## Installing

Copy these folders of your installed PC game into `ports/hp2/gamedata`:
`Help`, `Maps`, `Music`, `Sounds`, `System`, `Textures`.

## Requirements

- a 64-bit ARM device with 2 GB of RAM
- a Vulkan graphics driver. On ROCKNIX devices with a Mali GPU: the libmali driver.

## Controls

| Button | Action |
|--|--|
| Left stick | Run, sidestep; spell lessons |
| Right stick | Turn, camera |
| A | Jump; select in menus |
| B | Skip a cutscene; back in menus |
| X, R2 | Use the wand (hold to aim, release to cast) |
| Y | Look around |
| L1 / R1 | Broom: slow down / speed up |
| D-pad | Menus, spell lessons; up: Wiggenweld potion; left, down, right: duel spells |
| Select | Map |
| Start | Harry's book (pause, options) |
| Select + Start | Quit |

The names are the engine's (Xbox positions may differ from the print on your device); the game's Options page shows and
changes them.

## Files

- saves: `gamedata/Save/Slot1` to `Slot6`; settings: `gamedata/HPEngineData`; log: `log.txt`
- `gamedata/HPEngineData/Default.ini`, `[HPEngine]`: `LogicHz` 30 or 60 (game logic; the picture is drawn at 60 either
  way), `Msaa` 1, 2, 4 or 8 (edge smoothing)
- the game keeps one save per slot. The slot is chosen on the port's start screen: New Game or Load Game.

## Thanks

Artem Nikonov for HPEngine (GPL-3.0; the changes made for this port are in `licenses/hpengine-patches`), and the
PortMaster team.
