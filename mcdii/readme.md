## what hides

> for minecraft dungeons 2, default public version @ dec 1, 2026 - [build 26808837](https://steamdb.info/patchnotes/26808837/)/1.2.2.0_53772314:releases/r3h0:9c224210bddc8ed406d755ae868b497e9d72d11d

all top-level widgets, meaning elements marked with `[top]` in the widget scan

the visibility change is instant & not based on a timer, unlike a fading one from [other mods](https://github.com/vahrina/hide-huds)

## config

there is no config file as the game was built with unreal engine 5. the mod serves as a blueprint (`ModActor`), so settings live in the blueprint themselves

the hotkey is `right alt`, if you want to change this please refer to [compiling it yourself](#changing-the-keybind)

## requirements

- [blueprint loader](https://www.nexusmods.com/minecraftdungeons2/mods/2)
- to build: unreal engine 5.6.x from epic games, `retoc.exe` & `repak.exe` from [BlueprintModTemplate](https://www.nexusmods.com/minecraftdungeons2/mods/2)

## building

place the `Tools` directory from `BlueprintModTemplate` -> `src`, which should look like this:

```console
mcdii/src/
├── Dungeons
│   ├── Content
│   │   └── Mods
│   │       └── SaveMyOled
│   │           └── ModActor.uasset
│   └── Dungeons.uproject
├── Tools
│   ├── repak.exe
│   └── retoc.exe
└── build_mod.py
```

> although including an `.exe` isn't the brightest idea, i'll leave them in an archive. compare hashes from the official download if worried, or replace them from your own download

then run from `src`:

```sh
python build_mod.py SaveMyOled --install
```

running the above command will install it to the default location: `Dungeons/Content/Paks/~mods/SaveMyOled`

if the game or engine is somewhere else, f.e.:

```sh
python build_mod.py SaveMyOled --install --game "D:/Games/Minecraft Dungeons II" --engine "X:/UE_5.6"
```

> [!warning]
> yes, windows paths use `\`, adjust it! looks ugly everywhere unfortunately

you may also omit every given flag & manually copy the built output from `src/Build/SaveMyOled/` into  `Dungeons/Content/Paks/~mods`

## changing the keybind

1. inside ue 5.6.x (duh), open `Dungeons.uproject`
2. find the content browser (window > content browser) or in the bottom left, content drawer & open the `ModActor` blueprint
3. find the keyboard event in the top left, delete the node, right click on an empty space & type your preferred keybind in the prompt (as shown in the image below)
4. connect the `Pressed` exec pin to the exec input of the `SET` Hud Hidden node (tiny, white arrow on the left)
5. compile in the top left part of the window, then repeat [the build process](#building)

![](./assets/mdii-keybind.png)
