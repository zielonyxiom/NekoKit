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

## [Pixel Keep](pixel-keep/README.md)
[![Pixel Keep](pixel-keep/preview/cover.webp)](pixel-keep/README.md)

Chunky pixel art with golden frames, and a team that fights behind the HUD.
- **For:** pixel art games, hero collecting, idle battlers, dungeons, anything retro
- **Screens:** battle HUD with a fight that runs by itself, secret boss offer, heroes with team, search and filters, hero page, bag, pets and eggs with open chances, guild with a sign you paint, settings, battle stats, player list
- **[See every screen](pixel-keep/README.md#the-screens)**, or take it: `gamekit gui pixel-keep ../MyGame`

## [Tip Off](tip-off/README.md)
[![Tip Off](tip-off/preview/cover.webp)](tip-off/README.md)

Dark metal with cut corners, big narrow letters and rays. A whole sports game, from the loading screen to the vote for the next match.
- **For:** basketball and other sports, 5v5 matches, anime games with styles and auras to spin
- **Screens:** loading, title, lobby, place on the court, match HUD with shot meter and aura, result with a vote, styles and auras with open chances, shop with preview, locker with emote wheel, player stats, codes
- **[See every screen](tip-off/README.md#the-screens)**, or take it: `gamekit gui tip-off ../MyGame`

## [Neon Arena](neon-arena/README.md)
[![Neon Arena](neon-arena/preview/cover.webp)](neon-arena/README.md)

Black frames with lines of light and an aura of fire. One GUI for every ball game: choose the sport, and moves, ball and words follow.
- **For:** volleyball, soccer, basketball, tennis, football, baseball and other ball games with an anime feeling
- **Screens:** lobby with tasks, play with six sports, match HUD, best player, abilities and styles with open chances, inventory, shop, career with ranks and your card, clans, settings
- **[See every screen](neon-arena/README.md#the-screens)**, or take it: `gamekit gui neon-arena ../MyGame`

## How to use one
**Into Studio:** drag the `.rbxmx` of the preset into ReplicatedStorage and press Play. One folder, nothing else to place.
**Into a game folder:** `gamekit gui` shows the list, `gamekit gui jelly-pop ../MyGame` copies code and pictures.
Both need the pictures uploaded once, the page of the preset says how. Tip: right click the folder in Studio and choose Save to Roblox, then it waits in the Toolbox for your next game.

A new preset is a folder here with `preset.json`, `README.md`, `src/`, `images/`, `preview/` and the packed `.rbxmx`. In `preview/` goes one picture of each screen, from Studio or from `play.mjs`, and a `cover.webp` for this page, only of our own screens. The command finds it by itself.

How to rebuild a style from screenshots, and the rules behind it: [guide 39](../docs/playbook/39-GUI-STYLES.md).
`preview/` draws the Luau screens as pictures without Studio: `npm install`, then `node shot.mjs out Shop,Index`. `STYLE=night-harbor` in front picks another preset.

`node play.mjs out "wait 2; click Hud/Menu/HEROES; wait 1; shot heroes; monkey 300"` plays a whole preset without Studio: it runs every module, tween and clock, clicks like a player, takes pictures and names the line of every error. `monkey 300` clicks 300 buttons by itself. `WORLD=Street.png` in front puts a picture of `images/` behind the HUD. It checks names of classes and properties against the list Roblox publishes. Sounds, touch and the 3D world still need Studio.
