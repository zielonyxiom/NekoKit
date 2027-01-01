# 04 · Game design

Recipes, numbers and twists for 15 genre groups, and moods: `26-GENRE-RECIPES.md`.

## The sentence test
A ten year old repeats the game to a friend in one sentence, and the friend asks a question. "You chop trees at day and
monsters hunt you at night." If the sentence needs "and then also", cut.

## Loop
verb → reward → upgrade → bigger verb. Write the length in seconds. Then add two slower loops around it:
- **Moment** (seconds): the verb. Must be fun with the rewards switched off.
- **Session** (10 to 30 minutes): a goal that finishes, for example a round, a night, a floor.
- **Weeks**: a collection, a rank, a home, a friend group.

**One simple loop first.** Extras (pets, eggs, second currency, events) show up one by one, each after the player has done the one before. All of them on the first screen feel like work.
An action that belongs to a place (training, crafting, fishing) works only while the player stands there. Leaving the place ends it, with a sign that it ended.

## First five minutes
| Time | Must happen |
|---|---|
| 0 to 5 s | Player sees something worth moving to. No wall of text |
| 5 to 20 s | First use of the main verb |
| 20 to 60 s | First reward, seen and heard |
| 1 to 3 min | First choice or upgrade that changes something you can see |
| 3 to 5 min | A goal they can't finish yet, but want to |

Tutorial rules: one step at a time. Say the action and the count ("Bring 3 logs 1/3"). Point at the place. Wait for the player,
never for a timer. Our first tutorial was "way too fast": the text was gone before it was read. A skip button, asked once.
Something points at the next place: a big 3D arrow in front of the player that turns toward the goal beats a text.
Count every step (`37-FIRST-MINUTES-AND-UPDATES.md`), or you never learn where they leave. A welcome gift is good when it is part of the path, not a window before it.
End it clearly. Test it with somebody who has never seen the game and don't help them.

## Goals and guidance
- One line, one verb, one number. The marker sits on the thing, with the distance.
- Every named person or place is introduced before it is used in a goal. "Go to Kate" means nothing if nobody met Kate.
- The goal list has at most three lines. Finished ones leave.
- If testers ask "what now?", the fix is in the world or the goal, not in more text.

## Pace and tension
- Alternate: work, tension, release. Quiet stretches make the loud ones loud.
- Give time to explore in calm phases. Too many events in a row feel like noise.
- Announce danger with sound and light first, then show it, then let it act.
- Escalate by new behavior, not only by bigger numbers.
- An ending is a scene: what happened, what you reached, what you get, what comes next.

## Things to do between the big moments
Side places with one clear idea each (a mine, a lake, a maze) beat a bigger empty map. Each place: its own silhouette from
afar, its own small game, its own reward, a sign that leads there. Hide two or three secrets. Players film secrets.

## Co-op and versus
- Everybody has something useful to do at every moment.
- Scale goals and enemies by players present, and handle leaving in the middle.
- Down is not out: friends can revive. Solo players need another way back.
- Vehicles, doors and shops work for the full crew at once.
- Rewards are per player, not first come first served, unless that is the game.

## Steps between zones
Don't choose round prices. Simulate the minutes a normal player needs per zone (`gamekit economy`) and let them grow evenly, for example 4, 6, 9, 13. One zone that takes three times as long as the one before feels like a wall.

## Economy on one page
![Timeline of a price list with five things: long red walls between them and grey time with nothing left to buy](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/economy.webp)
The same idea with more things and prices that fit together, [example-economy-better.json](https://github.com/zielonyxiom/NekoKit/blob/main/tools/gamekit/example-economy-better.json):
![The better price list: something new every few minutes for all three kinds of players](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/economy-better.webp)

Draw your own: `gamekit economy prices.json --picture prices.png`.

Make a table before writing Config: earnings per minute at minute 1, 10, 60 and day 3, price of each unlock, minutes to reach it.
- Early unlocks: 1 to 3 minutes. Later ones grow, but the next one is always visible.
- Name every source and every sink. More sinks than you think you need.
- **The simulation needs every source:** events, boosts, gifts, codes, time away. In `gamekit economy` they stand under `extra`. Leave them out and players are much faster than your table.
- **Comparing two versions needs enough simulated players.** With luck in the game, 16 players said "14% faster", 60 players said "the same". Run the old and the new version with the same large number, and raise it until a second run gives the same answer. Only then tell somebody a result.
- **Measure how much of the time there is nothing left to buy.** Minutes per zone can look fine while a normal player walks around with full pockets most of the time. The command shows that share. New things to buy help more than higher prices.
- Never cut earnings after launch to push sales. Players notice.

## Retention without tricks
| When | Honest reason to return |
|---|---|
| Tomorrow | an unfinished build, the next chapter, a daily gift that doesn't punish a missed day |
| Next week | an update, a collection, a friend group |
| Next month | status, seasons, a home worth showing |

Roblox's discovery looks at how many people click, stay past the first minute, come back over 28 days, and play with friends.
Improve the game for those reasons, not the numbers for themselves.

## Scoring an idea before building (1 to 5 each)
Hook in 5 seconds (20%) · reasons to return (20%) · trend timing (15%) · what only we can do (15%) · buildable in our time (15%) ·
fun with friends (10%) · fair way to earn (5%). Below 3.5: change the twist or drop it. Be honest, nobody sees the table.

## Kill or cut
- Loop not fun after a week of slice: change the twist, not the wallpaper.
- Late: cut content, never the main verb, never testing.
- "Million" and meme formats rise in 2 to 4 weeks and lose most of their players soon after. Ship fast or skip them.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
