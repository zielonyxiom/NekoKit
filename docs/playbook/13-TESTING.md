# 13 · Testing

## Before every test
Right place open? Edit mode? Nobody playing? Saved? Which store is used, mock or live?
The owner may join a test that you started. Look for their input (movement, chat, clicks) before you stop it.

## Short test (after each change, 2 to 3 minutes)
1. Start play. Console: no red lines from our scripts.
2. Do the thing as a player would: walk there, look, press. Not only by calling functions.
3. Take a picture from the player's eyes.
4. Do it wrong: too far, too poor, hands full, twice quickly.
5. Stop. Put the camera and light back.

**What Studio hides**, so test it on purpose: slow connection, few pictures a second (15 to 30), loading from the network, teleports, real purchases. "Works in Studio" is not "works live".
```luau
-- client command bar during a playtest. Back to 0 afterwards
settings():GetService("NetworkSettings").IncomingReplicationLag = 0.15
```
Simulated input doesn't reach everything either. Write down what only a real phone, controller or friend can prove.
Use the delay for everything that hands over a body, a tool or a vehicle.

## Full test (before a release, twice)
**New player**: empty save, from spawn to the third goal without help. Time to first fun?
**Life**: die, respawn, rejoin, leave in the middle, server closes.
**People**: two or more players. Studio's local server test, then real accounts.
**Devices**: all sizes in `08-UI.md`, one real phone, one controller.
**Money**: every product once in test mode: arrives, once, saved, still there after rejoin, usable. Then every button price against Roblox.
**Cheats**: wrong types, huge and negative numbers, spam, far away, other player's things.
**World**: walk every place from outside, all doors, all edges, jump on roofs, try to fall out.
**Time**: 10 minutes in one server. Parts, memory, connections stable?
**Truth**: every sentence on the game page is true.

## Watch a real person
The best test: somebody who has never seen it, no help, you say nothing. Write down each time they stop. Three people find most problems.

## Bugs
Red lines first: copy the Output window (or F9 in the running game) into a file, then `gamekit errors output.txt`. It counts the same ones, shows the line of code and what to do.
`docs/QA.md`: where, steps, expected, seen, how bad. Order: loses progress or money > can't play on > confusing > ugly.
**A fault that comes and goes:** a few good runs prove nothing. Write how often it worked ("5 of 6"), not "fixed", and compare with an empty place and with the last good version.
Fix the cause, then test the neighbours of the fix. Then run the first steps of the short test again.

## What an agent can't check
Sound by ear, how it feels in the hand, real phones, real friends, real teleports, real purchases. Name these openly and give the
owner a list with one line each: what to do, what should happen.

## Test helpers worth building on day one
- A Studio-only key for money and items, and one to jump to the next phase. Check `RunService:IsStudio()` on the server.
- Server functions to start each event, enemy and ending by hand.
- For fast games, one `BindableFunction` that exists only in Studio and sets a whole moment: places, ball, energy, clock. "Last second, ball in the air" is then tested in seconds instead of played for ten minutes.
- A switch for the device size.
- One command that prints the state: phase, players, counts.
Take them out, or make sure they can't run in the live game.

## Test your tests
A green test only helps if it can turn red.
```
python tools/gamekit/run.py faults src/shared/Util/Format.luau
```
It hides one small mistake at a time in a copy (`<` becomes `<=`, plus becomes minus, yes becomes no), runs your tests and lists every mistake that nobody noticed. Your files stay as they are. Another test command: `--run "..."`. More than 60 tries: `--most 300`.
- **Short of time? `--writes`.** It takes only the lines that change a save or a state, and also leaves each one out once. In one game a wrong reward line went unnoticed, because no test ever let a player win that reward.
- Write tests for the ones that hurt first: money, saving, trading, limits, who may do what.
- Some changes make no difference in the game. They need no test, so don't chase 100%.
- Works for modules without Roblox objects. The rest is tested in Studio.

*Example:* in our own ready systems 129 of 473 were not noticed at first, among them that one yes is not enough for a trade. The code was right, but nothing would have warned us. Later `--writes` found 14 more, among them that no test looked at **what** lies in a trade.

- Fresh test? Break the code on purpose once and see it turn red. One of ours read an old copy and stayed green on code that no longer existed. Another one turned red on six purchases that were fine, for the same reason. A test reads the newest export of the game's scripts, never its own copy in the test folder.
- **Red right after a fix?** First look whether the test reads the current file, and whether the stand-ins have the same start values as the real game. Both have sent us looking for faults that weren't there.
- For functions that take something away, check **which** item is left, not only how many.
- "Random" that comes from a formula (seed, day, user id): check that the step from one to the next doesn't repeat. `seed + n * big number` puts things in rows. Mix the bits first. Our own daily quests had exactly this fault, 712 of 800 steps were the same.

**"Always" and "never" are counted, not looked at.** A name must always stand over its creature? Count in every frame while a playtest goes through tutorial, boss, death and film:
```luau
local frames, bad = 0, 0
RunService.PostSimulation:Connect(function()
	frames += 1
	bad += if creature.Parent and not label.Visible then 1 else 0
end)
```
Then print both. In one game it ended at 0 of 15,171 frames.

**Prices and limits are written exactly.** A price of 1,234,567 shows as 1.23M, and the player stands there with 1.23M and can't buy. Choose prices the short text can say, and let a test look at all of them:
```luau
for name, item in Config.Shop do
	assert(Format.exact(item.Price), `{name} shows as {Format.abbreviate(item.Price)}`)
end
```

## Test the real server script
Modules can all be right and still not fit together. Put the real server script into a mock outside of Studio: small stand-ins for the services it asks for and a fake save library, a table is enough. Then let a player join, do the main thing, leave and come back. It runs in about a second and finds mistakes **between** modules.
Use it for what is slow to try by hand: a player leaves between two hits, midnight, two servers on the same day, a boss that interrupts, a save from last month.
What the engine does itself (physics, streaming, real saving) stays a test in Studio.

## The save test that finds the most
1. Fill **every** field of the save with a value that is not the default: numbers 7, 8, 9, every list with one entry, every switch the other way.
2. Leave. Join on another server.
3. Compare field by field, by a script. A field that was added later and forgotten in the saving, loading or migration shows at once.
Use a test store or a second account, never a real player's save.

## On GitHub, by itself
A new game brings `.github/workflows/check.yml`. After every push GitHub installs the tools, builds the game, runs the tests, and checks types, usual mistakes and format. A red cross means: open it, the first red line is the reason.
- Free in a public repository. In a private one it uses the free minutes of your account, about one per run.
- It can't press Play. What needs the engine stays a round in Studio.
- Never turn a check off to get the green tick. Fix the reason.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
