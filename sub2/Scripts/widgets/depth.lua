local hud = require("hud")
local config = require("config")

-- depth meter, only shown at or below DepthShowBelow meters
-- no depth attribute on the player, so the meter's own number is read back
local depth = {}

local state = { name = "Depth" }
local text, textOwner
local nextSearch = 0

local function hasDigit(s) return s:find("%d") ~= nil end

local function readMeters(w)
    if textOwner ~= w then text, textOwner = nil, w end
    if not hud.valid(text) then
        text = nil
        local now = os.clock()
        if now < nextSearch then return nil end
        nextSearch = now + 1.0
        text = hud.findText(w, hasDigit)
        if text then hud.debug("bound DepthText -> " .. text:GetFullName()) end
    end
    if not text then return nil end
    local s = hud.getText(text)
    local digits = s and s:gsub(",", ""):match("%d+%.?%d*")
    return digits and tonumber(digits)
end

function depth.enabled()
    return config.Enabled and config.Widgets.Depth
end

function depth.tick(dt, ctx)
    local w = hud.get("Depth", "WBP_DepthMeter_C", "WBP_HUDScreen_C")
    if not w then return end
    local meters = readMeters(w)
    -- unknown depth shows, never hide blind
    local show = ctx.force or meters == nil or meters >= config.DepthShowBelow
    hud.fade(state, w, show, dt)
end

function depth.restore()
    hud.unfade(state)
end

return depth
