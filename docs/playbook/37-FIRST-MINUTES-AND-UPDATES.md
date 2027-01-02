# 37 · The first ten minutes, live numbers, updates

A game is not finished at release. Most new players leave in the first minutes, and each of them leaves at a **place** you can find and fix.
This page is what we learned from a real launch and its first updates.

## 1. Count the steps before release
Write 8 to 12 steps down, from joining to the first big goal. Each step is something the player **did**, not something you showed.
```
1 joined   2 screen is free   3 moved   4 pressed start   5 first use of the main verb   6 first reward
7 first purchase   8 second goal done   9 first round finished   10 started a second round
```
- `AnalyticsService:Onboarding(player, step, name)` in the starter game sends them to Roblox's own dashboard. Count each step once per player, first visit only.
- Changing a step's meaning later? Give it a new number or start a new funnel. We renamed steps and old players sat in the chart under old names, so it showed more than 100%.
- For everybody who leaves, write down: last step, after how many seconds, device, alone or with friends, version of the game.
- Your own team doesn't count: owner accounts and testers out of every number and every leaderboard.
- Count on **leaving**, in every place, not only when somebody comes back to the lobby.
- Also count: seconds until the screen was free, per device. And who left **while** it was loading.

## 2. Read them once a day
| The biggest loss is | Usual cause | First thing to try |
|---|---|---|
| while loading | too much is fetched before the screen lets go | `09-WORLD-AND-LOADING.md` |
| in the lobby | several things to look at, waiting for others | first visit: the start button leads straight into the game |
| before the main verb | too much talk, unclear target | one arrow, one sentence, the target in sight |
| on a long way | carrying, driving or walking without a danger, a sight or a reward | shorten it, help with the steering, put something on the way |
| on the first day, before any danger | not too hard, but too many errands before something exciting | part 3: a short first day |
| after the first reward | no reason for the next step | show what the reward buys, right there |
| after the round | "and now?" | a big PLAY AGAIN, and what is new next time: rank, item, harder round |

Rules:
- **Fix the one biggest loss first.** Then wait for new players, then look again.
- **20 new players are the least** for a first impression, 100 for a decision. With 3 you know nothing. Say so instead of celebrating.
- Compare only players from before and after the update, same day of the week if you can.
- Nobody buys and nobody spends the free currency? First ask whether they stay long enough to see the shop. Don't lower prices for players who are gone after four minutes.
- Numbers show **where**, not **why**. For the why: watch one real person, or watch a run yourself without a body, so you don't disturb it.

## 3. The first visit is its own path
Later players know the lobby and like it. New ones don't. So give the first visit its own way (we built this after our launch, its effect is **not measured yet**):
1. Start button is the only big thing. It leads straight into the game, or to a friend who is playing.
2. The first goal is in sight when the screen opens.
3. Skip shops, updates and daily gifts until the first round is over. Asking for a like too: once, late, after a good moment.
4. Hard parts help secretly: the vehicle steers toward the goal while the player holds forward, and lets go as soon as they steer themselves. Help that moves something runs until the thing **stands still**, not until the text changes. Ours let go a little early and the car drove into a tree.
5. Save "has played" the moment the round starts, so nobody is sent twice.
6. Playing alone works. Waiting for a second player is a choice, never a wall.

**A short first day.** In our game most players who left did so before any danger, and very few during the first night. It was not too hard, it was too slow. So:
- Teach only the loop: do it, sell it, buy the first better tool, get ready. What is only useful later comes on day two.
- The first sale always pays enough for the first purchase. Nobody repeats a chore to learn what a shop is.
- One present at the start may be strong. If it is for one run only, the screen says so.
- The last screen has PLAY AGAIN. Without it none of our finished runs was followed by a second one.

(Why they left was seen live. This cure is tested in Studio, its effect is not measured yet.)

## 4. Things for two
Friends keep friends playing. Cheap to build: a thing that goes faster with two, two buttons far apart, one carries while one protects. **Alone it must still work**, slower or later.
Joining a group that already plays beats waiting for a new one: show groups with a free seat.

## 5. Updates
- Small and often, one topic each, and one sentence that says it.
- Write a short note in the game: what is new, newest on top.
- Every place of the game gets the same build. Check both version numbers afterwards.
- **Don't restart servers while people play.** We threw out our two best new players that way. Look at the live count first. Publishing alone throws nobody out. Long rounds can go on after a restart: `38-CONTINUE-A-RUN.md`.
- Data from the old version must load in the new one. Test with a copy of an old save.
- Unfinished parts of the next update stay switched off or outside the place.
- After it is live: error report after an hour, the numbers from part 2 after a day.

**A new area in a game that is live:**
1. Search for every list with one entry per area: pictures, music, weather, drops, camera views, tips. One forgotten entry stopped our opening film with an error. Let a test count them, and run the opening itself once:
```luau
for name, list in { Pictures = Pictures, Music = Music, Views = Views } do
	for area = 1, #Areas do
		assert(list[area] ~= nil, `{name} has nothing for area {area}`)
	end
end
```
2. Compare every upper limit with the new top numbers: gifts from admins, codes, trades, the longest price on a button. Ours capped gifts below what the new area costs.
3. New kinds, tiers and sizes go to the end of their lists and get their own rank (guide 11), so old saves stay right.

## 6. Lessons go back to the kit
The next game should start where this one ended.
1. Something went wrong or got clearly better? Row in `docs/MISTAKES.md` the same day.
2. Would another game with another genre need it too? Put **KIT** in front of the rule.
3. After each update, take the **KIT** rows over into your copy of NekoKit: the mistake into page 12, the method into the page it belongs to, a script into `tools/`. In general words: no names, ids or numbers of the game.
4. Take **proven** things only, and say how: seen live, or tested in Studio. Write next to it when it is a guess.

Prompt:
> Go through docs/MISTAKES.md and the last update. Which lessons help every game? Bring them into the NekoKit folder <path>, following its AGENTS.md. No names, ids or private numbers.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
