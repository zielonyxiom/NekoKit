# Design of <Game>

Everything visible follows this page. Set the dials with `docs/playbook/00-ADAPT-TO-THIS-GAME.md`. Mark guesses with "assumed".

## Dials
| Dial | This game | Why |
|---|---|---|
| Player's verb | | |
| Session shape | | |
| Players together | | |
| Camera | | |
| Tempo | | |
| Mood | | |
| Look | | |
| Outlines | | |
| World size | | |
| Main device | | |
| Source of truth for code | | |
| Money | | |

## Look in one sentence

## Colors (5, with hex)
| Role | Hex | Where |
|---|---|---|

## Measures
Player 5.5 studs tall. Door: · Tree: · Table: · Tool in hand:

## Models
Bevel: · Smallest detail: · Materials: · Color steps per surface: · Max triangles for a tool / prop / building:

## Light
Time of day: · Main light: · Fog: · What must stay readable at the darkest moment:

## UI
Font: · Corners: · Stroke: · Button sizes: · Tokens live in: `src/client/UI/Theme.luau` or

## Sound
Mood: · Loudest thing: · What stays quiet:

## References
See `docs/references/`. What we take: · What we never take:

## Every screen, before "done"
- [ ] Smallest text at least 14 px on a phone in landscape, touch targets at least 44 px
- [ ] Nothing under Roblox's top bar, chat, jump button or thumbstick
- [ ] One main action, the loudest thing on the screen
- [ ] Hover, press and sound on every button. No dead buttons
- [ ] Real icons, centered by numbers. No emoji
- [ ] Odds as numbers where chance exists
- [ ] Looked at in 1920x1080, 1366x768 and 844x390
