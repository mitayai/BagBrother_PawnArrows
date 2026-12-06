-- BagBrother_PawnArrows: an extension of BagBrother's Pawn support.
-- SPDX-License-Identifier: GPL-3.0-only
--
-- BagBrother (the library behind Bagnon) puts Pawn's green upgrade arrow on a bag icon whenever
-- Pawn calls the item an upgrade, even if you can't use it yet. This addon replaces the one
-- BagBrother method that asks Pawn, and recolours the arrow after BagBrother draws it:
--   green   an upgrade you can use now
--   red     an upgrade, but it needs a higher level
--   orange  an upgrade, but you lack something that training could give (such as a weapon skill)
-- Nothing in Pawn or BagBrother is edited, and Pawn's own tooltips are not changed.

local ADDON = "BagBrother_PawnArrows"
local PREFIX = "|cff33ccff" .. ADDON .. "|r: "

local COLORS = { red = { 1, 0.25, 0.25 }, orange = { 1, 0.6, 0.1 } }

local function Settings()
    BagBrotherPawnArrowsDB = BagBrotherPawnArrowsDB or {}
    if BagBrotherPawnArrowsDB.enabled == nil then BagBrotherPawnArrowsDB.enabled = true end
    return BagBrotherPawnArrowsDB
end

-- Bagnon includes BagBrother's bag code in its own copy (BagBrother\core\core.xml), so the item class
-- that draws your bag icons lives under the global "Bagnon"; BagBrother has its own under "BagBrother".
-- Every copy that exists gets patched.
local candidates, missing = {}, {}
for _, name in ipairs({ "Bagnon", "BagBrother" }) do
    local addon = _G[name]
    local Item = addon and addon.Item
    if not addon then
        missing[#missing + 1] = "global " .. name
    elseif not Item then
        missing[#missing + 1] = name .. ".Item"
    elseif type(Item.IsUpgrade) ~= "function" or type(Item.UpdateUpgradeIcon) ~= "function" then
        missing[#missing + 1] = name .. ".Item.IsUpgrade/UpdateUpgradeIcon"
    else
        candidates[#candidates + 1] = { name = name, Item = Item }
    end
end
if type(_G.PawnShouldItemLinkHaveUpgradeArrow) ~= "function" then
    missing = { "PawnShouldItemLinkHaveUpgradeArrow" }
    candidates = {}
end
if #candidates == 0 then
    local why = table.concat(missing, ", ")
    print(PREFIX .. "not active, could not find: " .. why)
    SLASH_BAGBROTHERPAWNARROWS1 = "/bbpa"
    SlashCmdList["BAGBROTHERPAWNARROWS"] = function() print(PREFIX .. "not active, could not find: " .. why) end
    return
end

---------------------------------------------------------------------------
-- Reading what stops you from using an item
---------------------------------------------------------------------------

-- turns a Blizzard format string such as "Requires Level %d" into a Lua pattern
local function PatternOf(format)
    if type(format) ~= "string" then return nil end
    local pattern = format:gsub("%%d", "\1"):gsub("%%s", "\2")
    pattern = pattern:gsub("[%^%$%(%)%.%[%]%*%+%-%?%%]", "%%%0"):gsub("\1", "%%d+"):gsub("\2", ".+")
    return "^" .. pattern
end
local LEVEL = PatternOf(_G.ITEM_MIN_LEVEL)
local CLASSES = PatternOf(_G.ITEM_CLASSES_ALLOWED)
local RACES = PatternOf(_G.ITEM_RACES_ALLOWED)

local scanner
local function Scanner()
    if not scanner then
        scanner = CreateFrame("GameTooltip", ADDON .. "Scanner", nil, "GameTooltipTemplate")
        scanner:SetOwner(UIParent, "ANCHOR_NONE")
    end
    return scanner
end

local function IsRed(r, g, b) return r and r > 0.8 and g < 0.35 and b < 0.35 end

-- Returns { level = bool, restricted = bool, other = { text, ... } } for the red lines of an item's
-- tooltip, or nil when the tooltip is not ready (so the caller should ask again later).
local function RedLines(link)
    local ok, result = pcall(function()
        local tip = Scanner()
        tip:ClearLines()
        tip:SetOwner(UIParent, "ANCHOR_NONE")
        tip:SetHyperlink(link)
        local n = tip:NumLines()
        if not n or n < 2 then return nil end
        local found = { level = false, restricted = false, other = {} }
        for i = 2, n do
            for _, side in ipairs({ "Left", "Right" }) do
                local fs = _G[ADDON .. "ScannerText" .. side .. i]
                local text = fs and fs:GetText()
                if text and text ~= "" and IsRed(fs:GetTextColor()) then
                    if LEVEL and text:find(LEVEL) then found.level = true
                    elseif (CLASSES and text:find(CLASSES)) or (RACES and text:find(RACES)) then found.restricted = true
                    else found.other[#found.other + 1] = text end
                end
            end
        end
        return found
    end)
    return ok and result or nil
end

---------------------------------------------------------------------------
-- Deciding the colour
---------------------------------------------------------------------------

local cache = {} -- item link -> "green" | "red" | "orange" | "none"

-- nil means the item's details are not loaded yet
local function Classify(link)
    if cache[link] then return cache[link] end
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local minLevel = select(5, getInfo(link))
    if type(minLevel) ~= "number" then return nil end
    local red = RedLines(link)
    if not red then return nil end

    local state
    if red.restricted then state = "none"               -- another class or race can use it, you never can
    elseif minLevel > UnitLevel("player") then state = "red"  -- the number, not the line's colour, decides
    elseif #red.other > 0 then state = "orange"
    else state = "green" end
    cache[link] = state
    return state
end

local function Colour(icon, state)
    local c = COLORS[state]
    if c then
        icon:SetDesaturated(true)
        icon:SetVertexColor(c[1], c[2], c[3])
        icon.pawnArrowTinted = true
    elseif icon.pawnArrowTinted then
        icon:SetDesaturated(false)
        icon:SetVertexColor(1, 1, 1)
        icon.pawnArrowTinted = nil
    end
end

---------------------------------------------------------------------------
-- The two BagBrother hooks
---------------------------------------------------------------------------

-- An upgrade arrow outranks the junk (coin) icon: when the arrow shows, the junk icon is hidden so the
-- upgrade is not missed. Runs after both BagBrother updates, because either may show its icon last.
local function ArrowOverJunk(self)
    local arrow, junk = self.UpgradeIcon, self.JunkIcon
    if arrow and junk and Settings().enabled and arrow:IsShown() and junk:IsShown() then junk:Hide() end
end

local patched = {}
local function Patch(Item)
    if patched[Item] then return end
    patched[Item] = true
    local originalIsUpgrade = Item.IsUpgrade

    -- Replaces BagBrother's question to Pawn. Returns what BagBrother expects: true to show the arrow,
    -- false to hide it, nil to ask again soon.
    function Item:IsUpgrade()
        if not Settings().enabled then
            self.pawnArrowState = nil
            return originalIsUpgrade(self)
        end
        local link = self.info and self.info.hyperlink
        if not link or not (C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded)("Pawn") then
            self.pawnArrowState = nil
            return false
        end
        -- false: do not let Pawn drop items above your level, this addon colours them instead
        local isUpgrade = PawnShouldItemLinkHaveUpgradeArrow(link, false)
        if not isUpgrade then
            self.pawnArrowState = nil
            return isUpgrade
        end
        local state = Classify(link)
        if state == nil then return nil end
        if state == "none" then
            self.pawnArrowState = nil
            return false
        end
        self.pawnArrowState = state
        return true
    end

    -- runs after BagBrother has shown or hidden the arrow
    hooksecurefunc(Item, "UpdateUpgradeIcon", function(self)
        local icon = self.UpgradeIcon
        if icon then Colour(icon, Settings().enabled and self.pawnArrowState or nil) end
        ArrowOverJunk(self)
    end)

    if type(Item.UpdateBorder) == "function" then
        hooksecurefunc(Item, "UpdateBorder", ArrowOverJunk)
    end

end

for _, c in ipairs(candidates) do Patch(c.Item) end

-- a new level or skill can change the answer
local events = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "SPELLS_CHANGED" }) do pcall(events.RegisterEvent, events, e) end
events:SetScript("OnEvent", function() wipe(cache) end)

---------------------------------------------------------------------------
-- /bbpa
---------------------------------------------------------------------------

SLASH_BAGBROTHERPAWNARROWS1 = "/bbpa"
SlashCmdList["BAGBROTHERPAWNARROWS"] = function(msg)
    local cfg = Settings()
    local cmd, rest = (msg or ""):match("^(%S*)%s*(.-)$")
    cmd = cmd:lower()
    if cmd == "on" or cmd == "off" then
        cfg.enabled = cmd == "on"
        wipe(cache)
        print(PREFIX .. (cfg.enabled and "on. Close and reopen your bags to refresh them." or "off: BagBrother behaves as usual. Close and reopen your bags."))
    elseif cmd == "check" and rest ~= "" then
        -- shift-click an item into the chat box after "/bbpa check" to see why it got its colour
        local link = rest:match("|H(item:[^|]+)|h") and rest:match("(|c%x+|Hitem:.-|h.-|h|r)") or rest
        wipe(cache)
        local red = RedLines(link)
        local state = Classify(link)
        print(PREFIX .. rest .. ": " .. tostring(state or "not ready, try again") ..
            (red and (" | level line " .. tostring(red.level) .. ", class/race restricted " .. tostring(red.restricted) ..
            ", other red lines: " .. (#red.other > 0 and table.concat(red.other, "; ") or "none")) or ""))
    elseif cmd == "" then
        print(PREFIX .. (cfg.enabled and "on" or "off") .. ". /bbpa on | off | check <item link>")
    else
        print(PREFIX .. "/bbpa on | off | check <item link>")
    end
end
