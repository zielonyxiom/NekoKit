# 21 · Deep game dev: the craft under the rules

Start values, not laws. Put them into Config, play, change one at a time, write down what felt right.

## 1. Controls that forgive
Players call this "smooth". They never see it.

| Trick | What it does | Start value |
|---|---|---|
| Coyote time | you can still jump shortly after leaving an edge | 0.08 to 0.12 s |
| Input buffer | a press slightly too early still counts | 0.1 to 0.15 s |
| Generous hit area | the hit box of your attack is bigger than the picture | +15 to 30% |
| Fair hurt area | your own hurt box is a little smaller | -10% |
| Magnet pickup | loot flies to you when near | 6 to 10 studs |
| Cancel window | the end of a swing can be left early | last 30% |
| Sticky selection | the target stays selected when you look slightly away | 0.15 s, 5 degrees |

From press to first visible reaction: under 0.1 s, on the client, at once.

## 2. Motion math worth knowing
**Spring**, for cameras, held tools, UI, anything that follows and overshoots:
```luau
--!strict
-- damping 1 = no overshoot, 0.5 = lively. frequency = speed in swings per second. Same result at 30 and 144 fps for normal steps.
local function spring(pos: number, vel: number, goal: number, damping: number, frequency: number, dt: number): (number, number)
	local w = frequency * 2 * math.pi
	local x = pos - goal
	if damping >= 1 then
		local e = math.exp(-w * dt)
		local c = vel + w * x
		return goal + (x + c * dt) * e, (vel - c * w * dt) * e
	end
	local d = w * math.sqrt(1 - damping * damping)
	local e, s, c = math.exp(-damping * w * dt), math.sin(d * dt), math.cos(d * dt)
	local b = (vel + damping * w * x) / d
	local newX = e * (x * c + b * s)
	return goal + newX, -damping * w * newX + e * d * (b * c - x * s)
end
```
**Smooth follow that doesn't depend on frame rate**: `value += (goal - value) * (1 - math.exp(-speed * dt))`. Not `value:Lerp(goal, 0.1)` per frame,
that is twice as fast at 120 fps.
**Jump from design numbers**: height `h`, time to the top `t`: gravity `2h / t²`, start speed `2h / t`. Decide how high and how long, then calculate.
**Stop short on hit**: 0.03 s light, 0.06 s heavy, 0.1 s final blow. Freeze the two that touch, never the whole server.

## 3. Numbers for progress
- Cost of level n: `base * growth^n`. Growth 1.07 to 1.15 for things you buy often, 1.5 to 3 for big steps.
- Income usually grows by adding, cost by multiplying. That is where the wall comes from. Place new tools right before the wall.
- Table to make: level, cost, income per minute, **minutes to the next**. Read the minutes column. Should look like 0.5, 1, 1.5, 2, 3, 5, with a relief after each hard step.
- Chance `p` per try: after `n` tries a share of `(1 - p)^n` still has nothing. At 1% and 100 tries that is 37% of your players. Add a safety net ("pity").
- Damage to kill = health / damage, in **hits**. Design in hits (weak 2, normal 4, big 12), not in raw numbers.
- Balance by the fastest honest way to play: look for the one best thing everybody will do, then make a second one as good.

## 4. Difficulty and tension
- Change one thing per step: more, faster, new behavior, or new place. Not all.
- Teach a new danger in four steps: safe place, small test, combined with something known, surprise twist.
- Tension as a curve: write 0 to 10 for each minute. Two peaks next to each other flatten both. After a 9 comes a 2.
- Losing should show how close it was ("84%") and start again quickly.

## 5. Enemy brains
1. **States** (idle, notice, chase, attack, search, return) are enough for most enemies. Draw them first.
2. **Scores** for choices: each option gets a number from distance, health, time since last use. Take the best, with a little randomness. Good for bosses and helpers.
3. **Director**: one server script knows how stressed the group is (hits taken, time since the last fight) and decides when to send something. Better than fixed timers in co-op and horror.
4. **Attack tickets**: only 2 of 8 may attack at the same time, the others circle. Feels clever, is fair.
5. Senses: a view cone with a ray for sight, noise with a radius, memory of the last seen place for 5 to 10 s.
6. Update far enemies 2 times per second, near ones every frame on the client, between server steps.

