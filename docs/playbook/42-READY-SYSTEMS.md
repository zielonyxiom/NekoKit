# 42 · Ready systems

Twenty-three parts that many games need. Each is one file with rules only: no parts, no screens, no saving of its own. So they fit into any structure, and they can be tested without Studio.
In a game: `tools/systems/`. In the kit: `systems/`.

```console
python tools/gamekit/run.py system                    the list
python tools/gamekit/run.py system Quests,Daily       into this game, to src/shared/Systems
python tools/gamekit/run.py system tycoon             a set for a genre
```

| System | For | The trap it avoids |
|---|---|---|
| `Quests` | daily goals | three quests that all want the same thing |
| `Daily` | gift for coming back | a missed day that punishes |
| `Codes` | codes to type in | the list lying where everybody can read it |
| `Offline` | coins for the time away | a clock on the player's PC that gets turned forward |
| `Playtime` | gifts for minutes played | gifts that start again on a rejoin |
| `Board` | the best players of all servers | too many saves, and then none works |
| `Events` | live events, golden hour, boss night, one or several together | an event that breaks and leaves low gravity behind, or that ends another one |
| `Falling` | gift rain, meteors, coins after a boss | gifts on top of each other, or half in the ground |
| `Together` | a goal for the whole server | a goal that grows because of people who only watch |
| `Wishes` | gravity, light, music that several things change | the low gravity that stays forever |
| `Moments` | showing gains, unlocks and purchases | five popups at once, and thanks before the item is there |
| `Boosts` | 2x for ten minutes, bought or free | boosts that multiply each other until the economy breaks, a free one that ends a bought one |
| `Loot` | drops and chances | the unlucky player who never gets it |
| `Inventory` | bag, stacks, crafting | half a trade when the bag is full |
| `Upgrades` | prices that grow, buy many | rounding that lets someone pay less |
| `Trade` | two players exchange | changing the offer in the last second |
| `Placement` | building on a grid | furniture inside furniture, broken saves |
| `Rounds` | wait, play, result | waiting alone forever |
| `Waves` | enemies from a budget | ten bosses at once by bad luck |
| `Brain` | what an enemy does next | attacks without warning |
| `Hits` | is this hit possible? | damage from the client |
| `Suspension` | wheels on springs | cars that jump on slow phones |
| `Runs` | a long run after a restart | two servers writing one run (guide 38) |

Sets: simulator, tycoon, survival, rpg, round-game, tower-defense, pets, farm, driving, horror. A set is a start. Leave out what your game doesn't need.

## How to connect one
A system says **what is true**. Your code says **what it looks like**.
1. Read the first lines of the file, they show the calls.
2. The state is a plain table. In the starter game `SystemsService` keeps it per player:
```luau
Net.handle("Daily.Claim", function(player)
	local state = SystemsService:State(player, "Daily", Daily.new)
	if not state then
		return -- data is still loading
	end
	local answer, day = Daily.claim(state, os.time(), #REWARDS)
	if answer == "ok" then
		SystemsService:Save(player, "Daily", state)
		EconomyService:Grant(player, "Coins", REWARDS[day], "Daily") -- the reason must be in Config.Economy.Reasons
	end
end)
```
3. Nothing may wait between `State` and `Save`. Otherwise two quick clicks both win.
4. The server decides. The client may run the same file to show a preview, for example `Placement` and `Upgrades`.
5. Numbers go into Config, not into the system's file.
6. Then the screen, the sound and the moment of joy. A system without them feels like a form.

Changed one? Copy its test from `tools/systems/run.luau`, change it too, and run `lune run tools/systems/run.luau`.

**State of proof:** all rules are tested outside of the engine. On December 26, 2026 they also ran in Studio, one by one (`Runs` and `Board` with a table instead of the real store). `Moments` came later and its queue was then used in Studio in a real game. `Events`, `Together` and `Wishes` ran on a server in Studio on December 30, 2026, `Together` with made-up players. `Events.many` and `Wishes.sum` came on January 1, 2027 and have only run in the tests so far. They have not been played inside a finished game with many players yet. Play yours before you believe it.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
