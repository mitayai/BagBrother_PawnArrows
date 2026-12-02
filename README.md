# PawnLevelGate

A small companion addon for **World of Warcraft: Forever**. [Pawn](https://www.curseforge.com/wow/addons/pawn)
puts a green "+% upgrade" line on item tooltips and a green arrow on bag icons. This addon hides
both for items that need a higher level than you have, because you can't use them yet.

Pawn's own bag windows already skip such items, but two things don't, and Pawn has no option for
either: the tooltip text, and the arrows that bag addons such as Bagnon (through its BagBrother
library) draw, because they leave out Pawn's optional level argument.

## How it works

- **Tooltips:** while Pawn builds a tooltip, its upgrade check answers "no upgrade" for an item whose
  required level is above yours.
- **Bag arrows:** when a bag addon asks Pawn about an item without saying whether to check the level,
  the check is switched on. An explicit "false" (Pawn's loot advisor) is kept.

Nothing in Pawn is edited, so Pawn can update normally.
Pawn's comparison window and its loot, quest and reforging advisors are left alone.

If the item's details haven't loaded yet, nothing is hidden.

## Requirements

- Pawn (required)

## Commands

| Command | Effect |
|---|---|
| `/plg` | Show whether it is on |
| `/plg on` / `/plg off` | Turn it on or off (on by default) |

## Installation

Copy this folder into `World of Warcraft/_forever_/Interface/AddOns/`, keeping the folder name
`PawnLevelGate`.

## Tested

Tested with Pawn 2.14.11 and Bagnon 12.1.13 (BagBrother).

- **In the game (2026-12-02):** the tooltip upgrade line disappeared for boots that need level 10
  when comparing on a level 2 character.
- **Outside the game:** a stand-in for Pawn's three functions, run under Lua 5.1, checking items
  above and at your level, the comparison case, items not yet loaded, `/plg off`, bag arrows with
  and without the level argument, and an error inside Pawn.

Not yet checked in the game: the bag arrows.

## License

Copyright (C) 2026 mitayai. Licensed under the [GNU General Public License, version 3](LICENSE)
(GPL-3.0-only). It comes with no warranty.