## 6. Levels
- Metrics first: jump length, jump height, run speed, camera distance. Write them on the wall of the test map. Build gaps in jump lengths, not by eye.
- Every room answers: where am I, where to, what is in the way, what do I get?
- Light, lines and movement pull the eye. One lamp by the door beats an arrow.
- Show the goal early, let the path bend away from it.
- Shortcuts that open from the far side make a place feel like home.
- Repeat a landmark from different sides, so players build a map in their head.

## 7. Making content by rule
- Fixed seed, so a map can be made again and a bug found again.
- Noise for land: large hills (long waves) plus small ones at half the height. `math.noise` is built in and returns 0 at whole numbers, so scale the input.
- Scatter with minimum distance (Poisson disk), not pure random: random makes clumps.
- Rooms and paths: place rooms, connect them as a tree, add two or three extra connections for loops, then check that all can be reached.
- Always a rule that checks the result, and a fallback map if it fails.
- Hand-made pieces, combined by rule, look better than pure noise.

## 8. Game code patterns that pay off
| Pattern | Use when |
|---|---|
| State machine | something "is" in exactly one mode: round, enemy, door, menu |
| Data table instead of classes | 50 items or enemies that differ in numbers |
| Signals | one thing happens, many react. Not for asking questions |
| Command list | replay, undo, input buffer |
| Object pool | bullets, chips, sounds created more than about 20 times per second |
| Grid of cells | "who is near me" for hundreds of things |
| Fixed step | rules and physics of your own that must not depend on frame rate |
| Entity component system | thousands of things with mixed abilities. Not before |

Too early is as bad as too late: use the pattern when the second or third case arrives.

## 9. Network feel
- Client predicts its own actions, server confirms or corrects softly.
- Other players are shown a little in the past (about 0.1 s) and smoothed.
- Fast hits: the server checks where the target was at the time of the shot, within a limit (about 0.2 to 0.3 s).
- Send changes, not states. Events about looks may get lost (`UnreliableRemoteEvent`), results may not.
- Test with delay: Studio's network settings can add incoming latency. 150 ms is normal for many players.

## 10. Current Roblox features: look them up, don't remember them
Agents often know the engine from years ago. Before you write input, character, sound or UI code, check the docs for:
Input Action System · Character Controller Library · new Audio objects (AudioPlayer, AudioEmitter, wires) · Server Authority · StyleSheets · UIFlexItem · UIShadow · EditableMesh and EditableImage ·
Parallel Luau · MemoryStore · ConfigService · TextChatService · streaming modes · `BindReceiptHandler`.
Some may be new, in beta, or not allowed in published games: check the status before you rely on one, and keep the working old way in an existing game.

Where: https://create.roblox.com/docs and the `creator-docs` clone, the `roblox-dev-skill` companion, and Studio's own skills: ask the Studio MCP for `list_skills` or
`list_roblox_skills`, then load the fitting `rbx-...` guide (profiling, unit tests, analytics, device simulation).

## 11. Study plan
| Want to get better at | Open |
|---|---|
| Design, economy, feel | `game-design-studio` companion, then play one great game per week and write its teardown |
| Current Roblox API | `roblox-dev-skill`, `creator-docs` |
| Code structure | `game-programming-patterns`, then read NevermoreEngine for how a big Roblox code base is cut into modules |
| Rotation, cameras, vehicles | `EgoMoose-Articles` |
| Whole small games | `Open-Source-Roblox-Games`: open a place in Studio, let your AI explain it, rebuild **one** idea yourself |
| Low-poly proportions | KayKit packs (CC0): measure them, then make your own |
| Worlds by rule | `FastNoiseLite`, `WaveFunctionCollapse` |
| Motion | `spr` with a live slider in `Iris` |

Way to learn from a repo with your AI:
> Read `RobloxTools/repos/<name>`. Explain the one idea that would help our game most, in ten lines. Then write our own small version for our structure, with a test. Note the license.

Never paste a whole repo into the game.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
