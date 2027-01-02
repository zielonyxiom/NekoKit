# 10 · Game feel: motion, sound, camera, creatures

## One action, step by step
| Phase | Picture | Sound | Time (start value) |
|---|---|---|---|
| Wind-up | tool goes back, body turns | cloth, breath | 0.1 to 0.25 s |
| Move | fast, with a trail or stretch | whoosh | 0.05 to 0.12 s |
| Hit | short stop, flash, chips fly **away** from the hit | sharp + deep layer | stop 0.03 to 0.08 s |
| Follow | tool sticks or bounces, target shakes | debris | 0.15 s |
| Back | returns, a bit slower | - | 0.2 to 0.35 s |

Client shows it at once, server confirms the result. Never wait for the server to play the swing.
- At least 3 variants, shuffled, never the same twice. Pitch of sounds 0.94 to 1.06.
- The hit happens when the tool touches, not when the button is pressed.
- The target answers: moves, loses a piece, changes state. Show progress on the thing itself.
- Stronger tool: heavier sound, more pieces, longer trail.

## Camera
- LAW for games with aiming: scripts never turn the view. A "nice" shake made our aim miss, and players noticed within minutes.
- Safe ways to add punch: small field of view pulse (1 to 3 degrees), move the held tool, flash the target, sound.
- Third person and vehicles: smooth follow, no tree or wall in between, no sudden cuts.
- Third person with a locked mouse: players can tilt until only the ceiling is on the screen. Limit how far up the camera looks, right after the camera step, but not during a scene.
- Cutscenes: check the camera path against houses and trees. Always skippable. Give control back exactly where it was.
- Held items stay in the lower third and never hide the center.
- Every mode that takes the camera (scope, drone, photo, build) has a visible way out for keyboard, controller and touch, and the tutorial says it once.
- Test every scene with a reset: die in the middle of it, then check place, camera and mode.
- One tidy-up function per scene: camera, HUD, hidden bodies, sound. It also runs when the player resets, dies or leaves, and when the scene breaks with an error.
- **Fixed camera behind the player:** hide the player's own body on their own screen and keep the tool. Avatars differ too much in size to leave the view free.

## Sound
- Every important event has one. Layer: body, detail, space.
- Loudness by importance: warning > hit > reward > steps > ambience > music.
- Normalize files (`gamekit audio`). Loops without a click at the seam.
- 3D sounds with sensible roll-off. Not twenty at once: limit per kind.
- Ambience per zone and time of day. Silence is a tool.
- An agent can't hear. It can measure loudness and length: an `AudioAnalyzer` wired to the player gives `RmsLevel`, so you see that a sound plays and how loud it is next to the others. If it sounds good, only a person can say.
- Only sounds you may use: Creator Store, own, or licensed.
- Everything else about sound and music: `43-SOUND-AND-MUSIC.md`.

## Particles and effects
- **Explosions:** balls and round soft clouds look cheap. A few drawn frames (star, fire, smoke that tears open) on one billboard look far better:
```lua
-- sheet: ImageLabel in a BillboardGui, 4 x 4 frames of 256 pixels
for i = 0, 15 do
	sheet.ImageRectOffset = Vector2.new(i % 4, i // 4) * 256
	task.wait(1 / 24)
end
```
- **A mushroom cloud or another giant effect:** drawn the same way, about 16 pictures: flash, cap that rolls up and out, stem, dust on the ground, then it cools down and fades. Smaller than you think: the whole cloud has to fit on a phone. It stands beside the place where people play, not in it.
- **A blast that takes others with it:** the server decides who (distance, a limit in Config). The client shows the wave over the ground, and each thing flies up when the wave **reaches** it: distance divided by speed. All at once looks like a bug.
  Decide before you build: who gets them (nobody?), what is safe (things that belong to players), what is too big to fall, and does a second bomb go off too. Is somebody watching a scene at that moment? Show the blast when the scene is over.
