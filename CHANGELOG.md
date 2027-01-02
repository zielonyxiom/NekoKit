# Changelog

## 2.30.0 (January 2, 2027)
`gamekit faults --writes` checks every line that changes a save.

- New mistake in `gamekit faults`: a line that writes is left out once. `--writes` tries only such lines. In our own ready systems it found 14 that no test noticed, and all have a test now.
- `Board` got simpler: one list less, the same result.
- Guide 11: fixed Ids, so a new level can stand in the middle of a live game. Guide 06: a new model against the others of its kind.

## 2.29.0 (January 2, 2027)
New tool: `Effects` says what particles cost a phone.

- `tools/studio/Effects.luau`: painted area of every emitter, the dearest first, what looks wrong (no picture, fully clear, lost before a bright sky), and old against new.
- Guide 10: shape before amount, flipbooks, a band around a character. Guide 27: beams by day. Guide 16: two players started by script, and why a setting changed from a tool can do nothing.

## 2.28.2 (January 2, 2027)
Skins that look worth buying, and previews that stay right.

- Guide 34: skins for items people already have, a ladder where each rarity adds one visible thing, flames on a held weapon, when to switch effects off, and a preview that always shows the equipped item.
- `Aura.luau` is off in a low graphics setting and while the own weapon is hidden. Far away its light goes off too, before only the rest did.

## 2.28.1 (January 2, 2027)
How to add a new area to a game that is already live.

- Guide 37: count every list with one entry per area, compare the upper limits, keep old saves right.
- Guide 13: "always" and "never" are counted in every frame. Guide 08: one picture inside its window before the whole set, and no text that hides on purpose.

## 2.28.0 (January 2, 2027)
Game passes are safer: a faked purchase gives nothing, and free trials work right.

- Starter game, `PassService`: the "purchase finished" event only makes the server ask Roblox. Free trials (new since December 2026) work but are never saved. New: `PassService:Bought` for things that stay, `Changed` now also says when a pass is gone.
- **Your game has an older starter game?** Take the new `PassService.luau`. Its `Changed` event has a third value now, `has`.
- `gamekit lint` and `check` warn when a script trusts the purchase event (V017). `UiCheck` finds text under 9 points.
- Guide 11: passes, trials and limits that a pass makes larger. Guides 08, 10, 12, 13 and 47 to match.

## 2.27.0 (January 2, 2027)
Numbers on the screen now tell the truth.

- Starter game: short numbers always round down, also at the edges, and never say "1000K". New `Format.exact` (is this price written exactly?) and `Format.plain` (no more 30.000000000000004).
- `UiCheck` also finds broken numbers on a screen: long tails, 1000K, nan, inf, nil.
- Guide 11: the sign asks the function that pays, the client counts what the server counts. Guides 08, 12 and 13 to match.

## 2.26.2 (January 1, 2027)
Bought boosts are safe from free ones, and creatures walk without jumps.

- `Boosts`: the same boost can run bought and for free, each with its own end. Together they count once. New: `Boosts.drop`.
- Guide 10: an own clock for legs, wings and wheels. Guide 47: what every event has to show. Guide 08: lists that keep their place, new signs tried in every mode.

## 2.26.1 (January 1, 2027)
New rarities can come later without breaking old saves.

- Guide 11 and the brainrot template: the place in the list stays what the save stores, a new tier goes to the end and gets its own `Rank` for the order.
- Guide 04: how many simulated players a comparison of two money versions needs.
- Guide 13: tests read the newest export of the scripts, never an old copy of their own.

## 2.26.0 (January 1, 2027)
Several live events can now run together, and avatars with a broken neck are put together right.

- `Events.many`: a list of running events. Each has its own end and its own way back, so the end of one never ends another.
- `Wishes.sum`: boosts of several events add up, with a cap.
- `Avatar.assemble` joins body parts by the attachments they share, so a missing or empty neck joint no longer puts the head into the chest.
- Guide 47: titles and small signs when many events run, and big things in the sky at phone size. Three new rows in the list of mistakes.

## 2.25.0 (January 1, 2027)
Item pictures that fill their slots, and parts that sit right on every body.

- **`gamekit slot`** measures what you can see of a picture and says how big, where and how tilted it goes into its slot. `--tilt best` finds the tilt that shows it biggest.
- Guide 06: eyes, hats and horns are placed by the joint they belong to, and how to check all models in one row.
- Guide 08: items in slots. Guide 12: three new mistakes, also a ladder on a round wall.

## 2.24.1 (January 1, 2027)
A new NekoKit trailer, 35 seconds: from one sentence to two real games.

- It shows the light presets, the tool that learns from other games, and both games.
- Each GUI preset now begins with the one sentence you can say to your AI.
- The download is smaller: the videos stay on the page and are not in the zip.

