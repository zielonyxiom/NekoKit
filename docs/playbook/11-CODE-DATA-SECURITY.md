# 11 · Code, data, security

## If the game already has code
Read it first. Keep its structure, its names, its libraries. Bring over single ideas from here, one at a time, tested. A rewrite needs
the owner's yes and a reason a player would notice.

## New game: what the starter has
```
ReplicatedStorage.Shared        ServerScriptService.Server       StarterPlayerScripts.Client
  Loader   boot order             Services/                        Controllers/   DataController, UIController
  Config/  all numbers              DataService       priority 100 UI/            Vide screens + Theme
  Net/     one guarded remote       AnalyticsService  95           Kit/           Stage Safe Device Ui Icon Drawn
  Util/    pure, tested             EconomyService    90
  Presets/ light, colors            ReceiptService    50
                                    PlayerService
```
- **Loader**: requires every module, sorts by `Priority`, runs `Init` (no waiting), then each `Start` in its own thread. Modules reach each other through `self.Modules`.
- **Net**: every client message is one entry in `Net/Channels.luau` with a `Guard` check and a rate. That file is the whole attack surface.
- **DataService**: ProfileStore with session lock, versioned migrations, copy to the owner through Replica. In Studio it always uses the mock store.
- **EconomyService** is the only one that changes money. **ReceiptService** is the only `ProcessReceipt`.

Too much for a one-room obby? Then use less. A small game may be five scripts. The laws stay, the framework is a dial.

## Luau
- `--!strict`, types on public functions. `task.wait`, `task.spawn`, `task.delay`.
- Never start a line with `(`. It is read as a call on the line before.
- `local x = ...` before use. Declared below, the name is an empty global further up, with no error (`gamekit lint` finds it). Take the editor's hint "shadows a global" as an error too. A `nil` in the middle of a table breaks `#`.
- Bindables and remotes lose non-string keys and mixed tables, and copy everything. Send arrays or string keys.
- No table or function creation in per-frame code. One Heartbeat per system.
- Files over about 400 lines get split by job.
- Errors from outside (DataStore, Marketplace, Teleport, HTTP) always in `pcall`, with a retry that waits longer each time, and an end.
- A limit that players see (wall, locked zone, reach) holds for the camera, the aim helper, the markers **and** the server check. The number lives in one shared function that all of them ask.
- **One question, one function.** "Is this item worth keeping?" is answered in one shared module, and every button, hint and sort asks it. Two copies drift apart and give opposite advice.
- **Signs ask the function that pays**, never the raw number in the table. A boost, a pass or an event changes what is paid, and the sign must say the same.
- **The client counts what the server counts.** If the server allows only so many hits a second, the "+X" on the screen follows the same limit. Otherwise it shows money that never comes: with 4.5 taps a second ours showed 50% more than was paid. Measure it: add up every shown gain for a minute and compare with the real change.
- **A bonus that is open for a short time:** the client counts from the moment it appears, the server from the hit. Give the server the whole visible time as room, plus a little for the network, or it refuses fair hits.
- A card or sign that is only drawn again when its key changes needs **every** value its text uses in that key. The forgotten one stays old on the screen.
- Badges and other one-time things: decide from the saved numbers ("has 100 or more"), not from the moment it happens. Old players get them on the next visit, and a failed call to Roblox just tries again.
- A new rarity, zone or currency: search for **every** table that uses the old ones as keys (colors, prices, sounds, sorting, odds). The one you miss is nil only when the first player gets it.
- **A new tier between old ones:** saves store the number of the tier or item, so never renumber. The new one goes to the end of the list, and every tier gets its own `Rank` for the order (10, 20, 30 leaves room between). Sort and compare by rank, never by number. Test with a save made before the change: every old item must still be what it was.
- **Or give every level, page or item an Id that never changes and is never used again.** Saves, models and pictures know only the Id, the list may be in any order, and one table turns an Id into its place. Then something new can stand in the middle:
```luau
local Levels = { { Id = 1, Name = "Lake" }, { Id = 3, Name = "Cave" }, { Id = 2, Name = "City" } } -- 3 came later
local Place = {}
for place, level in Levels do
	Place[level.Id] = place
end
```
  Proof before publishing: saves written by the live scripts, opened by the new ones, compared field by field. 0 differences.
