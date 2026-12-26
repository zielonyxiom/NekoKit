# 19 · Prompts to paste

These work in every AI. Shorter: `$name` in Codex, `/name` in Claude Code, Cursor, Copilot and Cline. Change the words in < >.

**Is NekoKit on?**
> Run the NekoKit check and show me the sign.

**Hello**
> Hello! What can you do?

**First start, new game**
> Use the roblox-start-game skill. My game: <one sentence>. Games I like: <two or three>, because <what>. Main device: <phone or PC>. Ask me only what you really need, then write the docs.

**First start, existing game**
> Use the roblox-adopt-game skill. Look at the game that is open in Studio. Read it, play it, take screenshots. Don't change anything. Write docs/STATE.md, docs/DESIGN.md and a list of the ten biggest problems for players.

**Show the agent the game**
> Take screenshots of <place> from the player's eyes at day and night. Tell me first what you see, then what is wrong with it compared to docs/references. Don't fix yet.

**From a reference**
> Use the roblox-references skill. Here are 6 pictures. We take: <light, shapes>. We don't take: <names, characters>. Write down measures, colors and rules for our version. Then build one test scene.

**One model**
> Use the roblox-modeling skill. Make <thing>. The player holds it / walks past it / drives it. Size about <x> studs. Style as in docs/DESIGN.md. Show me a turnaround before you put it in the game.

**Model from a picture**
> Use the blockforge-model skill. The picture is in ModelKit. Build it in our style, check all sides, export, put it in Studio next to a player and show me.

**A screen**
> Use the roblox-ui skill. Make the <shop>. First a sketch as a picture, wait for my yes. Then build it, and show PC, phone and small phone.

**A system**
> Use the roblox-system skill. Add <daily reward>. Spec first, one page. Then server, then client, then test with cheats.

**Make it feel better**
> Use the roblox-game-feel skill. The <hit> feels weak. Go through wind-up, hit, sound, reaction. Change one thing at a time. The aim must not move.

**Bug**
> Use the roblox-bug-hunt skill. <what happened, where, when>. Red lines: <paste>. Find the cause first and tell me. Then fix it and look for the same mistake elsewhere.

**Think first**
> Use the roblox-deep-analysis skill. Should our game get <trading>? One page, the strongest reason against it, then your recommendation. Don't build yet.

**Ready parts**
> Which ready systems of the kit fit our game? Put in <Quests and Daily>, connect them with our saving, make the screen in our look.

**Prices**
> Write our prices as a list for gamekit economy and run it. Where does a new player wait too long? Suggest three numbers to change.

**Sound**
> Use the roblox-sound skill. Which actions in the first five minutes are silent? Make the table first, then the five most important ones.

**Level**
> Use the roblox-level-design skill. Plan <the first island> from above, then build it in grey blocks. I play it before it gets pretty.

**Small plan**
> Only this one job: <...>. File: <...>. Quick, no other changes.

**Team**
> Use separate agents: modeler for <3 models>, ui_engineer for <shop>, scripter for <saving>. No two write the same file, only one uses Studio at a time. Wait for all, then let reviewer and qa check. Give me one summary.

**Full check**
> Use the roblox-playtest skill. Full test as a new player. Write every place where I would not know what to do. Then devices, then cheats, then rejoin. List: broken, confusing, ugly, not tested.

**Polish round**
> Use the roblox-polish skill. Take the first five minutes. Find the ten things that look or feel cheapest. Show pictures. Fix the top three, show before and after.

**Release**
> Use the roblox-release skill. Are we ready? Go through the list and show proof for each point. Don't publish anything.

**Website**
> Use the game-website skill. One page for the game. Goal: press Play. Use the real screenshots in <folder>. Show me phone and PC pictures, don't put it online.

**GitHub**
> Use the github-repo skill. Put this game into a private repo. Show me the file list before the first commit.

**Learn from other repos**
> Read RobloxTools/repos/<name>. What is the one idea that helps our game most? Explain it in ten lines, then write our own small version with a test.

**Research**
> Use the roblox-game-teardown skill. <game>. What keeps players, what annoys them, what could we do better? Nothing to copy.

**What should we build?**
> Use the roblox-deep-research skill. We are <two people, 10 hours a week, good at building, bad at code>. Which <co-op> ideas could work in the next three months? Three ideas, the best reason against each, and a test I can do this week.

**A style of our own**
> Use the roblox-style-lab skill. Our game is about <verb>, it should feel <word> and <word>. Show me three really different directions. One of them must surprise me. No code yet.

**Recipe for the genre**
> Read docs/playbook/26-GENRE-RECIPES.md. Take <racing>, change two rows on purpose so nobody confuses us with other games, and write our column into docs/GDD.md.

**Colors**
> Build a palette for <night market in the rain>: five colors, meanings, one banned color. Make gradients for button, panel and the three rarest items with gamekit, and check all text contrast.

**Art pack for ChatGPT or Gemini**
> Use the roblox-thumbnail-pack skill. Make the zip from <folder>. Fill in the whole readme by looking at the pictures. Then give me the prompts to paste.

**A Short**
> Use the roblox-video skill. One Short from <these recordings>. Give me three first lines, I pick one. Then stills of each cut, then the video.

**Try to cheat our game**
> Use the roblox-security-review skill. Attack everything that gives money or items. Report first, fix nothing.

**Ads**
> Use the roblox-ads skill. Here are my campaign table and my step counts: <screenshots>. Is it the picture or the game? One next step.

**Explain BlockForge to me**
> Read docs/playbook/24-BLOCKFORGE-DEEP.md and explain in ten sentences how it works. Then build the potion stand from example 1 and change it so it fits our style.

**A rare item**
> Use the roblox-modeling skill. Make a rare <axe> for our game. Story: <a frozen lake at night>. Read guide 34. Show me six black silhouettes first, I pick one. Then swirl finish, all six sides, and an idea for the aura.

**First playable**
> Use the roblox-prototype skill. I want <a game where the rare fish only bite in a storm>. Ask me your questions once, show me the brief, then build the first minute.

**After playing**
> Use the roblox-prototype skill. Best moment: <...>. Worst: <...>. I love <...>, never change that. Change <...>.

**Finish it**
> Use the roblox-cut skill. I want to release on <date>. What do we leave out?

**Are we ready?**
> Use the roblox-gate skill. Where are we, and what is the one next step?

**Ask my notes**
> Use the second-brain skill. My vault is in <folder>. What do I already know about <lobbies>? Name the notes, then say what is missing.

**New players leave**
> New players leave early. Read docs/playbook/37-FIRST-MINUTES-AND-UPDATES.md, find the biggest loss in our numbers, and show me one fix before you build it.

**Bring lessons back**
> Which rows in docs/MISTAKES.md help every game? Bring them into my NekoKit folder <path>, following its AGENTS.md.

**End of day**
> Update STATE, DECISIONS, MISTAKES and BOARD. Then tell me in five lines: works, broken, not tested, next, what you need from me.

## Say it better
| Weak | Strong |
|---|---|
| "make it better" | "the shop looks empty and all buttons are the same size. Make the axe big, one green button" |
| "it's broken" | "after dying the shop doesn't open. PC, second round" + picture |
| "like <big game>" | "I like how in <game> every hit throws chips and the number jumps" |
| "make a map" | "a harbor, 3 minutes to walk around, 4 places, lighthouse visible from everywhere, foggy morning" |
| "fix everything" | "fix what stops a new player first. Show me the list before you start" |

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
