# 38 · Let a run go on

For games with long rounds: survival, co-op story, dungeon, expedition, tycoon with a shared world. A server restart or one lost connection must not eat 40 minutes.
Rounds under about 10 minutes don't need this. A short round and a good PLAY AGAIN are cheaper.

**State of proof:** the method ran in tests outside the engine with made-up servers, and in Studio. In a live game it worked once, for one player (December 2026): they left in the middle of a run, came back half an hour later on another server, and the run went on from the saved day. **Not** seen live yet: two players of one crew continuing together, and a server restart while somebody plays. Build it with a switch in the config that turns everything off.

## 1. What is saved
| Record | Holds |
|---|---|
| `r<run>` | the world, the clock, everybody in it, which server has it open, when it wrote last, over or not |
| `p<userId>` | only the id of the run |

One record per crew, not one per player. Whoever leaves last closes it.
Every system writes its own piece: `Runs.part("vehicles", save, load)`. Clock, loose items, buildings, vehicles, rescued people. The run module knows nothing about them, so a new system can't be forgotten in a long save function.
Save numbers and names, never Instances. Loading a piece that is missing or old must give a sensible start.

## 2. Two servers, one record
```luau
-- FRESH: a little longer than your save interval, in seconds.
-- Collect the data BEFORE: the function inside may not wait and can run several times
local world, people = saveParts(), listPeople()
local mine = false
local ok = pcall(function()
	store:UpdateAsync("r" .. runId, function(old)
		mine = not (old and old.open and old.open ~= game.JobId and os.time() - old.t < FRESH)
		if not mine then
			return nil -- another server writes this one
		end
		return { open = game.JobId, t = os.time(), world = world, people = people }
	end)
end)
```
- `ok` is false: the store is down. Try again later, never treat it as "no run saved".
- `mine` is false: somebody else has it. Wait until it is closed or silent for longer than `FRESH`. A server that already plays gives **its own** run a new id. It never overwrites.
- Take the lock first, load second. Never the other way round.
- The last one out writes `open = nil`, so the next server doesn't have to wait.

## 3. CONTINUE brings friends together
1. The first one to press writes a new server id into the record with `UpdateAsync`: `HttpService:GenerateGUID(false)`.
2. Who presses within the next 100 seconds or so gets the same id, not a new one.
3. Teleport with `TeleportOptions.ReservedServerId = id`. The first arrival creates the server, the others join it. (`ReserveServer` and access codes are deprecated.)

Players on consoles with cross-play off can land in a second server with the **same** id. One more reason for the lock.

## 4. The server closes
`game:BindToClose` gives you 30 seconds for everything together:
save with the new server id → tell the players in one sentence → `TeleportAsync` for the crew → wait for the writes that are still on their way.
When Roblox closes a server for moderation, teleports are off. So the save must already be enough: CONTINUE in the lobby is the safety net.

## 5. Coming back
- World first, then the time that was left. The clock and the enemies wait until somebody has pressed play.
- While things come back, two marks say so, one on the world and one on the player. Statistics, rewards and badges look at them, or a night, a coin or a tree counts twice.
- Be kind: a little fuel, a little health, no enemy next to the player. Nobody should lose while the screen still loads.
- A finished or lost run gets the mark **over**, or people continue a lost game.

## 6. Traps we stepped into
| What happened | Rule |
|---|---|
| A player's attributes were already gone in the save after `PlayerRemoving` | Keep your own list on the server |
| The pointer to the run was lost at shutdown, it was written in a `task.spawn` | Count every request on its way, wait for zero in `BindToClose` |
| Things were counted twice after loading | The marks from part 5 |

## 7. Test it
**Outside the engine:** the module takes store, clock and server id from outside, so plain Luau can play two servers at once: both open the same run, one falls silent, the store is down, two players leave in the same second.
**In Studio:** leave by day, in danger, inside a vehicle, during the tutorial, with everything built, after PLAY AGAIN. Use a test store.
**Only live:** the move between servers, CONTINUE with one and with two real accounts, an update while the team plays. Do this with your own accounts before players rely on it.

Teleports and reserved servers: https://create.roblox.com/docs/projects/teleport

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
