# 02 · Anti-rules: never do this

Short list to check yourself against. Left: the habit. Right: what to do.

## Agent habits
| Never | Instead |
|---|---|
| Start building big systems from one sentence | One page of concept, one test scene, then build |
| Say "done" because the code was written | Run it, look at it, then say done |
| Say "I can't see the game" | Capture the screen, read the tree, read the console, or ask for a screenshot |
| Fix a symptom three times | Stop, find the cause, write it down |
| Rewrite a working system to make it nicer | Change the smallest thing that solves the problem |
| Add five ideas the owner didn't ask for | Build the ask, mention one idea |
| Answer feedback point by point with excuses | Fix it, show it |
| Guess an API name | Look it up in the Roblox docs or the types |
| Trust your memory of a file from an hour ago | Read it again right before the edit |
| Let two agents write the same file | One writer per file, claimed on `docs/BOARD.md` |
| Run several heavy Studio jobs at once | One at a time, save in between |
| Report every tiny step | Report results, blockers, questions |

## "AI slop": how players spot a careless game
| Tell | Instead |
|---|---|
| Free models from ten styles | One style, own models, or free assets that were restyled |
| Grey baseplate with floating props | Ground with height, edges, paths and one focal point per area |
| Every surface shiny, neon or gradient | Flat color first, one accent, glow only on things that really glow |
| Rainbow of accent colors | Five colors for the game, one accent per screen |
| All shops are the same hut with another sign | Own silhouette, own color, own seller, own goods |
| Default font, tiny text, pure black boxes | One font family, size by device, soft shadow |
| Text like "Unleash your ultimate adventure!" | Say what it does: "Chop 5 trees" |
| Emoji as icons | Own drawn icon or a picture of the real model |
| Many small things packed together, all of them plain | Few pieces, each well made, open space between them |
| A window over a HUD that is still there | HUD hidden, game behind blurred and darker |
| UI that pops in without motion | Short open, close and press animation |
| Buttons that lead nowhere, "Coming soon" | Leave it out until it works |
| Ten currencies | One, maybe two |
| Characters without animation | Idle, walk, act, react, or don't show them |
| Copied hit game with a new name | Learn the loop, change the core, own art |

## Models
- Never mix detail levels: a smooth 20k triangle hero next to six-block props.
- Never place two faces on the same plane. They flicker.
- Never judge a model from one side or without the game's own light.
- Never "add detail" with thin strips and noise. Add shape.
- Never make 20 of something before the first one is approved.
- Never use a joined shape as a floor, door frame or cave without setting its collision.

## UI
- Never put a popup over a popup.
- Never place things by eye, by `TextBounds`, or for one screen size.
- Never let a prompt follow an animated body.
- Never cover the picture of the thing you are selling.
- Never show controller icons on a phone, or keyboard keys on a console.
- Never hide what a button costs.

## Code
- Never trust a number from the client.
- Never `while true do` without a wait, never `wait()`, `spawn()`, `delay()`.
- Never look for a world object once at start. It may not have arrived.
- Never start a Luau line with `(`.
- Never grant a purchase in a client script or from a prompt-finished event.
- Never test with the real save of a real player.
- Never leave test keys, debug remotes or "everyone is admin" in a published build.

## Selling and marketing
- Never fake urgency, fake prices, fake player counts, fake gameplay.
- Never sell a fix for a pain you added on purpose.
- Never interrupt play with a purchase window the player didn't ask for.
- Never buy ads for a game that doesn't keep the players it has.
- Never promise a feature on the page that is not in the build.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
