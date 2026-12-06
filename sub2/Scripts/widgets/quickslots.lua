local hud = require("hud")
local config = require("config")

-- quickslot bar, shows when the equipped tool changes, fades after IdleSeconds
local quickslots = {}

local state = { name = "Quickslots" }
local lastTool, lastPawn
local timer = 0

-- address of the equipped tool actor, false when empty handed
local function toolKey(pawn)
    local ok, tool = pcall(function() return pawn.NewTool end)
    if ok and hud.valid(tool) then return tool:GetAddress() end
    return false
end

function quickslots.enabled()
    return config.Enabled and config.Widgets.Quickslots
end

function quickslots.tick(dt, ctx)
    local w = hud.get("Quickslots", "WBP_QuickSlotsBar_C", "WBP_TopHud_C")
    if not w then return end
    -- show once on bind so the bar doesnt just vanish on load
    if state.widget ~= w then timer = config.IdleSeconds end

    if ctx.pawn then
        local tool = toolKey(ctx.pawn)
        -- a new pawn (load, respawn) is a fresh baseline, not a switch
        if ctx.pawnPath == lastPawn and tool ~= lastTool then timer = config.IdleSeconds end
        lastTool, lastPawn = tool, ctx.pawnPath
    end

    if timer > 0 then timer = timer - dt end
    hud.fade(state, w, ctx.force or timer > 0, dt)
end

function quickslots.restore()
    hud.unfade(state)
    timer = 0
end

return quickslots