- A picture that is shown for the first time can come about 0.2 seconds late, **even after preloading**. Keep each effect sheet on the screen beforehand, one point small and nearly clear.
- An effect as large as its object washes out the whole screen when the camera is close. Fade it by distance.
- `BillboardGui.DistanceLowerLimit` did nothing when we measured it. Set the size by script.
- A `ParticleEmitter` with an empty `Texture` draws nothing at all, and there is no error. Give it a picture.
- **Shape before amount.** Effects look cheap when all share one shape and differ only in color. Each family gets its own silhouette with a solid edge, and an empty middle where the character stands.
- Look at the picture on its **real background** before the upload. Tall thin spikes look like grass on a lawn. A shape needs a body, different heights and round ends.
- **Flipbooks:** one sheet of 1024 with 4 x 4 pictures. `OneShot` for splashes and smoke, `Loop` for auras. Lightning and other strikes look better with `FlipbookBlendFrames` off.
- **A band around a character:** a thin, invisible part with a ring picture on top and bottom, tilted and turning. It goes in front of the body and behind it, flat particles can't.
- Color from the palette. Alive for 0.3 to 1 s. Gravity on chips.
- Nothing stays: emit a number, then clean up.
- **A phone pays for the painted area, not for the number.** Area = Rate x average Lifetime x Size squared, added up over all emitters. Three times as many small sparks cost nearly nothing, one big soft cloud costs a lot. `Effects.report(model)` in `tools/studio` lists it, `Effects.compare(old, new)` says whether the new look got dearer.
- Start value for phones, if you don't measure: about 200 living particles, few lights.
- Premium effects are bigger and special, not a white screen.

## The moment you get something
![Left, wrong: eight messages around a new pet. Right: the pet large, one name, one number](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/reward.webp)

Every gain, unlock and purchase goes through **one** system, not through a new popup per feature. `Moments` in the ready systems (`42-READY-SYSTEMS.md`) keeps the order, you draw it:

| Size | For | Looks like |
|---|---|---|
| small | coins, wood, points | line at the HUD, the same thing adds up instead of piling up |
| medium | new item, level, daily gift | a card with the picture, one sound |
| big | rare thing, opened egg, bought with Robux | dark and blurred behind, the thing large and turning, confetti, a thank you |

- One after the other. Medium and big wait while the player aims, fights or watches a scene.
- "X got a rare Y" for the whole server skips the one who got it until their own reveal is over. Otherwise the chat tells them first.
- Hide the HUD behind the big size.
- A tap skips one, but not in the first 0.4 seconds: that tap still belonged to the game.
- Keep big rare. When everything explodes, nothing is special.

## Creatures and enemies
State machine: idle, notice, chase, attack, lose track, return. Write each change down.
- **Notice** is shown: head turns, sound, then it moves. That second is what makes it scary and fair.
- Paths: PathfindingService with an agent size that fits the body. Recompute when blocked, not every frame.
- Never through trees or walls, never sliding, never stuck: if it has not moved for 1.5 s, choose another point. Then teleport out of sight as a last way out.
- Attack has a tell, a window to escape, and a pause after it.
- Keeps off the campfire, shop or other safe place, but the player still feels it: eyes, steps, sounds.
- It also hunts players who do nothing.
- In groups, take turns and come from different sides.
- The server decides position and damage. The client makes it smooth and pretty.
- Decoration figures must not count as enemies for music and warnings.

## People (NPCs)
Face the player, have an idle, move their arms when they talk, a short name, one job. When hit, they react.
A player who is held or frozen needs a standing height computed from the body (R15: `HipHeight` plus half the root part. R6 has `HipHeight` 0, add the leg). Keep the height of the moment, and whoever was jumping floats.

Avatars and their copies hang on `Motor6D` **or** on `AnimationConstraint`. Code that turns joints must know both, or the figure stands stiff:
```luau
local function joint(model: Model, name: string): ((turn: CFrame) -> ())?
	for _, j in model:GetDescendants() do
		if j.Name ~= name then
			continue
		end
		if j:IsA("Motor6D") then
			local rest = j.C0
			return function(turn: CFrame)
				j.C0 = rest * turn
			end
		elseif j:IsA("AnimationConstraint") and j.Attachment0 then
			local hinge = j.Attachment0
			local rest = hinge.CFrame
			return function(turn: CFrame)
				hinge.CFrame = rest * turn
			end
		end
	end
	return nil
end
```
**A giant, a statue or a picture of a player's avatar:** a figure from `CreateHumanoidModelFromUserIdAsync` that was never in the world has its hair and hats somewhere else, up to 29 studs away in our case. The neck can lack a working joint too, then the head sits in the chest. `Avatar.assemble` in `tools/client` puts the body together by the attachments that two parts share, then the joints, then every hat. Do it before you scale and anchor, and test with several real avatars: a blocky one, a modern one, one with hair.

