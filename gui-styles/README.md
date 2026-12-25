# GUI presets

Ready screens, each preset in one complete style: code, icons, patterns and motion. Take one, change its colors and pictures, and it is yours.

| Preset | For | Screens |
|---|---|---|
| [Jelly Pop](jelly-pop/README.md) | simulators, collecting, eggs and pets, tycoons | HUD, shop, collection book, sell, settings, backpack, free gift, 3 side panels |
| [Night Harbor](night-harbor/README.md) | fishing, adventure, events and seasons, any game with a dark world | HUD with quests and slots, daily login, event pass, exclusive store, luck machine, enchant store with index |
| [Sunny Patch](sunny-patch/README.md) | farming, tycoons, collecting, bright and simple games | HUD with day bar, menu and slots, exclusive shop, upgrade tree of hexagons, rebirth, index with tabs and milestones, clans, item shop |

**Into Studio:** drag the `.rbxmx` of the preset into ReplicatedStorage and press Play. One folder, nothing else to place.
**Into a game folder:** `gamekit gui` shows the list, `gamekit gui jelly-pop ../MyGame` copies code and pictures.
Both need the pictures uploaded once, the page of the preset says how. Tip: right click the folder in Studio and choose Save to Roblox, then it waits in the Toolbox for your next game.

A new preset is a folder here with `preset.json`, `README.md`, `src/`, `images/` and the packed `.rbxmx`. The command finds it by itself.

How to rebuild a style from screenshots, and the rules behind it: [guide 39](../docs/playbook/39-GUI-STYLES.md).
`preview/` draws the Luau screens as pictures without Studio: `npm install`, then `node shot.mjs out Shop,Index`. `STYLE=night-harbor` in front picks another preset.
