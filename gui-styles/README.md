# GUI presets

Ready screens, each preset in one complete style: code, icons, patterns and motion. Take one, change its colors and pictures, and it is yours.

## [Jelly Pop](jelly-pop/README.md)
[![Jelly Pop](jelly-pop/preview/cover.webp)](jelly-pop/README.md)

Loud, round and shiny.
- **For:** simulators, collecting, eggs and pets, tycoons
- **Screens:** HUD, shop, collection book, sell, settings, backpack, free gift, 3 side panels
- **[See every screen](jelly-pop/README.md#the-screens)**, or take it: `gamekit gui jelly-pop ../MyGame`

## [Night Harbor](night-harbor/README.md)
[![Night Harbor](night-harbor/preview/cover.webp)](night-harbor/README.md)

Dark glass, bright offers and a winter event.
- **For:** fishing, adventure, events and seasons, any game with a dark world
- **Screens:** HUD with quests and slots, daily login, event pass, exclusive store, luck machine, enchant store with index
- **[See every screen](night-harbor/README.md#the-screens)**, or take it: `gamekit gui night-harbor ../MyGame`

## [Sunny Patch](sunny-patch/README.md)
[![Sunny Patch](sunny-patch/preview/cover.webp)](sunny-patch/README.md)

Black see-through windows, comic letters and an upgrade tree.
- **For:** farming, tycoons, collecting, bright and simple games
- **Screens:** HUD with day bar, menu and slots, exclusive shop, upgrade tree of hexagons, rebirth, index with tabs and milestones, clans, item shop
- **[See every screen](sunny-patch/README.md#the-screens)**, or take it: `gamekit gui sunny-patch ../MyGame`

## How to use one
**Into Studio:** drag the `.rbxmx` of the preset into ReplicatedStorage and press Play. One folder, nothing else to place.
**Into a game folder:** `gamekit gui` shows the list, `gamekit gui jelly-pop ../MyGame` copies code and pictures.
Both need the pictures uploaded once, the page of the preset says how. Tip: right click the folder in Studio and choose Save to Roblox, then it waits in the Toolbox for your next game.

A new preset is a folder here with `preset.json`, `README.md`, `src/`, `images/`, `preview/` and the packed `.rbxmx`. In `preview/` goes one Studio picture of each screen and a `cover.webp` for this page, only of our own screens. The command finds it by itself.

How to rebuild a style from screenshots, and the rules behind it: [guide 39](../docs/playbook/39-GUI-STYLES.md).
`preview/` draws the Luau screens as pictures without Studio: `npm install`, then `node shot.mjs out Shop,Index`. `STYLE=night-harbor` in front picks another preset.
