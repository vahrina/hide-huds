local config = require("config")
local hud = require("hud")
local ctx = require("context")
local vitals = require("widgets.vitals")

local widgets = {
    (require("widgets.build")),
    (require("widgets.background")),
    vitals.new("Health"),
    vitals.new("Food"),
    vitals.new("Water"),
    vitals.new("Oxygen"),
    (require("widgets.depth")),
    (require("widgets.quickslots")),
}

-- clamp so a loading hitch doesnt skip a whole fade or idle timer
local MAX_DT = 0.25
local lastTime = os.clock()

local function tick()
    local now = os.clock()
    local dt = math.min(math.max(now - lastTime, 0), MAX_DT)
    lastTime = now

    local ok, err = pcall(ctx.update)
    if not ok then
        hud.log("context failed: " .. tostring(err))
        return
    end
    for _, w in ipairs(widgets) do
        ok, err = pcall(function()
            if w.enabled() then w.tick(dt, ctx) else w.restore() end
        end)
        if not ok then hud.log("tick failed: " .. tostring(err)) end
    end
end

-- runs on the game thread, nothing queues up while the game is busy
LoopInGameThreadAfterFrames(config.TickFrames, tick)

hud.log("loaded")