## 2.24.0 (January 1, 2027)
A much simpler front page, a template for brainrot games, and a tool that learns from other games.

- **New front page.** Short text, and every part of the kit with a picture and one sentence you can say. The long lists moved to `docs/CONTENTS.md`.
- **Snipe for Ducks trailer** and eight pictures from it, in `showcase/`. The whole showcase is a gallery now.
- **Learn from other games** (guide 50): reverse engineering the fair way. What to record, how to read money, waiting times, motion and sizes, and what you may take.
- **`gamekit study`** measures a recording: the first minute on one sheet, cuts, sounds, and a counter on the screen as a column of numbers with times. `--prices` finds the rule behind a row of prices.
- **Template for a brainrot collecting game** (guide 48, skill `roblox-brainrot-game`, `templates/brainrot/`): light, colors, numbers, price list, plan, mistakes.
- **Writing good prompts** (guide 49): five parts of a good wish, and the words that cost rounds.
- Guide 32: how to give the same film another song.
- Two leftovers in the tools removed, found with ruff.

## 2.23.0 (December 31, 2026)
Trailers like in the cinema, and the lessons of a long release day.
- **`gamekit video`** now takes single sounds (`sounds`), music that begins later (`music_at`), cinema bars (`bars`) and soft cuts (`dissolve`). Recordings from Studio no longer stutter: each picture is taken once.
- **New: `gamekit clip take.mp4`** finds doubled pictures, parts that stand still, black parts and broken files.
- **`Film`** can fly behind a bullet and look through a scope that searches, rests and locks on. Calculated in the new `Shots`, tested outside of Studio, not yet seen in it.
- Guides 31 and 32: what makes a scene look like cinema, a scene with sounds only, an icon out of a thumbnail, layered files.
- Guides 08, 09, 10, 14 and 47: HUD places per device, haze and flat pictures, giant effects, a blast that takes others with it, a new weather, a clock that can be stopped, pay while nobody plays.

## 2.22.0 (December 31, 2026)
Gift rain, meteors and giants without the usual faults.
- **New ready system `Falling`:** where each thing lands, the same on the server and on every device, never on top of another, never half in the ground, and a pay that gets smaller but never stops.
- **New `client/Avatar`:** puts hair, hats and limbs of a player's avatar in place, for a giant, a statue or a picture. Works with the old and the new kind of joints. Tested by calculation, not yet with a real avatar in Studio.
- `WorldCheck` also lists visible models at 0, 0, 0. Run it while an event is on.
- Guides 10, 12 and 47: people who join in the middle, silent limits, beams far away.

## 2.21.2 (December 31, 2026)
Three small lessons about looks, from a finished game.
- Guides 06 and 12: a picture on a mesh covers its color, so look at all levels side by side once.
- Guide 08: a special button is special in its fill only, and a card picture with text below keeps its subject in the upper half.

## 2.21.1 (December 31, 2026)
A new check for clean-up that never runs.
- **`gamekit lint` V016:** a script that listens to its own `Destroying` (or the one of its folder) gets a warning, because Roblox cuts its connections when it is destroyed. Tried on about 2,100 files, 4 hits, all of them this pattern.
- Guides 12 and 47: a tool that can be taken away lets a script that stays do the clean-up.

## 2.21.0 (December 30, 2026)
Big updates without broken scripts: many exact changes at once, all of them or none.
- **`gamekit patch changes.md game`** reads a list of old and new lines, looks if every change fits, and only then writes. If the game has moved on, it names the line that is different. Run it again on a newer copy, and what is in already is left alone.
- Fixed: `gamekit faults` tested a copy without `.sh` and other small files, so some tests could not start. Now only pictures, sound and models stay behind, and it says which.
- Guide 13: what a stand-in for Roblox is good for, midnight and leaving between two hits for example.

