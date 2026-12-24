# 00 · Fit this kit to the game (read first)

This kit comes from several real projects: a car crash game, a tree clicker, and a co-op survival game. They needed
different answers. Copying our answers into another game is a mistake. Copy the **questions**.

## Three layers

1. **Laws** hold in every game. They are in `01-RULES.md` and marked LAW. Breaking one breaks the game or the trust of its players.
2. **Dials** depend on the game. Set each one on purpose, write it into `docs/DESIGN.md`, then keep it.
3. **Examples** show how one game did it. They are marked *Example*. Never copy their names, theme, colors, numbers or look.

Order of authority: the owner's words > this game's `docs/` > `AGENTS.md` > this playbook > a reference game > your habits.

## Set the dials (10 minutes, once per game)

Ask the owner only what you can't find out. Fill in the rest yourself, mark it "assumed", and move on.

| Dial | Choices | What it changes |
|---|---|---|
| Player's verb | build, collect, fight, escape, drive, dress up, trade, solve | first 20 seconds, controls, where polish goes first |
| Session shape | endless loop, rounds, runs of 20 to 60 min, story, hangout | saving, pacing, lobby or no lobby |
| Players together | solo, side by side, co-op, versus | scaling, revive, anti-cheat depth, server size |
| Camera | first person, third person, top down, fixed, vehicle | model detail, UI space, motion comfort |
| Tempo | calm, steady, frantic | tutorial speed, music, event spacing |
| Mood | cozy, funny, epic, scary, competitive | light, sound, words, content rating |
| Look | 14 looks in `25-STYLES.md`, a mix, or your own | whole model pipeline (`06-MODELING.md`), light, UI, sound |
| Outlines | none, on pictures only, on everything | UI and icon style |
| World size | one room, hub + zones, open map, generated | streaming, travel time, loading |
| Main device | phone, PC, console | UI scale, part budget, control scheme |
| Source of truth for code | Rojo files or Studio scripts, never both | how every edit is made |
| Money | none, cosmetics, convenience, power | shop, fairness rules |

## Same rule, different game

| Topic | Clicker / simulator | Round based | Co-op survival | Obby | Tycoon | Fighting / shooter | Horror | Roleplay / hangout | Racing |
|---|---|---|---|---|---|---|---|---|---|
| First fun | first click pays within 5 s | in a round within 30 s, never wait in an empty lobby | first tool used within 30 s | first jump at once | first machine earns within 20 s | first hit within 30 s | first odd thing within 60 s | first outfit, house or job within 30 s | driving within 15 s |
| Tutorial | one arrow | play a round with hints | step by step, slow, can be skipped | the level teaches | arrow to the next button | training dummy, 3 moves | teach in a safe place | signs and one friendly NPC | ghost line on the road |
| Pace | fast rewards, long goals | short tension, short break | calm, build-up, danger, rest | flow, quick retry | steady growth | fast, readable | slow, long quiet stretches | player sets it | fast, instant restart |
| HUD | currency + next goal | timer + role | health + goal | stage + timer | money + income | health, ammo, score | almost nothing | menu button | speed, place, lap |
| Death | none | spectate or next round | revive, risk of loss | back to checkpoint in under 1 s | none | respawn in 3 to 5 s | means something | none | reset to track |
| Camera shake | small, on big rewards | on impacts | never while aiming | never | rarely | light, can be switched off | rare | never | speed effect only |
| Server owns | currency, multipliers | round state, votes | health, items, world state | stage number, times | income, owned buttons | hits, damage | monster, objectives | items, trades | lap times, checkpoints |
| Biggest cheat | faked clicks, faked currency | leaving, teleporting | item duplication | teleport to the end | faked income | aim and speed cheats | seeing through walls | trade scams, duplication | teleporting between checkpoints |
| Comes back for | next unlock, collection | friends, rank | next night, base, class | next stage | next floor, rebirth | rank, skins | next chapter | friends, house | best time, cars |

Deeper recipes with numbers and twists: `26-GENRE-RECIPES.md`.

Two genres mixed? Take the column of the main verb and borrow single cells from the other. Not in the table? Write your
own column into `docs/DESIGN.md` before you build.

## Test: does the advice fit?

Before you apply anything from this playbook, ask:
1. Which problem did it solve? Does this game have that problem?
2. Would the owner recognize their own game after it?
3. What does it cost on a phone?

If the answer to 1 is no, leave it out and write one line in `docs/DECISIONS.md`.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
