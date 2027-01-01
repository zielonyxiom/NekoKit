# 48 · Template: brainrot collecting game

Funny creatures, a pen full of them, money every second, one more zone. This is the whole recipe from one finished game of this kind: its light, colors, screens, money and every mistake we made.
Copy the files: `templates/brainrot/` in the NekoKit repository (light, colors, numbers, price list, plan, mistakes). Numbers here are starting points, marked *taste* where somebody else may like it differently. What we can't promise: how many players stay. Measure that in your own game.

## 1. The loop
**One verb** (shoot, throw, hook, lasso) → it is yours, with a small film → put it in the pen → money every second → train one stat → the next zone opens.

| Part | Rule |
|---|---|
| Verb | fun after ten seconds, with the worst tool, without any reward |
| Creature | readable as a black shape, one joke each. Your own ones: known meme characters belong to somebody |
| Rarity | five steps plus a giant that everybody sees. About 1 in 400 |
| Second roll | color and size multiply the value, so a common one can be the best catch of the day |
| Pen | limited places. A full pen makes the choice: keep or sell |
| Stat | trained on a spot you can find from far away. It opens zones |
| Zone | its own ground, water color, creatures, sound. Pays about six times the one before |
| **Twist** | one thing no other game of this kind has. Decide it **before** you build. We added ours on the last day, that was late |

Twists that fit: several in a row with one shot, a creature that must be lured, two players for one giant, weather that changes what you can catch.

## 2. The order of work
| Step | Done when |
|---|---|
| 1. One page | `PLAN.md` is filled in: verb, twist, look, money, what is **not** in it |
| 2. Money on paper | `gamekit economy economy.json` shows no wall and always something to buy |
| 3. Look | one corner with light, grass, rock, water, one creature, one button. Beside the reference, measured |
| 4. First ten minutes | verb, catch, pen, train, sell, buy, second zone. Played on a phone |
| 5. Test with people | three strangers play without help. Write down where they stop |
| 6. More of it | zones, creatures, tools, index, bosses, weather |
| 7. Shop | after the loop is fun. Small offers at the moment of need |
| 8. Freeze | one day before publishing: only faults, no new wishes |

We did the look three times, the money two times and the twist last. Steps 1 to 3 cost a few hours and save days.

## 3. Light
Light first, textures second. Nobody can judge a color in the wrong light. Everything below is in `src/Sky.luau`.

| Setting | Day |
|---|---|
| LightingStyle | Soft, PrioritizeLightingQuality on (by hand in Studio) |
| Ambient, OutdoorAmbient | 232, 232, 236. So bright that no side turns black |
| Brightness | 1.35 |
| ClockTime, GeographicLatitude | 10.4, -18 |
| EnvironmentDiffuseScale, EnvironmentSpecularScale | 0, 0 |
| ShadowSoftness | 0.12 |
| ExposureCompensation | 0 |
| Bloom | Threshold 1.6, Intensity 0.15, Size 22 |
| SunRays | Intensity 0.02, Spread 0.6 |
| ColorCorrection | Tint 1, 0.988, 0.961. Contrast and Saturation 0: the textures bring the color |
| Clouds | Cover 0.56, Density 0.75, color 255, 250, 246 |

| Look | Ambient | Brightness | Tint on top | Bloom |
|---|---|---|---|---|
| Golden hour | 255, 214, 158 | 1.6 | 70, 40, 0 | 0.3 |
| Night | 92, 104, 148 | 0.55 | 30, 60, 120 | 0.45 |
| Blood moon | 150, 78, 92 | 0.6 | 120, 20, 24 | 0.5 |
| Blizzard | 206, 220, 240 | 0.95 | 0, 6, 16 | 0.2 |
| Storm | 140, 150, 186 | 0.7 | 0, 8, 24 | 0.3 |
| Tornado | 196, 204, 176 | 0.95 | 24, 20, 0 | 0.2 |

- Night is blue and readable. Creatures must be as easy to see as by day.
- Keep the clock in the morning and change the light. Late hours paint sky pictures dark. The moon is painted into one side of the night sky.
- A new sky hangs while it is darkest. Remember what is **shown**, not what was asked for, or a fast second change keeps the old sky.
- The far zones fade into haze in the color of the sky. Flat pictures far away fade too: put them before the haze.

