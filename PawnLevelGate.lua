-- PawnLevelGate: Pawn's tooltips stop calling an item an upgrade while you are below its required level.
-- SPDX-License-Identifier: GPL-3.0-only
--
-- Pawn already skips such items for the green arrow on bag icons, but not for the "+% upgrade"
-- text on tooltips. This addon changes only what the tooltip code sees, by wrapping two of Pawn's
-- global functions while it builds a tooltip. Pawn's own files are not edited, so Pawn can update.

local ADDON = "PawnLevelGate"
local PREFIX = "|cff33ccff" .. ADDON .. "|r: "

local inTooltip = false

local function Settings()
    PawnLevelGateDB = PawnLevelGateDB or {}
    if PawnLevelGateDB.enabled == nil then PawnLevelGateDB.enabled = true end
    return PawnLevelGateDB
end

-- true when the item needs a higher level than the player has; false when it does not or is unknown
local function AboveLevel(Item)
    local link = type(Item) == "table" and Item.Link
    if not link then return false end
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not getInfo then return false end
    local ok, _, _, _, _, minLevel = pcall(getInfo, link)
    return ok and type(minLevel) == "number" and minLevel > UnitLevel("player")
end

local originalUpdateTooltip = _G.PawnUpdateTooltip
local originalIsUpgrade = _G.PawnIsItemAnUpgrade

if type(originalUpdateTooltip) ~= "function" or type(originalIsUpgrade) ~= "function" then
    print(PREFIX .. "Pawn's functions were not found, so nothing was changed. Is Pawn up to date?")
    return
end

-- Everything else Pawn does with upgrades (its comparison window, advisors) is left alone:
-- the gate is on only while a tooltip is being built.
_G.PawnUpdateTooltip = function(...)
    inTooltip = true
    local ok, err = pcall(originalUpdateTooltip, ...)
    inTooltip = false
    if not ok then error(err, 0) end
end

_G.PawnIsItemAnUpgrade = function(Item, ...)
    if inTooltip and Settings().enabled and AboveLevel(Item) then return nil end
    return originalIsUpgrade(Item, ...)
end

SLASH_PAWNLEVELGATE1 = "/plg"
SlashCmdList["PAWNLEVELGATE"] = function(msg)
    local cfg = Settings()
    local cmd = (msg or ""):lower():match("^(%S*)")
    if cmd == "on" or cmd == "off" then
        cfg.enabled = cmd == "on"
    elseif cmd ~= "" then
        print(PREFIX .. "/plg [on | off]")
        return
    end
    print(PREFIX .. (cfg.enabled and "on: tooltips hide upgrades for items above your level." or "off: Pawn behaves as usual."))
end
