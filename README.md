# BagBrother_PawnArrows

An extension of **BagBrother's Pawn support**, for **World of Warcraft: Forever**. BagBrother is the
library behind the Bagnon bag addon. Wherever [Pawn](https://www.curseforge.com/wow/addons/pawn)
calls an item an upgrade, BagBrother puts a green arrow on its bag icon, even if you can't use the
item yet. This addon colours that arrow by whether you can use the item:

| Arrow | Meaning |
|---|---|
| **Green** | An upgrade you can use now |
| **Red** | An upgrade, but it needs a higher level |
| **Orange** | An upgrade, but you are missing something training could give you, such as a weapon or armour skill |
| none | Another class or race can use it, but you never can |

Pawn's own tooltips, including the "+% upgrade" lines, are left exactly as Pawn draws them.

## How it works

BagBrother has one method that asks Pawn whether an item is an upgrade, and one that shows the arrow.
This addon replaces the first, so Pawn answers without dropping items above your level, and adds a step
after the second that recolours the arrow (the arrow picture is turned grey, then tinted).

The colour comes from the item's tooltip and its required level:

- the required level is higher than yours: **red**
- the tooltip shows a requirement line in red for your class or race: no arrow
- the tooltip shows any other requirement line in red, such as a weapon type you have no skill in:
  **orange**
- otherwise: **green**

Nothing in Pawn or BagBrother is edited, so both can update. If either one changes the code this
relies on, the addon says so in chat and changes nothing.

## Requirements

- Bagnon with BagBrother (Bagnon carries its own copy of BagBrother's item code, and both copies are patched), or any addon that uses BagBrother's item buttons
- Pawn

## Commands

| Command | Effect |
|---|---|
| `/bbpa` | Show whether it is on |
| `/bbpa on` / `/bbpa off` | Turn it on or off (on by default). Close and reopen your bags afterwards |
| `/bbpa check <item link>` | Print the colour an item gets and the red tooltip lines behind it. Shift-click the item to paste its link |

## Installation

Copy this folder into `World of Warcraft/_forever_/Interface/AddOns/`, keeping the folder name
`BagBrother_PawnArrows`.

## Tested

Tested with Pawn 2.14.11 and Bagnon 12.1.16 on WoW Forever (project 1.60.1).

- **Outside the game:** stand-ins for BagBrother's item class (its two methods are copied from its
  source), Pawn, the item API and a tooltip, run under Lua 5.1. They cover each colour, items
  Pawn doesn't call upgrades, a throttled Pawn, item details not loaded yet, a button reused for a
  different item, reaching the required level, and switching the addon off.
- **In the game:** the addon loads, `/bbpa` reports it is on, and the upgrade arrows work on a
  level 4 character's bag icons, including showing the arrow instead of Bagnon's junk coin. The red,
  orange and "no arrow" cases have not been seen on real items yet, and the real tooltip's red lines
  have not been read, so those rules are untested. `/bbpa check` shows what the addon sees.

## Limits

- Only the bag arrow is coloured. Pawn's tooltip arrow stays green.
- A level-up or new skill clears the addon's memory, but bags show the new colours only after they
  refresh, for example when you close and reopen them.
- Orange is a guess: any other red requirement line counts, not only trainable skills.

## License

Copyright (C) 2026 mitayai. Licensed under the [GNU General Public License, version 3](LICENSE)
(GPL-3.0-only). It comes with no warranty.
