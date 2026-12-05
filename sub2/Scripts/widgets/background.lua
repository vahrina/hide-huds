local hud = require("hud")
local config = require("config")

-- dark plate behind the radial bars, hidden for good
local background = {}

local state = { name = "Background" }

function background.enabled()
    return config.Enabled and config.Widgets.Background
end

function background.tick()
    local w = hud.get("Background", "Image", { "WBP_HUD_RadialBars.", ".T_Icon_ResourceBarsBackground" })
    if w then hud.apply(state, w, false, hud.Hidden) end
end

function background.restore()
    hud.release(state)
end

return background