## 2.20.0 (December 30, 2026)
Look into a saved Studio file without Studio: what got lost, which script was cut off, and code that hides in free models.
- **`gamekit place Game.rbxl`** says what is in the file, finds the usual tricks of bad free models (code from somebody else's account, code far to the right, texts written as numbers) and scripts that never start where they are.
- **`--against older.rbxl`** lists what is gone, new, moved or changed since an older save, the largest piece first.
- **`--scripts folder`** writes every script as a file, so your AI and git can read a game that lives only in Studio.
- It reads and never changes the file, needs nothing but Python, and took under 7 seconds for a real game with 195,000 things.

## 2.19.0 (December 30, 2026)
Buttons inside Roblox Studio: a NekoKit panel that finds world mistakes and changes light and colors with one click.
- **`gamekit plugin`** puts the panel into Studio, `--remove` takes it out. It flies you to things that hang in the air or will fall, checks texts and buttons, and Ctrl+Z takes back what it changed. Tried button by button in Studio.
- **Light presets fixed.** In a new game Roblox drew no haze, because there was no `Sky`: the presets now add one. Sunset is really pink and orange, the night can be read, and the other presets match their descriptions.
- **The starter game no longer looks flat:** real shadows and colors from the first Play.
- New pictures: all 16 kinds of light on the same small house, and the scene to try your own (`brand/scene.luau`).
- `Events`, `Wishes` and `Together` ran on a server in Studio for the first time.

## 2.18.1 (December 30, 2026)
Four more lessons from a running game: clear touch buttons, a calm tutorial, one answer per question, and signs missing in screenshots.
- In the guides 08, 11 and 16 and the list of mistakes.

## 2.18.0 (December 30, 2026)
Your whole game on one page: what works, what is next, mistakes in the code, prices, products and the last changes.
- **`gamekit page`** reads the docs your AI keeps, the code and git, and opens one page in your browser. Nothing leaves the PC. It is also in the menu, under "my games".
- A price list in the game's `docs/` gets drawn on it as a timeline.
- New games no longer show Python's `__pycache__` files as changes in git.

## 2.17.1 (December 30, 2026)
A rule for shops and gifts: test each one against what a player at every stage already owns.
- In guide 14 and the list of mistakes. It comes from a money simulation and is marked as not confirmed in a running game yet.

## 2.17.0 (December 30, 2026)
Errors in plain words: paste Studio's Output window, and the kit says what each red line means and what to do.
- **`gamekit errors output.txt`** knows about 40 kinds of Roblox errors. It counts the same ones, shows the line of code, and keeps the order, because the first error often causes the others. For your AI it works with `--json` or a pipe.

## 2.16.0 (December 30, 2026)
Pictures: the kit at work, wrong and right side by side in the guides, and your prices drawn as a timeline.
- **Screenshots** of the menu, the sign and the checks, made from real commands by `brand/screens.py`.
- **Wrong and right** for windows, rewards, phone buttons, colors and models, on the front page and in the guides that explain them.
- **`gamekit economy --picture prices.png`** draws purchases, walls and time with nothing to buy for three kinds of players. A second example shows a price list without walls.
- Fixed in `economy`: a long time without anything new at the end counts as a wall too, and "in the order of the list" buys everything once before it buys levels.
- Fixed: `gamekit ... | head` no longer ends with an error.

## 2.15.0 (December 30, 2026)
The price check now knows gifts, events and boosts, and tells you how long a player has nothing left to buy.
- **`gamekit economy`:** a list `extra` for everything else that gives money, `from` for things that a level opens, the share of time with nothing to buy, and the share of money that doesn't come from playing. Old price lists work as before.
- **UI guide:** repeated actions belong on the screen, buttons in the world are tested in the fullest scene.

## 2.14.5 (December 29, 2026)
Explosions from a few drawn frames instead of round clouds, and they show up on time.
- **Game feel guide:** how to step through a sheet of frames, and why the first effect often comes late.

## 2.14.4 (December 29, 2026)
Auras that stay beautiful when twenty of them stand side by side.
- **`Aura.luau`:** one number for the size and one for the strength of all auras. Passed the type check, not played in Studio yet.
- **Rare items guide:** strong auras that cost almost nothing, auras in water, big versions, and why a strong Highlight looks cheap.

## 2.14.3 (December 29, 2026)
No button on the screen is forgotten on a controller any more.
- **UI guide and skill:** a small table with mouse, touch and controller for every button outside of windows, before the screen counts as done.

## 2.14.2 (December 29, 2026)
A correction: waiting three minutes does not stop Studio from freezing.
- **Taken out:** that tip from 2.14.1. It froze after eight quiet minutes too, the cause is unknown.
- **Testing guide:** how to treat faults that come and go. Count the runs, don't write "fixed".

## 2.14.1 (December 29, 2026)
Test the impatient player: lessons from trying out live events.
- **Guides:** minigames with a countdown, decoration that blocks the view from the sides, and tints at night.

## 2.14.0 (December 29, 2026)
A script now looks at your screens too, and finds what a tired eye misses on a phone.
- **New tool `UiCheck`:** text and buttons outside the safe part, under Roblox's own buttons, stick or jump button, too small for a thumb, or on top of each other. Its rules are tested, it was not run in Studio yet.
- **Guides:** the device emulator instead of a small window, marks on notch phones, shadows only near and in view, request limits that allow two quick taps, even steps between zones.

## 2.13.1 (December 29, 2026)
Live events that small servers can win too.
- **`Together` changed:** the goal grows with those who really help, not with everybody in the server. Copy the file again if you use it.
- **Guide 47:** when an event is worth building, fair rules for slow connections, rewards counted in minutes of normal play.

## 2.13.0 (December 29, 2026)
Clicks and hits sound at once, and a save test finds the field you forgot.
- **`Sounds.luau`:** short sounds stay loaded, so they don't start late. `Sounds.missing()` names what didn't load. The method worked in a real game with `Sound`, this file was not run in Studio again after the change.
- **Guides:** the save test that finds the most, one shared number for every limit, badges from saved numbers, taking a paid thing out, hints that end, a way out of every camera mode.

## 2.12.0 (December 28, 2026)
Hundreds of icons go into Roblox with a handful of uploads.
- **New command `gamekit bundle`:** packs PNGs into a few `.glb` files and writes the script that reads all picture ids in Studio. The way was used for 203 pictures in 6 uploads. The command itself has not been through an upload yet.
- **UI guide:** still pictures instead of many turning 3D models in cards.

## 2.11.6 (December 28, 2026)
Icons stay sharp when a reward screen shows them big.
- **UI guide:** a sheet for small icons, an own picture of 1024 for each big one, with room for the shadow.

## 2.11.5 (December 28, 2026)
Icons that should match a reference are measured now, not guessed.
- **UI guide:** what to measure on a reference button, how to render the real model in passes, how to compare. A working method, not proven yet. Icons from flat vectors stay for simple own styles.

## 2.11.4 (December 28, 2026)
How to edit a script that builds your map without losing the map.
- **Studio guide:** copy and checksum first, never run a damaged builder, bring back only the lost parts from an older version.
- **Modeling guide:** length and triangles right after the first rough build.

## 2.11.3 (December 28, 2026)
Glowing parts keep their color instead of turning white.
- **Rule for Neon:** one color channel at 0.2 or less. The glow preset of the starter game follows it now, its new color was not looked at in Studio yet.

## 2.11.2 (December 28, 2026)
Your AI can draw clear cartoon icons from code, without Blender.
- **UI guide:** an example icon as SVG with ink line, hard shadow and light edge, and the rules that keep it readable at 40 pixels.

## 2.11.1 (December 28, 2026)
Three lessons from modeling weapons: the right proportion, a cheap outline, and skins judged on the model.
- **Modeling guide:** check the main proportion with a number, a black outline from an inside-out shell, every skin rendered on the model.

## 2.11.0 (December 28, 2026)
Everything for a live event: a goal for the whole server, and effects that never get stuck.
- **New ready system `Together`:** a goal that grows with every player and shrinks when one leaves. The prize goes once, to those who helped.
- **New ready system `Wishes`:** several shows may change gravity, light or music at the same time. The strongest counts, and at the end the normal value is back.
- **Guide 47:** what makes an event worth talking about, how to build it and how to test it. Both systems are tested outside of Studio, not played yet.

## 2.10.1 (December 28, 2026)
Reward moments were tried in a real game in Studio, and long maps get their own check.
- **`Moments`:** longer times that felt right in the game, and `first = true` for something the player just asked for.
- **Guides:** the missing far end of long maps, names over many things, news that spoil a reveal, scenes that always tidy up, recording clips.

## 2.10.0 (December 28, 2026)
Live events now always end cleanly, and daily quests are really mixed.
- **New ready system `Events`:** low gravity, golden hour, boss night. Everything goes back at the end, also when the event's own code breaks. Tested outside of Studio, not played yet.
- **Fixed in `Quests`:** the choice walked through the list one step per day, 712 of 800 steps were the same. Now it is mixed, with a test. If your game has this system, copy the file again. Players keep today's quests.
- **Guides:** testing the whole server script outside of Studio, delivering changes for a game without files, admin panel and events, tests that can turn red.

## 2.9.1 (December 28, 2026)
Modeling lessons for things that open, like eggs and chests.
- **Modeling guide:** look at a model open and closed, flat pieces without dark streaks, textures the right way up, colors for Neon (a guess so far), limbs under thick clothes, heads on see-through bodies.

## 2.9.0 (December 28, 2026)
What an owner corrected again and again while a real game was built is now in the rules: calm windows, bigger cards, rewards that feel good.
- **New ready system `Moments`:** gains, unlocks and purchases in three sizes, one after the other. Small ones add up, big ones wait until the player is free, a tap skips one. Its tests run outside of Studio, it has not been played yet.
- **Windows and shops:** HUD away, blur and dark behind, icon in the header, four cards in a row, outline and shadow on every picture. Marked as taste, not as measured.
- **What "sloppy" means:** too many things, plain shapes, weak textures. Take away first.
- **First minutes:** one simple loop, extras one by one, a 3D arrow instead of text.
- **Showing work:** early, one full-size picture per screen.

## 2.8.1 (December 28, 2026)
Small lessons from polishing a real game: clear views, calm labels and models that keep their colors.
- **Guides:** washed out models, things that bob on water, long views without a crowd, name labels that don't cover each other, a fixed camera behind the player, checked backups of scripts.

## 2.8.0 (December 28, 2026)
The mistake check now finds variables that are used before they exist, a fault that Roblox never reports.
- **New check V015:** a `local` below its first use is an empty global up there. Tried on 619 files of well known open Roblox code, no false alarm.
- **Fixed:** the check called an own function named `wait` old Roblox code.
- **The check on GitHub** tries downloads again when GitHub is busy, here and in new games.
- **Guides:** testing in Studio without chasing ghosts, phone layout on a PC, fewer shadows, safe "select all", messages beside windows, waterfalls, matching a reference by measured colors.

## 2.7.3 (December 28, 2026)
A hole in a 3D model now counts as a fault until it is measured that nobody can see it.
- **`chunky.py`** looks at every part with missing faces from 40 sides and says if the inside can be seen. `gamekit mesh` and the modeling guide follow the same rule.

## 2.7.2 (December 28, 2026)
How to make a light version of a 3D model without losing its look.
- **Modeling guide:** count first, remove hidden faces, then reduce, keep eyes and color borders, compare side by side, place parts by the new file. And try a model in every place where it will stand.

## 2.7.1 (December 28, 2026)
Your AI finds pieces of a 3D model that hang in the air, before you upload it.
- **`gamekit mesh --loose`:** names every piece that touches nothing. On a set of 60 characters a check like this found 19 with faults that looked fine in pictures.
- **Modeling guide:** placing parts without guessing, looking at a moved pose, glow and dark colors that keep the shape, one budget for a full server before the first model, one test upload before the rest.

## 2.7.0 (December 28, 2026)
Your AI now reads every exported 3D model back and finds missing faces, lost colors and heavy parts before you upload it.
- **New command `gamekit mesh`:** works on a `.glb` from any 3D program, without Blender. Triangles, open edges, colors, UVs, size and place of every part.
- **`chunky.py`** names the biggest parts and says where faces are missing.
- **Modeling guide:** soft edges without holes, one picture layout for a whole set of skins, checking a model after the upload. Learned while making a set of weapons with many skins.

## 2.6.0 (December 28, 2026)
Your AI can improve code with proof, teach you scripting, and check if your tests would notice a mistake.
- **New skill, one improvement with proof:** "clean up the code", "too many remotes". It chooses one thing, measures before and after, and takes its change back when nothing got better. The idea comes from [improve](https://github.com/danielwh2/improve) by danielwh2, written new for Roblox.
- **New skill, the teacher:** "teach me scripting". Questions and small tasks in your own game, a map of what you can do already, and it goes on next time where you stopped. Adapted from the tutor by [Jane Street](https://github.com/janestreet/agent_skills) (MIT). Not tried with a real beginner yet.
- **New command `gamekit faults`:** hides small mistakes in a copy of your code and lists the ones that no test noticed.
- **Used on ourselves:** our ready systems missed 129 of 473 such mistakes. After nine new tests it is 59, mostly exact edges and choices that make no difference. The systems themselves were right, no need to copy them again.

## 2.5.4 (December 27, 2026)
More from renovating a real old game: plan before polish, and test like somebody who never played.
- The skill for existing games looks for test flags that hide a broken tutorial, and asks for a plan before a big renovation.
- Six new lines in "Our mistakes", and tips for map size, menus that cost frames, and setting fonts by family.

## 2.5.3 (December 26, 2026)
Repairing an old game goes faster: what to look for first, and one palette over a whole map.
- The skill for games that already exist looks for leftover test tools, scripts that rebuild the world, too many colors, too much text and a long way to the first job.
- **New in guide 27:** give a map with a thousand colors one style in one run, and how to keep the way back.
- Five new lines in "Our mistakes". One fix is marked as not played yet.

## 2.5.2 (December 26, 2026)
Five new lessons from building a 3D menu, and the preview shows every font.
- **Five new lines in "Our mistakes":** an X that works only sometimes, buttons on 3D windows that ignore the mouse, cut shapes with gaps, greyish white, and a new GUI that nobody recognized.
- **Fixed:** the preview page for GUI presets skipped its first font.

## 2.5.1 (December 26, 2026)
Switch parts of your live game on and off without publishing it again, a guide for everything after the release, and five more mistakes that get caught by themselves.
- **New guide 47, Running a live game:** live settings (Configs), Roblox's Error Report, restarts that don't annoy anybody, rules that depend on country and age, other languages, badges.
- **New in the starter:** `FlagService`. Switches from `Config/Flags.luau` can be changed on Creator Hub while people play. Players get a message before their server restarts.
- **Five more mistakes get caught by themselves**, in every AI and at every commit: old Roblox names in new code, `wait`, saving or web calls without a `pcall`, client scripts that ask for server-only places, `LocalPlayer` on the server.
- **Fewer false alarms:** the check called correct lines wrong when a line began with a bracket, and loops that end with `break`. It judges them like Luau itself now.
- **Any name works:** a game called "Don't Chop!" or "Żółty Kot" was refused before. New games also get a README of their own.
- **The installer is tested on a fresh Windows PC** at GitHub, after each change and once a week: from nothing to a new game that builds. It doesn't ask six times if you trust Rokit's tools any more, and it says so when Roblox Studio is missing.
- **Leaderboard (`Board`), please copy it again:** when a player left at the moment their number was being saved, the board tried to save nothing, again and again. Everybody else had to wait longer for their turn.
- **Continuing a long run** (guide 38) worked live once, for one player. The guide says what is still unproven.
- **Fixed:** sounds longer than 20 seconds were cut off. The first spawn was too bright. Messages lay a little over the coins on a phone.
- Six new lines in "Our mistakes", all from tonight's tests.
- The page starts with how to start, and its long lists fold away. Under every picture stands a sentence you can say to your AI, and the GUI presets have names and a place side by side. The AI now also understands "make icons for my items" and the names of the presets.

## 2.5.0 (December 26, 2026)
The starter game was played in Roblox Studio, its mistakes are fixed, and GitHub now tests every change by itself.
- **An introduction** of 27 seconds at the top of the page. Picture, motion and music are made by code.
- **Played in Studio:** the starter game starts, loads the player and shows the coins, on a PC and as a phone. All 18 ready systems ran one by one, and the new sounds and messages were measured there. Found and fixed: a new game had no floor, so the player fell forever, it used the old chat, and the example in `Hits` was missing two parts.
- **Money, please copy these into a game made with an older kit:** a purchase is confirmed only when it really is saved (`ReceiptService`, `DataService.Saved`). A price below one coin was free. Something paid with Robux got lost when the player was at the limit of that currency (`EconomyService`).
- **Fixed too:** text with broken characters could stop a player's saving (`Guard.string`). `Started` fired after the first service instead of the last (`Loader`). 1,150 was shown as 1.14K, and very big numbers as 1e+21 (`Format`). The coins in the corner sat too low and didn't grow with the screen. A server with a slow clock could take today's quests away. A bag that got smaller lost what was in it.
- **New in the starter:** game passes (`PassService`), short messages on the screen (`Toasts`), a floor and light until you build your own (`GroundService`), settings for VS Code, the same line ends on every PC.
- **New sound system:** `tools/client/Sounds.luau` plays every sound by name, with variants, limits, sliders and music that fades over.
- **New ready systems:** `Offline`, `Playtime` and `Board`.
- **Tests on GitHub:** the kit on Linux and Windows, then a new game is made and checked. New games bring the same check along.
- Tests run with `lune`, which `rokit install` brings. `luau` was never part of it.

## 2.4.5 (December 26, 2026)
Tip Off, the basketball GUI, was played in Roblox Studio, and its page shows real screenshots now.
- Ten of its pictures come from Studio: lobby, shop, locker, places, result, title, loading, joining and codes.
- Fixed there: big titles were too small, because Roblox stops at `TextSize` 100. Bigger words use a `UIScale` now.
- Fixed there: the fine dot pattern in Tip Off and Neon Arena came out as big blobs.
- `play.mjs` stops with an error when a text is over 100, so this can't hide again.
- Took one of these presets before? Copy the new `src` files over yours, but keep your ids in `Images.luau`.

## 2.4.4 (December 26, 2026)
Tip Off and Neon Arena leave room for the notch of a phone.
- Everything that sits at a side moves out of the notch, windows and backgrounds still fill the whole screen. `Kit.side` does it by itself for your own parts.
- Tip Off: daily quests keep their progress when the match screen is built again, and fold away on phones, where the left thumb goes (`Live.fold()`).
- Neon Arena: the season gift and the settings button don't lie on top of each other on a phone with a notch.
- `play.mjs` can play as a phone: `TOUCH=1` for thumbs, `NOTCH=47,47` for the notch.

## 2.4.3 (December 26, 2026)
Menus that slide away always come back, and your AI can switch Studio to a phone by itself.
- Tip Off and Neon Arena kept the resting places of their parts in a table that Luau may empty. Fixed, and the self-check warns about it now. Took one of them before? Copy its new `Live.luau` from `gui-styles/<preset>/src` over yours.
- New in the guides: phones with a notch, own jump buttons, a camera that looks at the ceiling, and checking every camera of a scene.

## 2.4.2 (December 26, 2026)
The GUI presets stay on the screen when a player respawns.
- Night Harbor, Sunny Patch, Pixel Keep, Tip Off and Neon Arena kept their screens in a Folder, and Roblox deletes that with the old character. They sit in one ScreenGui with `ResetOnSpawn` off now. Checked in Studio: after a respawn everything is still there and the buttons we clicked work.
- Took a preset before? Copy its `src` again. If you moved screens by hand, put them from the Folder in StarterGui into a ScreenGui with the same name and `ResetOnSpawn` off.
- Tip Off: long move names fit into their button, and a late result board never opens over the next match.
- `play.mjs` has a new step, `respawn`.

## 2.4.1 (December 26, 2026)
Lessons from a fast sports game: camera scenes in the middle of a match, states that hang, and testing one moment in seconds.
- Guide 10 has a new part on short scenes: one shared cooldown, a clear view for the camera, and a match clock that stands still for everybody.
- Seven new rows in our mistakes, and new traps for UI that vanishes with a new body, generated hair and crowds.

## 2.4.0 (December 26, 2026)
A sixth GUI preset, Neon Arena: one anime sports GUI for volleyball, soccer, basketball, tennis, football and baseball, choose the sport and the whole GUI changes with it.
- Eleven screens, from the lobby over the match HUD to the best player. A sport is one entry in `Demo.luau`, a new one needs no new code.
- 18 poses and six balls that fit together in any mix, so every move of every sport has its own card.
- Spins show the chance of every single name, and hide what is sold where the rules of a country don't allow it.
- `play.mjs` waits for fonts before each picture and shows lists where they are scrolled to.
- Two new lessons in `12-MISTAKES.md`.

## 2.3.0 (December 26, 2026)
A fifth GUI preset, Tip Off: a whole sports game with anime energy, from the loading screen over the match HUD to the vote for the next match.
- Match HUD with shot meter, shot clock, sparks, stamina, aura, cooldowns and thumb buttons for phones, all called with one line each.
- Spins with open chances and a free pick, a shop that shows the thing before you pay, a locker with an emote wheel, a result board with an MVP.
- Buttons that a real game has not connected yet say so, they never pretend to give something.
- `play.mjs` plays the older presets too, knows sliders and gradients, and can put a picture of a world behind the HUD with `WORLD=Street.png`.
- Three new lessons about menus in `12-MISTAKES.md`.

## 2.2.0 (December 26, 2026)
You never have to type a skill name again: write what you want in normal words, and your AI picks the right skill by itself.
- `AGENTS.md` has a list from wishes to skills, and says which skills the AI uses without being asked, for example a cheat check after money code.
- In Claude Code, Codex, Gemini CLI and Antigravity a script on your PC reads each message and names the skill that fits, in English and Polish, with typing mistakes too. New command `pick` does the same by hand.
- The example prompts are normal wishes now.
- After `gamekit update`, Codex asks once more for your yes: type `/hooks`.

## 2.1.0 (December 26, 2026)
A fourth GUI preset, Pixel Keep: a pixel art hero battler with ten screens, nine own heroes, a boss, and a team that fights behind the HUD. New too: `gui-styles/preview/play.mjs` plays a whole GUI without Studio, clicks every button and names the line of each error.

## 2.0.1 (December 26, 2026)
First test on a real Windows PC: signs look right in every console, and `doctor` notices tools that are there but don't run in this folder. New files of your game no longer get the cat header of the kit.

## 2.0.0 (December 26, 2026)
NekoKit is a small game studio now: it shows a sign that proves it is on, checks its own rules by script, and greets you as a friend.
- **Sign:** `gamekit on` tests rules, skills, roles, guides and checks, and shows a code made from today's date and your files.
- **Checks that run by themselves** in Claude Code, Codex, Gemini CLI, Cursor and Antigravity, and at every git commit for all others. The rules an AI must always read are half as long, for small models and small plans.
- **Studio:** 14 roles, three depths for every job, new guides 40 to 46 on the studio, deep analysis, ready systems, sound, level design, the checks and playing together.
- **Fifteen ready systems:** quests, daily gift, loot, bag, trade, waves, rounds, upgrades, enemy brain and more, with tests.
- **Easy start:** `INSTALL.cmd` shows every step with a cat, `NekoKit.cmd` opens a menu, and your AI says hello and asks what you want to make or renovate.
- **New commands:** `on`, `check`, `update`, `backup`, `system`, `economy`, `find`, `menu`. `add` makes a safety copy first.
- Four new thumbnails in the showcase, rendered from our own models by script.
- Nine more repositories, 3D thumbnails by script, lessons from our own ads and Shorts, and the new avatar joints.

## 1.11.2 (December 25, 2026)
Every GUI preset shows its screens now: a cover in the list and on the front page, and one Studio picture per screen on its own page.

## 1.11.1 (December 25, 2026)
Night Harbor and Sunny Patch were played through in Studio with their pictures, and the previews show them as they really look. In Sunny Patch only upgrades you can afford have a light now, and it is softer. The bar in the index follows the tab you open.

## 1.11.0 (December 25, 2026)
A third GUI preset: Sunny Patch, black glass windows over a bright garden, comic letters and an upgrade tree of hexagons you can drag. Seven screens (HUD with a day bar, exclusive shop, upgrades, rebirth, index with tabs and milestones, clans, item shop), 61 icons, fruits, gnomes and pets. One call sets the money and every price, the red dot and the rebirth bar follow. The preview tool draws gradients on pictures now.

## 1.10.0 (December 25, 2026)
A second GUI preset: Night Harbor, dark glass windows with fish in the header, bright offers and a winter event. Six screens (HUD with quests and slots, daily login, event pass, exclusive store, luck machine, enchant store with index), 62 icons and pets, decorations and light. Rewards count down and unlock the next card, claimed coins fly to the counter. The preview tool draws every preset now, and tabs that jump inside a shop land right on every screen size.

## 1.9.0 (December 25, 2026)
GUI presets: `gamekit gui` lists them and puts one into your game. In Studio a preset is now one folder that you drop into ReplicatedStorage and press Play. `Screens.edit()` puts the screens into StarterGui to change them by hand.

## 1.8.0 (December 25, 2026)
The first ready GUI style: Jelly Pop, with HUD, shop, collection book, sell, settings, backpack, free gift and side panels, 55 icons and phone sizes. New folder `gui-styles/`, new guide 39 on rebuilding a look from screenshots, and a tool that draws Luau screens as pictures without Studio. The style has real shadows, a full set of TweenService moves, signs and arrows for the world, and was clicked through in Studio.

## 1.7.0 (December 24, 2026)
Long rounds can go on after a server restart. New guide 38: one record per crew, a lock against two servers, moving everybody, and the traps. Menu sizes on small laptops, guides that don't compete, three more rows in our mistakes.

## 1.6.1 (December 24, 2026)
More lessons from the live game: a short first day, and pop-ups you can click in first person. New `tools/client/Mouse.luau`. Engine sound in layers, touch areas, help that ends too early, six more rows in our mistakes.

## 1.6.0 (December 24, 2026)
Lessons from a live game: faster loading, vehicles that stay calm at low frame rates, and the first ten minutes. New guide 37 on where new players leave, what to fix first and how to update. Loading, vehicles, testing and Shorts rewritten after real players, 13 new rows in our mistakes. Rules marked KIT in a game's docs now find their way back into the kit.

## 1.5.1 (December 24, 2026)
The front page updates itself. After every change GitHub counts the guides, skills, agents and commands again, and writes the version, the date, the news and new entries into it (`tools/readme.py`).

## 1.5.0 (December 24, 2026)
Works with every AI, not only Codex. Rules, skills and helper agents exist once, and `new`, `add` and the new command `gamekit ai` write them in the form Claude Code, Codex, Cursor, Gemini CLI, Antigravity, GitHub Copilot, OpenCode, Windsurf and Cline read. New guide 36, prompts that work everywhere, and a Windows installer that asks which AI you use.

## 1.4.0 (December 24, 2026)
New name: Roblox Prepkit is now **NekoKit**, at github.com/zielonyxiom/NekoKit. New look: an indigo Japanese shop curtain, a lucky cat in ASCII and a small cat for each chapter. The command is still called `gamekit`, so games made with an older version keep working. The cat is our trademark now: at the top of scripts and settings, at the end of guides, and in what the tools print.

## 1.3.0 (December 24, 2026)
Studio method: one-page brief, first playable, keep, cut, gates and balance, adapted from Claude Code Game Studios by Donchitos (MIT). Its 69 genre sheets with a key for Roblox. Four new skills (prototype, cut, gate, balance) and `gamekit keep`.

## 1.2.1 (December 24, 2026)
A real example for every kind of work: trailer and Short with moving previews, thumbnails and the art pack behind them, creatures, worlds, menus, icons and badges. The guides show them too.

## 1.2.0 (December 24, 2026)
Showcase of what we made. New guide for rare items, `gamekit swirl`, `Aura.luau`, and a second example axe with a swirl finish.

## 1.1.0 (December 24, 2026)
Deeper, and for every style of game.
- Ten new guides: BlockForge from the inside, style lab with 14 looks, genre recipes, color and gradients, security, ads, deep research, thumbnails and art packs, trailers and Shorts, second brain with Obsidian.
- Seven new skills: deep research, style lab, thumbnail pack, video, security review, ads, second brain.
- `gamekit`: `gradient`, `contrast`, `pack`, `video`, `brain`.
- `brain/`: an empty Obsidian vault to copy. `tools/client/Film.luau`: camera moves for trailers.
- 8 more palettes, 9 gradients, 5 light setups. New prompts, 6 more checked repositories.
- Lessons from a real launch: players lost in the lobby, a step nobody understood, leaderboards that missed people.
- New page with everything in it described. Cats in our scripts.

## 1.0.1 (December 23, 2026)
New page design: banner for light and dark, pictures made with the kit's own model tool, shorter README.

## 1.0.0 (December 23, 2026)
First version: 24 guides, 20 skills, 10 agents, starter game, picture, sound, model and Studio tools, Windows installer, list of checked repositories.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
