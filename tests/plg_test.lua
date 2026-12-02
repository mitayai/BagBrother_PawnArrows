-- Run: lua5.1 tests/plg_test.lua PawnLevelGate.lua
-- Outside the game: fake Pawn and API, then check what the tooltip and other callers see.
local level, minLevels = 1, { ["boots4"] = 4, ["boots1"] = 1 }
UnitLevel = function() return level end
C_Item = { GetItemInfo = function(link) return "n", link, 1, 1, minLevels[link] end }
print = print
local seen = {}
PawnIsItemAnUpgrade = function(Item) return { { PercentUpgrade = 191 } }, nil end
local arrowCalls = {}
PawnShouldItemLinkHaveUpgradeArrow = function(link, checkLevel) arrowCalls[#arrowCalls + 1] = checkLevel; return not (checkLevel and (minLevels[link] or 0) > level) end
PawnUpdateTooltip = function(name) seen[#seen + 1] = PawnIsItemAnUpgrade({ Link = name }) and "upgrade" or "none" end
SlashCmdList = {}
dofile(arg[1])
local function check(label, got, want) print((got == want and "ok   " or "FAIL ") .. label .. ": " .. tostring(got)); if got ~= want then os.exit(1) end end
PawnUpdateTooltip("boots4"); check("tooltip, item needs 4, you are 1", seen[#seen], "none")
PawnUpdateTooltip("boots1"); check("tooltip, item needs 1, you are 1", seen[#seen], "upgrade")
check("outside a tooltip (compare window), same item", PawnIsItemAnUpgrade({ Link = "boots4" }) and "upgrade", "upgrade")
level = 4; PawnUpdateTooltip("boots4"); check("tooltip after reaching level 4", seen[#seen], "upgrade")
level = 1; PawnUpdateTooltip("unknown"); check("tooltip, item info not loaded yet", seen[#seen], "upgrade")
SlashCmdList.PAWNLEVELGATE("off"); PawnUpdateTooltip("boots4"); check("switched off", seen[#seen], "upgrade")
SlashCmdList.PAWNLEVELGATE("on"); PawnUpdateTooltip("boots4"); check("switched back on", seen[#seen], "none")
-- bag icons: a bag addon that leaves out the level argument (BagBrother does) now gets the check
level = 1
check("bag arrow, no level argument, item needs 4", PawnShouldItemLinkHaveUpgradeArrow("boots4"), false)
check("bag arrow, no level argument, item needs 1", PawnShouldItemLinkHaveUpgradeArrow("boots1"), true)
check("bag arrow, explicit false is kept (loot advisor)", PawnShouldItemLinkHaveUpgradeArrow("boots4", false), true)
check("bag arrow, explicit true", PawnShouldItemLinkHaveUpgradeArrow("boots4", true), false)
level = 4; check("bag arrow after reaching level 4", PawnShouldItemLinkHaveUpgradeArrow("boots4"), true)
level = 1; SlashCmdList.PAWNLEVELGATE("off")
check("bag arrow, switched off", PawnShouldItemLinkHaveUpgradeArrow("boots4"), true)
SlashCmdList.PAWNLEVELGATE("on")
