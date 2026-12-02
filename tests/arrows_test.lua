-- Run: lua5.1 tests/arrows_test.lua BagBrother_PawnArrows.lua
-- Outside the game: stand-ins for BagBrother's item class (its two methods copied from its source),
-- Pawn, the item API and a tooltip, to check which colour each kind of item gets.
local level = 2
UnitLevel = function() return level end
ITEM_MIN_LEVEL, ITEM_CLASSES_ALLOWED, ITEM_RACES_ALLOWED = "Requires Level %d", "Classes: %s", "Races: %s"
wipe = function(t) for k in pairs(t) do t[k] = nil end end
UIParent = {}
C_AddOns = { IsAddOnLoaded = function(n) return n == "Pawn" end }
SlashCmdList = {}
local printed = {}
print = function(...) printed[#printed + 1] = table.concat({ ... }, " ") end

-- items: link -> { minLevel, lines = { {text, {r,g,b}, right?} }, pawn = true|false|nil }
local WHITE, RED = { 1, 1, 1 }, { 1, 0.125, 0.125 }
local items = {
    green  = { min = 1,  pawn = true, lines = { { "Boots" }, { "Feet", WHITE, "Mail" } } },
    level  = { min = 10, pawn = true, lines = { { "Boots" }, { "Requires Level 10", RED } } },
    levelByInfoOnly = { min = 10, pawn = true, lines = { { "Boots" }, { "Requires Level 10", WHITE } } },
    train  = { min = 1,  pawn = true, lines = { { "Gun" }, { "Main Hand", WHITE, "Gun" }, { "Gun", RED, true } } },
    both   = { min = 10, pawn = true, lines = { { "Gun" }, { "Requires Level 10", RED }, { "Gun", RED, true } } },
    other  = { min = 1,  pawn = true, lines = { { "Dagger" }, { "Classes: Rogue", RED } } },
    notup  = { min = 1,  pawn = false, lines = { { "Boots" } } },
    throttled = { min = 1, pawn = nil, lines = { { "Boots" } } },
    unloaded  = { min = nil, pawn = true, lines = { { "Boots" } } },
    notip     = { min = 1, pawn = true, lines = {} },
}
local current
function PawnShouldItemLinkHaveUpgradeArrow(link, checkLevel)
    local it = items[link]
    if checkLevel and it.min and it.min > level then return false end   -- Pawn's own level check
    return it.pawn
end
C_Item = { GetItemInfo = function(link) return "n", link, 1, 1, items[link].min end }

-- tooltip stand-in: font strings named like the addon's scanner expects
local tooltipLines = {}
function CreateFrame(kind, name)
    local f = {}
    function f:SetOwner() end
    function f:ClearLines() tooltipLines = {} end
    function f:SetHyperlink(link)
        for i, l in ipairs(items[link].lines) do
            local text, color, right = l[1], l[2] or WHITE, l[3]
            local left, rightFs = { t = (right and right ~= true) and "" or text, c = color }, { t = (right and right ~= true) and right or (right == true and text or ""), c = color }
            if right == true then left.t = "" end
            _G[name .. "TextLeft" .. i] = { GetText = function() return left.t end, GetTextColor = function() return unpack(left.c) end }
            _G[name .. "TextRight" .. i] = { GetText = function() return rightFs.t end, GetTextColor = function() return unpack(rightFs.c) end }
            tooltipLines[#tooltipLines + 1] = l
        end
    end
    function f:NumLines() return #tooltipLines end
    function f:RegisterEvent() end
    function f:SetScript() end
    return f
end

-- BagBrother's item class: these two methods are copied from core/classes/item.lua
local Item = {}
function Item:IsUpgrade()
    if self.info and self.info.hyperlink and C_AddOns.IsAddOnLoaded('Pawn') then
        return PawnShouldItemLinkHaveUpgradeArrow(self.info.hyperlink)
    end
    return false
end
function Item:UpdateUpgradeIcon()
    local isUpgrade = self:IsUpgrade()
    self.UpgradeIcon:SetShown(isUpgrade)
    if isUpgrade == nil then self.retry = true end
end
BagBrother = { Item = Item }
hooksecurefunc = function(t, name, hook) local o = t[name]; t[name] = function(...) o(...); hook(...) end end
dofile(arg[1])

local function button(link)
    local icon = { shown = false, desat = false, color = { 1, 1, 1 } }
    function icon:SetShown(v) self.shown = v and true or false end
    function icon:SetDesaturated(v) self.desat = v end
    function icon:SetVertexColor(r, g, b) self.color = { r, g, b } end
    return setmetatable({ info = link and { hyperlink = link }, UpgradeIcon = icon }, { __index = Item })
end
local failed = false
local function expect(label, b, shown, color, retry)
    local i = b.UpgradeIcon
    local got = (i.shown and (i.desat and (i.color[1] == 1 and i.color[2] > 0.5 and "orange" or "red") or "green") or "hidden") .. (b.retry and " +retry" or "")
    local want = shown .. (retry and " +retry" or "")
    print = io.write and function(...) io.write(table.concat({ ... }, " "), "\n") end or print
    io.write((got == want and "ok   " or "FAIL ") .. label .. ": " .. got .. "\n")
    if got ~= want then failed = true end
end
local function show(link) local b = button(link); Item.UpdateUpgradeIcon(b); return b end

expect("usable now: green arrow", show("green"), "green")
expect("needs level 10 (red tooltip line): red arrow", show("level"), "red")
expect("needs level 10 (only the item info says so): red arrow", show("levelByInfoOnly"), "red")
expect("weapon type you have no skill for: orange arrow", show("train"), "orange")
expect("level and skill missing: level wins, red arrow", show("both"), "red")
expect("class restricted: no arrow", show("other"), "hidden")
expect("Pawn says not an upgrade: no arrow", show("notup"), "hidden")
expect("Pawn is throttled: ask again", show("throttled"), "hidden", nil, true)
expect("item info not loaded: ask again", show("unloaded"), "hidden", nil, true)
expect("tooltip not ready: ask again", show("notip"), "hidden", nil, true)
expect("empty slot: no arrow", show(nil), "hidden")

local b = show("level"); b.info.hyperlink = "green"; Item.UpdateUpgradeIcon(b)
expect("same button reused for a usable item: back to green", b, "green")
level = 10; BagBrother.Item.IsUpgrade(button("level")); SlashCmdList.BAGBROTHERPAWNARROWS("check level")   -- clears cache
expect("after reaching level 10: green arrow", show("level"), "green")
level = 2; SlashCmdList.BAGBROTHERPAWNARROWS("off")
expect("switched off: BagBrother's behaviour, level ignored, plain green", show("level"), "green")
SlashCmdList.BAGBROTHERPAWNARROWS("on")
expect("switched on again", show("level"), "red")
SlashCmdList.BAGBROTHERPAWNARROWS("check train")
os.exit(failed and 1 or 0)