## 4. Colors
All of them as hex in `src/Theme.luau`.

| Thing | Color | Why |
|---|---|---|
| Grass | `63E901`, patches `59DF00` to `6DF203` | bright and a bit yellow. Blue green looks cheap |
| Cliff, dirt | `967B4E` | light brown, never grey mud |
| Rock | `87A7AF` | a little blue, sets off the grass |
| Wood | `C79723` light, `674D0A` dark | two tones are enough |
| Water | `1FB9EC`, shore `D6F8FF` | a clear band and white foam along the edge |
| Zones | green, blue, turquoise, purple, ice, sand, pink, swamp, lava, deep blue, night | neighbours differ in hue |

**Match a reference with numbers:** take the average color of grass, cliff, rock, wood, water and shade from both pictures, same angle. Change the light until the shade fits, then the textures. By eye we missed it three times.

**Calm world** *(taste)*
- What looks sloppy is mostly **too much in one place**. Few things, well made, with open grass between them. Decoration goes onto the hills around.
- All pens in one wide row, stalls far apart, walls out of your own rocks.
- Three to five creatures swim in a zone at once. More looks like soup.
- Nothing floats. Trees have branches and leaf cards, sky shines through them.
- Creatures and tools get a thin black outline, the world doesn't.

## 5. Screens
Ready style: **Jelly Pop** (`gamekit gui jelly-pop`, guide 39). Loud, round, black lines, one bright head per window.

| Thing | Rule |
|---|---|
| Open window | HUD gone, world blurred and darker, nothing else on top |
| Head | same color as the HUD button that opened it, icon at the left |
| Cards | at most four in a row, picture big, one price |
| Buy button | big. Green `B4F523` when you can pay, red `EE2323` when not |
| Chosen thing | thin white outline. Not bigger, not green |
| HUD buttons | solid colors, two columns, all the same size and line |
| Icons | few shapes, black outline, soft short shadow. Look at them at 40 px |
| Text on the world | white, black line about 5% of the letter height, small soft shadow on the letters |
| Notices | one at a time, soft dark strip as wide as the text, gone after 3 s |
| Reward | one title, one picture, one number. Background in the color of the rarity. Picture at least as large as shown |
| Offers | one on a phone, two on PC, no box behind them |
| Names | the display name, never the username |
| Every button | hover 1.05, press 0.92, sound |

**Rarity colors** (edge of the tile): common `C6DAFF` `93A7D0`, uncommon `4FDF36` `A8FF2C`, rare `00E8FF` `1E8FFF`, epic `F51FFF` `8E1FFF`, legendary `FFDF23` `FF9F00`, giant `FF8A4C` `FF1F5A`, mythic `FF0000` `5C0C10`, secret: seven colors. Never blue for the best thing, it reads as common.

**Phone.** The whole HUD about 12% smaller. The first 208 x 58 points at the top left belong to Roblox. Money on the right side on phones, bottom left on PC. Thumbs cover both lower corners. Test at 667 x 375 and 844 x 390, and measure signs in the **world** against the HUD too.

**Aiming.** One thin white cross, one ring, one name at the target. More than four things in the glass is too many.

## 6. The first minutes
1. Spawn in front of the own pen, in the middle of the map. A gift right away.
2. One red arrow with a black shell in front of the player, one line of text above it, at most five words.
3. Catch → put in the pen → train → sell → buy. Nothing else. Other players, offers and events wait.
4. The first creatures are sure hits. No bomb, no empty shot.
5. After the last step the tutorial never comes back, and nothing of it stays.
6. A wall for progress says why: "Range 75" in red, with the icon. Else it looks like a bug.
7. "Like the game" comes after 15 minutes, after something good.

