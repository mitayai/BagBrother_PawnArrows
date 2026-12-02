-- Run: lua5.1 tests/arrows_missing_test.lua BagBrother_PawnArrows.lua
-- If BagBrother or Pawn changed their code, say so and change nothing.
local out = {}
print = function(...) out[#out + 1] = table.concat({ ... }, " ") end
SlashCmdList = {}
local original = function() return "original" end
BagBrother = { Item = { IsUpgrade = original, UpdateUpgradeIcon = function() end } }
PawnShouldItemLinkHaveUpgradeArrow = nil
hooksecurefunc = function() error("must not hook") end
dofile(arg[1])
local ok = BagBrother.Item.IsUpgrade == original and out[1] and out[1]:find("nothing was changed")
io.write((ok and "ok   " or "FAIL ") .. "Pawn missing: nothing replaced, user told\n")
BagBrother, PawnShouldItemLinkHaveUpgradeArrow = nil, function() end
out = {}; dofile(arg[1])
io.write((out[1] and "ok   " or "FAIL ") .. "BagBrother missing: user told\n")
os.exit((ok and out[1]) and 0 or 1)
