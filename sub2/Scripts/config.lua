-- edit and restart the game (or reload mods) to apply
return {
    -- turn the mod on or off
    Enabled = true,

    -- check the hud every N frames, 1 is smoothest fades
    TickFrames = 1,

    -- seconds a bar stays up after something changes
    IdleSeconds = 3,

    -- fade time in seconds, 0 is instant
    FadeInSeconds = 0.15,
    FadeOutSeconds = 0.35,

    -- hold to show everything, unreal key name (LeftAlt, RightMouseButton, F, ...), "" to disable
    PeekKey = "LeftAlt",

    -- show everything while the pda is open
    ShowWhilePda = true,

    -- bars stay up while below this fraction (0-1)
    HealthShowBelow = 0.99,
    FoodShowBelow = 0.66,
    WaterShowBelow = 0.66,
    OxygenShowBelow = 0.75,

    -- depth meter only shows at or below this many meters
    DepthShowBelow = 200,

    -- print binds and visibility fights to the ue4ss console
    Debug = true,

    -- hide per element, false leaves it as the game draws it
    Widgets = {
        BuildNumber = true,
        Health = true,
        Food = true,
        Water = true,
        Oxygen = true,
        -- dark plate behind the radial bars
        Background = true,
        Depth = true,
        -- shows on tool switch, fades after IdleSeconds
        Quickslots = true,
    },
}
