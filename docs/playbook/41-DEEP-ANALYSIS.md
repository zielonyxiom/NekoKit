# 41 · Deep analysis: think like people who can't repair it later

A space probe can't be repaired after the start. So the people who build one write down what must be true, calculate, look for every way it can fail, and test the way it will really be used.
A saved game, a shop and a live server are similar: when they break in front of players, it is late.
The method here is our short version for games. The ideas come from the [NASA Systems Engineering Handbook](https://www.nasa.gov/reference/systems-engineering-handbook/), which is free to read. NASA has nothing to do with this kit.

Use it for expensive questions only. A button color doesn't need it.

## 1. Requirement: a sentence that can be wrong
| Weak | Can be checked |
|---|---|
| The game runs well | 30 frames or more on the oldest phone we support, 20 players, wave 15 |
| Loading is fast | half of the players can move within 10 s, measured live, not in Studio |
| The boss is hard | 3 to 5 tries until the first win for a player at level 10 |
| Saving is safe | leave at any moment, lose at most 30 s, never lose something bought |

Two questions that are not the same: **Did we build it right?** (it does what the page says) and **did we build the right thing?** (players want it). A script answers the first. Only players answer the second.

## 2. Budgets with a reserve
Give every part a share before you build, and keep a quarter free. Things always grow.

| Budget | How to think |
|---|---|
| Time per frame | 60 frames = 16.7 ms for everything, 30 frames = 33 ms. The engine takes its part first. Measure how much is left for you |
| Network | players × messages per second × size. 40 players × 20 times × 60 bytes = 48 KB each second, **to each** of 40 players |
| Things on the screen | by kind: world, characters, effects, UI |
| Memory | by place. The weakest phone sets the limit |
| The player's attention | one new thing per minute. This budget is broken most often |
| Your own hours | tested, polished and explained, not only built |

Limits of Roblox (data stores, memory stores, messages, remotes) change: look them up on the day you need them, and write the date next to them.

## 3. Calculate first
Ten minutes with numbers save days.
- **Size check:** 500 trees × 40 parts = 20,000 parts. Now you know it before you build it.
- **Waiting:** drop chance `p`, tries per minute `r`. Half of the players have it after `0.69 / (p × r)` minutes, but one in twenty still waits after `3 / (p × r)`. Look at the unlucky one.
- **Growth:** `income` adds, `price` multiplies: there is always a wall. `gamekit economy` shows the minute.
- **Falling and jumping:** height `v² / 2g`, time in the air `2v / g`. Roblox's usual gravity is 196.2 studs/s².
- **Stopping:** distance `v² / 2a`. A car at 100 studs/s with 50 studs/s² needs 100 studs. Is your curve longer?
- **Turning:** pull to the side `v² / r`. Twice as fast needs a curve four times as wide.
- **Steps that must hold:** a spring calculated step by step gets wild when `step × √(stiffness / mass)` comes near 2. At 15 frames the step is four times bigger than at 60. That is why cars jump on slow phones.
- **Average hides pain:** look at the slowest 5%, not only at the middle.

Units on every number. An answer without a unit is a guess.

## 4. Build a small model of it
Before the real thing: 30 lines of plain Luau with the rule alone, no parts, no screen. Run it 10,000 times in a second.
- Test the ends: 0, 1, the most, too much, wrong order, twice.
- Let chance play: a random clicker, a greedy one, a cheater. What is the worst that happens?
- Compare one number with the real game. Doesn't fit? The model is wrong, repair it before you trust it.

The systems in `systems/` were made like this. Their test file shows how.

## 5. How can it fail?
One table, the worst on top. Chance and damage from 1 to 5.

| What fails | Chance | Damage | How do we notice | What prevents it |
|---|---|---|---|---|
| Player leaves between paying and saving | 4 | 5 | receipts without a gift | give, save, only then confirm |
| Two servers write one save | 3 | 5 | progress jumps back | session lock |
| Object is not there yet on a slow phone | 5 | 3 | red line on phones only | wait for it, react when it arrives |
| Price in the client | 3 | 5 | odd wealth | server's own table |

- **One hit must not kill everything.** What still works when this part is dead? A broken effect must never stop the shop.
- **Fail to the safe side.** Not sure whether the save loaded? Then don't write. Not sure whether they paid? Then ask again later, don't take money twice.
- **Before it goes live ask:** "It is next week and it went badly. What happened?" Write the first three answers down. They are usually right.

## 6. Test the way it will be used
| Comfortable test | Real use |
|---|---|
| Studio on a fast PC | live server, old phone, mobile network |
| you, who know the way | somebody who has never seen it |
| one player | a full server, one leaves, one joins in the middle |
| fresh save | a save from three versions ago |
| five minutes | two hours |

What you can't test like this, you write down as **not tested**, with the damage it could do. Then start small: a few players, one server, a way back.

**Go or no go.** Before a release each role says go, or no go with one reason. One real no stops it. Being tired of waiting is not a reason to go.

## 7. When something odd happens
An odd thing you can't explain is a gift: it shows a mistake before it becomes expensive.
1. Stop changing things. Write down what you saw, when, on what.
2. Three possible causes. For each: what would you see if it were true?
3. Look for that. Change **one** thing.
4. Found it? You can switch the fault on and off. If you can't, you haven't found it.
5. Where else does the same mistake live?

"It went away" is not a repair.

## 8. Reading numbers from players
- What was counted, since when, by which code? Check the counting first. It is wrong more often than you think.
- **Few players say little.** With 100 players and 30% staying, the true value lies between about 21% and 39%. With 1,000: 27% to 33%. The range is about `± 2 × √(p(1-p)/n)`.
- One change at a time, or you don't know which one worked. Weekends, holidays and ads change who comes.
- A number going up together with another is not the cause. Ask what else changed that day.
- Decide **before** you look, which number counts and what you do if it is bad.

## 9. The page
```text
Question:      ...            Decision:   ...   (sure: high, middle, low)
Must be true:  numbers
Known:         fact, source   Assumed:    ...   Unknown: ...
Calculated:    ...
Fails when:    top five with prevention
Options:       A, B, nothing. Strongest reason against A
Test first:    ...            Result:     ...
Would change my mind: ...
```
One page. If the decision is clear after half of it, stop.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