## 7. Money
Run `gamekit economy` with `economy.json`, then change it. Your simulation needs three people: casual, active, paying.
- **Everything that gives money** is in it: gifts, weather, boosts, bosses, offline, training while away. We forgot the weather, and for 65% of the time there was nothing left to buy. Afterwards 4%.
- Watch two numbers: minutes per zone (they grow evenly) and the share of time with nothing to buy (under 10%).
- Boosts multiply each other. Calculate the worst case: 2x pass, 2x boost, friends, event.
- Tools open in order and by zone, not only by price. Else one lucky catch buys all of them.
- A rarity that comes later goes to the end of the list and gets its own `Rank`. Saves store the place in the list, so renumbering turns old creatures into other ones.
- Standing still pays little: about a fifth for training without moving the aim, a tenth for offline, with an end.
- Check every paid thing against the **end** of the game. A fixed reward is worthless after zone 8.
- Write for each event: how many minutes of playing is it worth? A walk beside a king once paid like 20 minutes.

## 8. Selling
Guide 14 first. What fits this genre:
- A ladder from 5 to 25 Robux **at the moment of need**: the pen is full, the tool is 10% too expensive, a rare one got away.
- Passes that save time: double money, double stat, bigger pen, faster reload. An "everything" pass that is honestly cheaper.
- Show the real thing in the offer, never a shock timer. Random things for Robux and trading paid things: ask `PolicyService`.
- Losing something bought with Robux by reset, theft or a bomb must be impossible.

## 9. What keeps it alive
| Part | Ready in the kit |
|---|---|
| Rarity, color, size, pity | `Loot` |
| Money while away, daily, playtime | `Offline`, `Daily`, `Playtime` |
| Tools, pen levels (each level **looks** different) | `Upgrades` |
| Codes, boosts, boards | `Codes`, `Boosts`, `Board` |
| Golden hour, blizzard, blood moon | `Events`, `src/Sky.luau` |
| Gift rain, meteors | `Falling` |
| Reward moments, one after the other | `Moments` |
| A goal for the whole server | `Together` |
| Several shows, one value | `Wishes` |

- **Boss:** a weak spot that moves, something it throws, angry in the second half. Else people stand and hold the button.
- **Bomb creature:** about 1 in 25, easy to recognize, takes the ones around it along. Never in the tutorial, never touches paid things.
- **Live show by the owner:** build-up, one thing everybody **does**, a surprise, a reward. A show you only look at is cut. More: guide 47.

## 10. What worked well
- Three short test rounds with real people on one day. They found what weeks of looking didn't.
- Pictures with one marked spot instead of long texts.
- Measuring: colors, overlaps, minutes per zone, shadow triangles.
- One rule in one function (what is a great catch?), used by arrow, shop and server.
- A backup before each big change, with a check that compares every script.
- A mistake sheet that is read **before** the next model or screen.
- Testers loved: bonus for a hit on the head, the opening film, jokes in the creatures, the short flight to a new zone.

## 11. Our most expensive mistakes
The whole list, by topic: `templates/brainrot/MISTAKES.md`.

| What happened | Rule |
|---|---|
| The map was gone after one text edit and an undo | copy first, print how much a cut removes, never repair with Studio's undo |
| "Move it" became "redrawn and bigger" | change only what was asked, compare before and after |
| Shown before it was tried in the running game | play it, on a phone, then show it |
| "Always works" after a few good starts | say "worked 6 times" |
| The guide arrow was built five times | picture of the wanted arrow first, judged from the player's camera |
| Explosion out of balls and round clouds | fire is drawn: points, black line, flat tones, a series of pictures |
| One aura looked great, a full pen was a wall of fire | judge effects in the fullest scene |
| A cosmetic was refused twice and made a third time | ask, or take it out |
| Money balanced after people had played | simulate before the first price |
| Signs vanished after a reset | signs from code: `ResetOnSpawn = false` |
| Others saw a player run in place | hold a player by speed 0. `Anchored` from a client is never sent |

## 12. Before you publish
- [ ] A new player reaches the second zone without help, on a phone
- [ ] Two players: shots, catches, pens, one leaves in the middle
- [ ] Die in every mode: aiming, film, training, open window
- [ ] Every event starts and ends twice, and two at once
- [ ] Full pen, full bag, longest name, biggest number
- [ ] Each paid thing bought once in the published game
- [ ] Nothing in Output, `gamekit check` is clean, a backup lies outside of Studio
- [ ] The update text says what is new in three lines

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
