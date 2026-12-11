# Swift Swings

A Forager mod that makes spam clicking actually speed up mining and attacking, with a floor on the interval.

Forager gates each swing behind a cooldown on the player (`atkCd`), so clicking faster than that does nothing. With this mod, every fresh left click clears the cooldown, so clicking faster swings faster, but never more often than once every 40 ms (rounded up to whole frames: 3 frames at 60 fps). Holding the mouse keeps the normal rate. Each swing still costs energy as usual.

The mod runs in `OnStepBegin`, before the player's own step, so the click lands on a cleared cooldown in the same frame.

## Commands

Press `t` in game to open the console.

| Command | Effect |
| --- | --- |
| `/msinterval <ms>` | minimum time between click swings (16–1000, default 40) |
| `/mstoggle` | turn the mod on or off |
| `/msdebug` | print the player's swing variables on every click |
| `/msstatus` | print settings, click count and how many cooldowns were cleared |

Settings changed by command reset on recompile or game restart.

## Notes

Forager is compiled with YYC, so the swing logic itself can't be read. `atkCd` was picked from the variable names in the game binary as the most likely swing cooldown. If clicking faster doesn't help, turn on `/msdebug`, click a rock a few times, and check which values change between clicks.

## Install

This folder is the mod. Put it at `%LOCALAPPDATA%\Forager\mods\SwiftSwings\`, then in Forager's main menu open the modding menu, switch the mod from **OFF** to **ON**, and press **COMPILE**. If it does nothing, check `%LOCALAPPDATA%\Forager\error.log`.

## License

MIT. See [LICENSE](LICENSE).
