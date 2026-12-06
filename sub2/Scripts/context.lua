local UEHelpers = require("UEHelpers")
local config = require("config")
local hud = require("hud")

-- per tick snapshot of player + force show reasons
local ctx = {
    pawn = nil,
    pawnPath = nil,
    pc = nil,
    peek = false,
    pda = false,
    force = false,
}

local peekKey
local peekBroken = false
local lastPda, lastPdaSource

local function readPeek()
    if peekBroken or not config.PeekKey or config.PeekKey == "" or not hud.valid(ctx.pc) then
        return false
    end
    peekKey = peekKey or { KeyName = FName(config.PeekKey) }
    local ok, down = pcall(function() return ctx.pc:IsInputKeyDown(peekKey) end)
    if not ok then
        peekBroken = true
        hud.log("peek key disabled, IsInputKeyDown failed: " .. tostring(down))
        return false
    end
    return down == true
end

local function readPda()
    local screen = hud.get("PDAScreen", "WBP_PDAScreen_C", "WBP_MainScreen_C", { interval = 3.0 })
    if screen then
        local ok, active = pcall(function() return screen:IsActivated() end)
        if ok and type(active) == "boolean" then return active, "IsActivated" end
    end
    -- radial bars swap their icon for numbers while the pda is open
    local stat = hud.get("VitalTextHealth", "CommonTextBlock", { "WBP_RadialBar_Health.", ".Numeric_stat" })
    if stat then return hud.getVisibility(stat) == hud.SelfHitTestInvisible, "Numeric_stat" end
    return false, "none"
end

function ctx.update()
    ctx.pc = UEHelpers.GetPlayerController()
    if not hud.valid(ctx.pc) then ctx.pc = nil end
    ctx.pawn = UEHelpers.GetPlayer()
    if hud.valid(ctx.pawn) then
        ctx.pawnPath = ctx.pawn:GetFullName():match("^%S+%s+(.+)$")
    else
        ctx.pawn, ctx.pawnPath = nil, nil
    end

    local peek = readPeek()
    if peek ~= ctx.peek then hud.debug("peek " .. (peek and "down" or "up")) end
    ctx.peek = peek

    local pda, source = false, "off"
    if config.ShowWhilePda then pda, source = readPda() end
    if pda ~= lastPda or source ~= lastPdaSource then
        hud.debug("pda " .. (pda and "open" or "closed") .. " (" .. source .. ")")
        lastPda, lastPdaSource = pda, source
    end
    ctx.pda = pda

    ctx.force = ctx.peek or ctx.pda
end

return ctx
