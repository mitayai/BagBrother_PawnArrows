-- Run: lua5.1 tests/bagnon_only_test.lua BagBrother_PawnArrows.lua
-- Bagnon carries its own copy of the item class; with only that present the addon must still patch it.
-- An upgrade arrow must win over BagBrother's junk icon, whichever of the two updates runs last.
UnitLevel = function() return 5 end
wipe = function(t) for k in pairs(t) do t[k] = nil end end
ITEM_MIN_LEVEL = "Requires Level %d"
UIParent = {}
C_AddOns = { IsAddOnLoaded = function() return true end }
SlashCmdList = {}
print = function() end
function CreateFrame()
  local f = {}
  function f:SetOwner() end function f:ClearLines() end function f:SetHyperlink() end
  function f:NumLines() return 2 end function f:RegisterEvent() end function f:SetScript() end
  return f
end
C_Item = { GetItemInfo = function() return "n", "l", 0, 1, 1 end }
_G["BagBrother_PawnArrowsScannerTextLeft2"] = { GetText = function() return "x" end, GetTextColor = function() return 1, 1, 1 end }
local pawn = true
function PawnShouldItemLinkHaveUpgradeArrow() return pawn end
local function icon() local i = { shown = false } function i:SetShown(v) self.shown = v and true or false end
  function i:Hide() self.shown = false end function i:IsShown() return self.shown end
  function i:SetDesaturated() end function i:SetVertexColor() end return i end
local Item = {}
function Item:IsUpgrade() return false end
function Item:UpdateUpgradeIcon() local u = self:IsUpgrade(); self.UpgradeIcon:SetShown(u) end
local junkWanted = true
function Item:UpdateBorder() self.JunkIcon:SetShown(junkWanted) end
Bagnon = { Item = Item }
hooksecurefunc = function(t, name, fn) local orig = t[name]; t[name] = function(...) local r = orig(...); fn(...); return r end end
dofile(arg[1])
local fails = 0
local function check(ok, msg) io.write((ok and "ok   " or "FAIL ") .. msg .. "\n"); if not ok then fails = fails + 1 end end
local function slot() return setmetatable({ info = { hyperlink = "l" }, UpgradeIcon = icon(), JunkIcon = icon() }, { __index = Item }) end
local s = slot(); s:UpdateBorder(); s:UpdateUpgradeIcon()
check(s.UpgradeIcon.shown and not s.JunkIcon.shown, "junk shown first, then arrow: arrow wins")
s = slot(); s:UpdateUpgradeIcon(); s:UpdateBorder()
check(s.UpgradeIcon.shown and not s.JunkIcon.shown, "arrow first, then junk update: arrow still wins")
pawn = false
s = slot(); s:UpdateBorder(); s:UpdateUpgradeIcon()
check(not s.UpgradeIcon.shown and s.JunkIcon.shown, "not an upgrade: junk icon stays")
os.exit(fails == 0 and 0 or 1)
