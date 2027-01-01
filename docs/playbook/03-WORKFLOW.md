# 03 · Workflow: from idea to live game

## 1. The way a game is made
| Step | Result | Gate before the next step |
|---|---|---|
| 1 Concept | `docs/GDD.md`: one sentence, verb, loop, first 60 seconds, what is **not** in it | Owner says yes |
| 2 References | `docs/references/`: 5 to 20 pictures or video frames, each with one line "we take this from it" | Owner agrees on the look |
| 3 Dials | `docs/DESIGN.md` filled in from `00-ADAPT-TO-THIS-GAME.md` | - |
| 4 Style test | One small finished scene and two or three hero models | Owner says yes. **Don't mass-produce before this** |
| 5 Slice | Spawn, main verb, reward, one upgrade, saved. Ugly is allowed, broken is not | Owner has played it and wants to go on |
| 6 Content | One element at a time, finished and polished, then the next | Each one passes "Done means" |
| 7 Full test | `13-TESTING.md`, two passes | No open bug that loses progress or money |
| 8 Release | `15-LAUNCH-ADS-MARKETING.md` | Owner publishes |

Two of our projects were thrown away because step 1 and 2 were rushed: one looked wrong, one was too complicated. A page of
text and ten pictures would have shown that on day one.

Shorter way for a first or small game, and rules for changes, cuts and gates: `35-STUDIO-METHOD.md`.

## 2. Plan it as the player
Write the first ten minutes as a player's diary before building: "I spawn. I see ... I think ... I press ... I get ...".
Each line where the player thinks "what now?" is a bug in the design. Do it again for minute 30 and for day 2.

## 3. Show the agent the game (owner and agent)
An agent that doesn't look at the game builds blind. Use all of these:

| Way | How |
|---|---|
| Let it look by itself | Studio MCP connected: "take a screenshot of the shop from the player's eyes" |
| Paste a screenshot | Paste or drag the picture into the message. In a terminal the path of the file works too: "look at shot.png, what is wrong here?" |
| Show motion | Record 5 to 20 seconds (Win + Alt + R), then `gamekit frames clip.mp4`. The agent gets one numbered sheet with times |
| Show many pictures | `gamekit board folder/`. Then talk about "picture 7" |
| Show a reference game | Screenshots or a recording of your own play. Say **what** you like: the light, the menu, the speed |
| Show an error | Copy the red lines from Output, plus what you did just before |

Good feedback from the owner has three parts: **where** (picture or place), **what is wrong**, **what it should be like**.
Agent: if one part is missing, take the most likely reading, do it, and say which reading you took.

**Show early, show large.** Most owners judge on a phone. Send one picture per screen in full size, not eight in a collage, also of unfinished things (say what is missing). Fresh ones after each change.
Short messages come one after another: start with the first, collect the rest, don't wait for a finished list.

Before and after: for every visual change keep two pictures from the same camera. Compare them side by side.

## 4. Use references well
1. Collect: your own screenshots, top games in the genre, films, photos, art. Note the source.
2. Take apart, in words: shapes, sizes against the player, palette (`gamekit palette`), light, spacing, number of things on screen, timing.
3. Write "we take" and "we don't take".
4. Build your own version.
5. Compare side by side with the reference at the same size. List five differences. Fix the ones that matter.

For video: go through it frame by frame around the moment that feels good. How many frames until the hit? What moves, what
flashes, what sounds? That list is your spec.

## 5. Separate agents, separate models
One long chat that does everything gets forgetful. Split by **job**, not by habit.

- Ten roles are ready in `.agents/agents/`. Ask for them: "use the modeler agent for the three tools and the
  ui_engineer agent for the shop, wait for both, then review".
- Use a strong model with high effort for architecture, data, security and hard bugs. Use a fast one for searches, lists,
  renames and first drafts. The files name no models, because names change. Most tools let you
  pin one per role, their docs say how. Different tools and AIs together: `36-ANY-AI.md`.
- A second pair of eyes is worth more than a second pair of hands: let `reviewer` read what `scripter` wrote.
- Parallel only when the files don't overlap. Studio is one shared room: one agent plays, builds or captures at a time.
- Several chats, one Studio: one writes "free" when its test is ended, the place is in Edit and nothing is half done. With it the list of changed scripts and their checksums. The next one compares them before it writes. What can be built outside of Studio is built outside, so the turn is short.
- Every handoff carries: goal, files it may write, files to read, how to prove it, what is already ruled out.
- 3D models too: one script or file per model, one folder per model, so each can be redone alone.

## 6. A task's life
`docs/BOARD.md`: todo, doing (files claimed), review, done (with one sentence how to see it).

Handoff note:
```
done: what          files: paths
test: one sentence that shows it working
left: known gaps    not tested: ...
```

## 7. A session's life
Start: read `docs/STATE.md`, the newest rows of `docs/MISTAKES.md`, `docs/DECISIONS.md`, the board. Check that Studio is open
on the right place and whether somebody is playing.
End: `docs/STATE.md` says what works, what is broken, what is next. Work is committed or saved. Studio is left in Edit, camera
and lighting as they were, tools removed.

## 8. Project docs (make them, keep them short)
| File | Holds | Changes |
|---|---|---|
| `docs/GDD.md` | what the game is | rarely |
| `docs/DESIGN.md` | dials, colors, fonts, sizes, look | when the look changes |
| `docs/STATE.md` | what works now, what is next, where things live | every session |
| `docs/DECISIONS.md` | what was decided, when, by whom | every decision |
| `docs/MISTAKES.md` | what went wrong and the rule from it | every mistake |
| `docs/BOARD.md` | who does what | every task |
| `docs/PRODUCTS.md` | shop items, prices, ids, tested or not | every product |
| `docs/QA.md` | bugs and test runs | every test |
| `docs/systems/<Name>.md` | how one system works | with its code |
| `docs/references/` | pictures and what we take from them | while designing |

A doc nobody reads is waste. One page each. If code and doc disagree, find out which is right and fix the other at once.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
