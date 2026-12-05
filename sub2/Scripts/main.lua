local config = require("config")
local hud = require("hud")

local widgets = {
    (require("widgets.build")),
}

local function tick()
    for _, w in ipairs(widgets) do
        local ok, err = pcall(function()
            if w.enabled() then w.tick() else w.restore() end
        end)
        if not ok then hud.log("tick failed: " .. tostring(err)) end
    end
end

LoopAsync(config.TickMs, function()
    ExecuteInGameThread(tick)
    return false
end)

hud.log("loaded")
