local config = require("config")

local hud = {}

-- ESlateVisibility
hud.Visible = 0
hud.Collapsed = 1
hud.Hidden = 2
hud.HitTestInvisible = 3
hud.SelfHitTestInvisible = 4

local REBIND_INTERVAL = 1.0

local cache = {}
local nextAttempt = {}

function hud.log(msg)
    print("[HideHud] " .. msg .. "\n")
end

function hud.debug(msg)
    if config.Debug then hud.log(msg) end
end

function hud.valid(o)
    if o == nil then return false end
    local ok, v = pcall(function() return o:IsValid() end)
    return ok and v == true
end

-- live widgets sit under /Engine/Transient, blueprint templates under /Game/... and must be skipped
local function findLive(className, pathContains)
    local all = FindAllOf(className)
    if not all then return nil end
    for _, o in ipairs(all) do
        if hud.valid(o) then
            local name = o:GetFullName()
            if name:find("/Engine/Transient.", 1, true)
                and (not pathContains or name:find(pathContains, 1, true)) then
                return o
            end
        end
    end
    return nil
end

-- cached lookup, retries at most once per REBIND_INTERVAL while missing
function hud.get(key, className, pathContains)
    local w = cache[key]
    if hud.valid(w) then return w end
    cache[key] = nil
    local now = os.clock()
    if (nextAttempt[key] or 0) > now then return nil end
    nextAttempt[key] = now + REBIND_INTERVAL
    w = findLive(className, pathContains)
    if w then
        cache[key] = w
        hud.debug("bound " .. key .. " -> " .. w:GetFullName())
    end
    return w
end

function hud.getVisibility(w)
    local ok, v = pcall(function() return w:GetVisibility() end)
    if ok then return v end
    return nil
end

function hud.setVisibility(w, vis)
    pcall(function() w:SetVisibility(vis) end)
end

return hud
