local hud = require("hud")
local config = require("config")

-- health / food / water / oxygen radial bars, each hides on its own
-- shows on gain or sharp drop, stays up while below its threshold
local vitals = {}

local function smallBar(name)
    return { class = "WBP_RadialBar_Small_C", filters = { name }, text = { name .. ".", ".Numeric_stat" } }
end

local DEFS = {
    Health = { widget = smallBar("WBP_RadialBar_Health"), set = "UWEHealthAttributeSet", cur = "Health", max = "MaxHealth", threshold = "HealthShowBelow" },
    Food = { widget = smallBar("WBP_RadialBar_Food"), set = "UWESurvivalAttributeSet", cur = "Food", max = "MaxFood", threshold = "FoodShowBelow" },
    Water = { widget = smallBar("WBP_RadialBar_Water"), set = "UWESurvivalAttributeSet", cur = "Water", max = "MaxWater", threshold = "WaterShowBelow" },
    -- oxygen text is seconds left, not a percentage, so no text fallback
    -- oxygen drains in whole units (~2% of a small tank), so drops never count as activity
    Oxygen = { widget = { class = "Overlay", filters = { "WBP_HUD_RadialBars.", ".Overlay_Oxygen" } }, set = "UWESurvivalAttributeSet", cur = "Oxygen", max = "MaxOxygen", threshold = "OxygenShowBelow", ignoreDrops = true },
}

-- per tick deltas, slow food / water drain stays under DROP
local RISE = 0.005
local DROP = 0.015

function vitals.new(name)
    local def = DEFS[name]
    local self = {}
    local state = { name = name }
    local last, timer, source = nil, 0, nil

    local function bar()
        return hud.get("Vital" .. name, def.widget.class, def.widget.filters)
    end

    local function fromAttributes(ctx)
        if not ctx.pawnPath then return nil end
        local set = hud.get(def.set .. "@" .. ctx.pawnPath, def.set, ctx.pawnPath .. ".", { anyPath = true })
        if not set then return nil end
        local ok, frac = pcall(function()
            local cur = set[def.cur].CurrentValue
            local max = set[def.max].CurrentValue
            if type(cur) ~= "number" or type(max) ~= "number" or max <= 0 then return nil end
            return cur / max
        end)
        if ok then return frac end
        return nil
    end

    local function fromText()
        if not def.widget.text then return nil end
        local t = hud.get("VitalText" .. name, "CommonTextBlock", def.widget.text)
        if not t then return nil end
        local ok, s = pcall(function() return t:GetText():ToString() end)
        if not ok or type(s) ~= "string" then return nil end
        local n = tonumber((s:gsub("[^%d%.]", "")))
        return n and n / 100
    end

    local function fraction(ctx)
        local frac, src = fromAttributes(ctx), "attributes"
        if frac == nil then frac, src = fromText(), "text" end
        if frac == nil then src = "none" end
        if src ~= source then
            hud.debug(name .. " value source: " .. src)
            source = src
        end
        return frac
    end

    function self.enabled()
        return config.Enabled and config.Widgets[name]
    end

    function self.tick(dt, ctx)
        local w = bar()
        if not w then return end
        local frac = fraction(ctx)
        if frac ~= nil then
            if last ~= nil then
                local d = frac - last
                if d > RISE or (d < -DROP and not def.ignoreDrops) then timer = config.IdleSeconds end
            end
            last = frac
        end
        if timer > 0 then timer = timer - dt end
        -- unknown value shows, never hide blind
        local low = frac == nil or frac < config[def.threshold]
        hud.fade(state, w, ctx.force or timer > 0 or low, dt)
    end

    function self.restore()
        hud.unfade(state)
        last, timer = nil, 0
    end

    return self
end

return vitals
