## what hides

> for duckov v2.3.30

escape from duckov has one big `HUDCanvas`. this mod fades every direct child of that root after a few seconds of no "interesting" input, then brings it back when you press something that is not movement/fire/crouch

| piece | behavior |
|---|---|
| all `HUDCanvas` children | fade to 0 after `HIDE_DELAY` (3s), fade back on trigger keys |
| default crosshair | forced visible (`ignoreParentGroups`) so aim still works while hud is faded |
| hit marker / ads aim markers | always suppressed |
| distance indicator | always hidden |
| action progress / evacuate countdown / bullet type ui | forced off while hud is in the hidden state (game often re-enables them) |

movement, dash, fire, aim, sprint, crouch do **not** count as activity - they would keep the hud up forever

## building

```powershell
dotnet build -c Release
```

move the generated binary & the configuration file from `bin/Release/` -> `Escape from Duckov/Duckov_Data/Mods/SaveMyOled`, then enable it ingame

> create the `Mods` directory if you don't have one

## knobs

constants live at the top of [`Plugin.cs`](Plugin.cs) as there is no config file (yet)

- `HIDE_DELAY`: seconds idle before fade out (default `3`)
- `FADE_SPEED`: alpha units per second (default `2`)
- `IgnoredKeys`: keys that do not reset the idle timer
