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

local function matches(name, filters)
    if type(filters) == "string" then filters = { filters } end
    for _, f in ipairs(filters or {}) do
        if not name:find(f, 1, true) then return false end
    end
    return true
end

-- live widgets sit under /Engine/Transient, blueprint templates under /Game/... and must be skipped
local function findLive(className, filters, anyPath)
    local all = FindAllOf(className)
    if not all then return nil end
    for _, o in ipairs(all) do
        if hud.valid(o) then
            local name = o:GetFullName()
            if (anyPath or name:find("/Engine/Transient.", 1, true)) and matches(name, filters) then
                return o
            end
        end
    end
    return nil
end

-- cached lookup, retries at most once per interval while missing
-- opts.anyPath allows non transient objects (attribute sets live in the level)
function hud.get(key, className, filters, opts)
    local w = cache[key]
    if hud.valid(w) then return w end
    cache[key] = nil
    local now = os.clock()
    if (nextAttempt[key] or 0) > now then return nil end
    nextAttempt[key] = now + ((opts and opts.interval) or REBIND_INTERVAL)
    w = findLive(className, filters, opts and opts.anyPath)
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

-- state tracks what we changed so we only ever undo our own hiding
function hud.apply(state, w, show, hideVis)
    if state.widget ~= w then
        state.widget, state.hidden, state.original = w, false, nil
    end
    local vis = hud.getVisibility(w)
    if vis == nil then return end
    if show then
        if state.hidden then
            if vis == hideVis then hud.setVisibility(w, state.original) end
            state.hidden = false
        end
        return
    end
    if state.hidden then
        if vis ~= hideVis then
            state.fights = (state.fights or 0) + 1
            hud.debug(state.name .. " visibility reset by game (" .. state.fights .. ")")
            hud.setVisibility(w, hideVis)
        end
        return
    end
    -- game already hides it, leave it alone
    if vis == hud.Collapsed or vis == hud.Hidden then return end
    state.original, state.hidden = vis, true
    hud.setVisibility(w, hideVis)
end

function hud.release(state)
    local w = state.widget
    if state.hidden and hud.valid(w) and state.original ~= nil then
        hud.setVisibility(w, state.original)
    end
    state.hidden = false
end

function hud.isA(o, classPath)
    local ok, v = pcall(function() return o:IsA(classPath) end)
    return ok and v == true
end

function hud.getText(w)
    local ok, s = pcall(function() return w:GetText():ToString() end)
    if ok and type(s) == "string" then return s end
    return nil
end

-- depth first search through nested user widgets for a text block matching pred
function hud.findText(root, pred, depth)
    depth = depth or 0
    if not hud.valid(root) or depth > 20 then return nil end
    if hud.isA(root, "/Script/UMG.TextBlock") then
        local s = hud.getText(root)
        if s and pred(s) then return root end
    end
    if hud.isA(root, "/Script/UMG.UserWidget") then
        local ok, child = pcall(function() return root.WidgetTree.RootWidget end)
        if ok then
            local found = hud.findText(child, pred, depth + 1)
            if found then return found end
        end
    end
    if hud.isA(root, "/Script/UMG.PanelWidget") then
        local ok, count = pcall(function() return root:GetChildrenCount() end)
        for i = 0, (ok and count or 0) - 1 do
            local okc, child = pcall(function() return root:GetChildAt(i) end)
            if okc then
                local found = hud.findText(child, pred, depth + 1)
                if found then return found end
            end
        end
    end
    return nil
end

local function getOpacity(w)
    local ok, v = pcall(function() return w:GetRenderOpacity() end)
    if ok and type(v) == "number" then return v end
    return nil
end

local function setOpacity(w, v)
    pcall(function() w:SetRenderOpacity(v) end)
end

-- opacity based hide with a fade, visibility is left to the game
function hud.fade(state, w, show, dt)
    if state.widget ~= w then
        state.widget, state.alpha, state.applied = w, 1, nil
        state.original = getOpacity(w) or 1
    end
    local target = show and 1 or 0
    local duration = show and config.FadeInSeconds or config.FadeOutSeconds
    if not duration or duration <= 0 then
        state.alpha = target
    elseif state.alpha < target then
        state.alpha = math.min(target, state.alpha + dt / duration)
    elseif state.alpha > target then
        state.alpha = math.max(target, state.alpha - dt / duration)
    end

    local wanted = state.original * state.alpha
    local current = getOpacity(w)
    if current == nil then return end
    if state.applied and math.abs(current - state.applied) > 0.001 then
        state.fights = (state.fights or 0) + 1
        hud.debug(state.name .. " opacity reset by game (" .. state.fights .. ")")
    end
    if math.abs(current - wanted) > 0.001 then setOpacity(w, wanted) end
    state.applied = wanted
end

function hud.unfade(state)
    local w = state.widget
    if state.applied and hud.valid(w) then setOpacity(w, state.original or 1) end
    state.alpha, state.applied = 1, nil
end

return hud