**Walking by script (legs, wings, wheels):** never `time * speed`. When the speed changes a little, the whole past is scaled again and the feet jump. Keep an own clock and add to it:
```luau
speed += (wanted - speed) * (1 - math.exp(-8 * dt)) -- smooth, or the steps stutter
phase += dt * speed -- each frame
leg(CFrame.Angles(math.sin(phase) * 0.6, 0, 0))
```
Measured on one creature: the largest jump between two frames was 126 degrees before and 14 after.

Read the angle over time in a playtest. One screenshot doesn't prove that something moves.

Lines under 12 words. Each line gives a reason or a goal.

## Vehicles
- Enter, drive, leave must work the first time. Whoever sits first drives.
- Keys on screen while driving. Path on the ground to the goal.
- Tune in this order: grip, brakes, steering at speed, then top speed.
- Seats for the full crew. Cargo doesn't stick through the cab.
- What happens when it is upside down, in water, or the driver leaves the game?
- Impact: measure the change of speed between frames. In `Touched` the speed is often already near zero.
- Set network ownership to the driver on purpose. The server checks speed and distance.
- **It shakes on phones?** Then the springs push with the force from the **start** of the frame. With few pictures a second that force is far too big and the car jumps. Work out the speed for the **end** of the frame instead:
```luau
-- press: how far the spring is pushed in. up: speed upward. k, c: spring and damping, per mass
up = (up + dt * (k * press - gravity)) / (1 + dt * c + dt * dt * k)
```
  That is one spring. A car has several on one body, so solve them together, and a spring only pushes, never pulls. Test the **parked** car at 60, 30, 20 and 15 pictures a second: it must stand still. A `VectorForce` that carries the weight while wheels touch the ground takes away the last trembling.
  We measured this in Studio at low frame rates. Proof from real phones is still open.
- **Getting out**: the player's own device puts the player beside the door. If only the server does it, the seat still holds them for a moment on slow connections and they fly or fall. Studio hides this: test with a delay (`13-TESTING.md`). Choose the first side of the car that is free.
- **Engine sound**: one loop sounds like a toy. Three at once: idle, engine under load, tires. Volume and pitch follow a smoothed **engine** speed, not the speed of the car, and a few gears let the pitch fall and climb again. Loop only the clean middle of a recording (`AudioPlayer.LoopRegion`). Measured with meters, nobody has judged it by ear yet.
- A helper for beginners: the car steers toward the goal while they hold forward. Their own steering always wins.

## Scares, big moments, endings
Build up, silence, moment, release. Rare and short. Offer a switch for jumpscares. Never flash fast (more than 3 per second).
Big reward: rays, burst, sound, your number, 1 to 3 seconds, can be skipped.

## Short scenes in the middle of a match
A dunk, a finishing move, a goal: a camera cut makes it feel huge, the first three times.
- **Rare.** One cooldown for the whole server, not one per player. Players asked us to keep them rare.
- **At least three camera versions,** never the same twice in a row.
- **Clear view:** hide every body that is closer than about 3 studs to the lens, or stands in the first 60% of the line to the hero. Show all of them again afterwards, also when the scene is broken off. **Never hide the hero of the scene.** Name tags are off while it runs.
- **Quiet around it:** effects and messages of other players go to a small strip at the side.
- **Look at every camera:** a test switch in Studio holds one moment of the scene still, then take a picture from each version.
- **Stop the world fairly.** A freeze must push **every** clock by the same time: match, shot clock, cooldowns, effects that end. Easiest: all of them ask one shared match time that stands still.
```lua
local frozen = 0 -- seconds the match has stood still so far
local function matchTime(): number
	return workspace:GetServerTimeNow() - frozen
end
-- after a scene of 1.8 seconds, once, on the server:
frozen += 1.8
```
Every clock that compares with `matchTime()` is right again without touching it. During the scene nobody may score or lose.

## Scripts that turn heads, arms or bodies
Roblox is replacing the `Motor6D` joints of R15 avatars with `AnimationConstraint` joints, and has announced to switch all games over ([announcement](https://devforum.roblox.com/t/avatar-joint-upgrade-aju-phase-2-rollout-updated-migration-recommendations/4656414), read December 2026).
- Setting `C0` or `C1` on the new joints is an error. Looking for `Motor6D` finds nothing. Handle both kinds.
- Turn a joint with its `Transform`, on the client, in `RunService.PreSimulation`. To look or reach at something: `IKControl`.
- Send the direction, not the pose: an attribute with the aim, and each client turns the figure.
- Old scripts for recoil, leaning or carried things: test them now with `StarterPlayer.AvatarJointUpgrade`, before the switch does it.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
