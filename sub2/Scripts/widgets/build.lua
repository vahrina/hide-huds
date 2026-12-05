local hud = require("hud")
local config = require("config")

-- build number in the bottom right, hidden for good
local build = {}

local KEY = "BuildNumber"
local original
local fights = 0

local function widget()
    return hud.get(KEY, "WBP_BuildNumber_C", "WBP_DebugInfoHud_C")
end

function build.tick()
    local w = widget()
    if not w then return end
    local vis = hud.getVisibility(w)
    if vis == nil or vis == hud.Collapsed then return end
    if original == nil then
        original = vis
    else
        fights = fights + 1
        hud.debug("build number visibility reset by game (" .. fights .. ")")
    end
    hud.setVisibility(w, hud.Collapsed)
end

function build.restore()
    local w = widget()
    if w and original ~= nil then hud.setVisibility(w, original) end
    original = nil
end

function build.enabled()
    return config.Enabled and config.Widgets.BuildNumber
end

return build
