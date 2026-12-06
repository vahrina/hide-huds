local hud = require("hud")
local config = require("config")

-- build number in the bottom right, hidden for good
local build = {}

local state = { name = "BuildNumber" }

function build.enabled()
    return config.Enabled and config.Widgets.BuildNumber
end

function build.tick()
    local w = hud.get("BuildNumber", "WBP_BuildNumber_C", "WBP_DebugInfoHud_C")
    if w then hud.apply(state, w, false, hud.Collapsed) end
end

function build.restore()
    hud.release(state)
end

return build
