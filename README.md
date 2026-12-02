# PawnLevelGate

A small companion addon for **World of Warcraft: Forever**. [Pawn](https://www.curseforge.com/wow/addons/pawn)
puts a green "+% upgrade" line on item tooltips. This addon hides that line for items that need a
higher level than you have, because you can't use them yet.

Pawn already skips such items for the green arrow on bag icons. Only the tooltip text had no level
check, and Pawn has no option for it.

## How it works

While Pawn builds a tooltip, this addon makes its upgrade check answer "no upgrade" for an item
whose required level is above yours. Nothing in Pawn is edited, so Pawn can update normally.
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

Tested on 2026-12-01 with Pawn 2.14.11, outside the game: a stand-in for Pawn's two functions, run
under Lua 5.1, checking items above and at your level, the comparison case, items not yet loaded,
`/plg off`, and an error inside Pawn.

Not yet checked inside the game.

## License

Copyright (C) 2026 mitayai. Licensed under the [GNU General Public License, version 3](LICENSE)
(GPL-3.0-only). It comes with no warranty.