- `WaitForChild` without a time limit hides bugs. Give it one and handle nil.

## Security
Deep version with attacks, tests and account safety: `28-SECURITY.md`.

| The client may send | The client may never send |
|---|---|
| "I want to buy axe_2" | the price |
| "I hit this target" | the damage |
| "I'm at the door" as a hint | a position that pays out |
| a setting | "I won", an amount, another player's id for something that costs |

For every remote: right type, known id, NaN and huge numbers refused, near enough, owns it, cooldown on the **server's** clock, not too often.
Check and change without a wait in between, or two fast clicks both pass.
Anything in ReplicatedStorage and every LocalScript can be read by players. Secrets stay on the server.
Text from players goes through `TextService:FilterStringAsync` before others see it.
Free models: look for scripts, `require(number)`, `getfenv`, `loadstring`. Remove them.
Test it: call the remote with wrong types, negative numbers, 50 times in a second. Nothing may change.

## Saving
- Load, migrate, fill in missing, play, save on leave, on close and every few minutes. Session lock so two servers never write.
- If loading fails: say so and send the player to rejoin. Never start with empty data that later overwrites the real save.
- Version number in the data. Renamed key = migration.
- Save ids and numbers, never Instances. Keep it small.
- Leaving in the middle of a trade, purchase or round: decide who has what.
- **Test store**: Studio can write into the live store if API access is on. Use the mock store. If you must test on the real one, copy the save first and put it back after. We overwrote a real save in testing once.
- Leaderboards: ordered store, whole numbers, written rarely, not for admins.

## Purchases
1. `ProcessReceipt` in one server script only.
2. Player here and data loaded? If not: `NotProcessedYet`.
3. This `PurchaseId` already in the save? Then `PurchaseGranted`, nothing more.
4. Grant, remember the id in the same save, save, wait for success.
5. Only then `PurchaseGranted`.
**Passes** (`PassService` in the starter game does all of this):
- Ask `UserOwnsGamePassAsync` on the server on join and after a purchase.
- **The "purchase finished" event gives nothing by itself.** It also comes when somebody starts a free trial, and in a test a faked one opened our pass. Ask Roblox, again with longer waits until the answer is yes, then give.
- **Free trials** (since December 2026, off until you switch them on for a pass): `UserOwnsGamePassAsync` says yes during a trial too. What stays for good (items, currency, anything saved) needs `GetPassOwnershipAsync(player, id).Owned`. What a pass does is worked out fresh each visit, never written into the save ([Roblox docs](https://create.roblox.com/docs/production/monetization/passes)).
- **A limit that a pass makes larger** (storage, team, slots): read the bought passes from the save **before** anything is sorted or trimmed to that limit. Roblox answers later, and until then paying players would lose items at every join. Test: full storage with the pass, rejoin, compare items and income before and after.
Show prices from `GetProductInfoAsync`, they can differ per player.

## Admin tools
List of user ids on the server, checked at **every** action. Log what was done. Group roles that give badges don't have to give power.

## Rojo or Studio
- **Rojo**: files are the truth. Edit files only. Changes made in Studio scripts are overwritten. Build models and map in Studio, save the place.
- **Studio**: scripts in the place are the truth. Edit through the Studio MCP (`multi_edit`). Export copies to git regularly.
- Find out which one a game uses before the first edit: is there a `default.project.json` and is `rojo serve` connected?
- Two games open? Different ports, and check the place name before each write.

## Before "done"
`stylua src` · `python tools/gamekit/run.py lint src` · `luau-lsp analyze` · `lune run tests/run.luau` · playtest. Run what the project has.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
