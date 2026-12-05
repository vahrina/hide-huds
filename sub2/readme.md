## what hides

> for subnautica 2, default public version @ dec 3, 2026 - [build 26960618](https://steamdb.info/patchnotes/26960618/)/0.2.0.1-141370

| element | shows when |
|---|---|
| build number | hidden forever (be gone!) |
| hotbar | switching slots or pressing hotbar keys |
| health, food, water, oxygen, depth | below a certain threshold, see [config](#config) |

## config

you may find the configuration in `/Subnautica2/Subnautica2/Binaries/Win64/ue4ss/Mods/HideHud/Scripts/config.lua` - restart the game after changing values (or via `ue4ss` ingame through the "reload mods" button)

widgets that will be hidden by default consist of:
- `BuildNumber`
- `Health`
- `Food`
- `Water`
- `Oxygen`
- `Background`*
- `Depth`
- `Quickslot`

> *`Background` means the dark plate behind the radial bars for food, oxygen, thirst; health

most widgets timings can be configured as well:

| key | type | desc |
|---|---|---|
| `TickFrames` | `int` | how often the hud will be updated |
| `IdleSeconds` | `int` | how long until all hidden elements disappear |
| `FadeInSeconds`/`FadeInSeconds` | `float` | fade time in seconds, (0-1) 0 = instant |
| `PeekKey` | `bool` | key to reveal the hud, uses [unreal key](https://unrealcommunity.wiki/list-of-key/gamepad-input-names-j9c5mqou) names |
| `ShowWhilePda` | `bool` | show everything while the pda is open |
| `Health`/`Food`/`Water`/`Oxygen` | `float` | bars stay up while below this fraction (0-1) |
| `Depth` | `int` | depth meter will reveal below the value |
| `Debug` | `bool` | print binds and visibility fights to the ue4ss console |

