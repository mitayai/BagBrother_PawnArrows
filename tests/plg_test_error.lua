-- Run: lua5.1 tests/plg_test_error.lua PawnLevelGate.lua
-- An error inside Pawn's tooltip code must pass through and must not leave the gate switched on.
UnitLevel = function() return 1 end
C_Item = { GetItemInfo = function(link) return "n", link, 1, 1, 4 end }
local broken = true
PawnIsItemAnUpgrade = function(Item) return { 1 } end
PawnShouldItemLinkHaveUpgradeArrow = function() return true end
PawnUpdateTooltip = function() if broken then error("Pawn broke") end end
SlashCmdList = {}
dofile(arg[1])
local ok, err = pcall(PawnUpdateTooltip, "x")
print((not ok and err:find("Pawn broke") and "ok   " or "FAIL ") .. "the error still reaches the caller: " .. tostring(err))
local up = PawnIsItemAnUpgrade({ Link = "boots4" })
print((up and "ok   " or "FAIL ") .. "gate is off again after the error")
-- Pawn missing or renamed: say so and change nothing
PawnUpdateTooltip, PawnIsItemAnUpgrade, PawnShouldItemLinkHaveUpgradeArrow = nil, nil, nil
dofile(arg[1])
print((PawnUpdateTooltip == nil and "ok   " or "FAIL ") .. "nothing installed when Pawn's functions are missing")
