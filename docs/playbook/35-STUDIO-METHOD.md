# 35 · Studio method: brief, first playable, keep, cut, gate

How to get from "I want a fishing game" to something you can play, and then change it without losing what was good.
The ideas come from [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) by Donchitos (MIT). We took what fits, and rewrote it for Roblox and for every AI.
Its 69 genre sheets are in `docs/genre-sheets/`.

| Step | Skill | Result |
|---|---|---|
| Ask once, write one page, build a first playable | `roblox-prototype` | `docs/BRIEF.md` and something to play |
| Change it after a test | `roblox-prototype` | one change, accepted or undone |
| Numbers | `roblox-balance` | which values are off, against which goal |
| Finish it | `roblox-cut` | what to leave out, what to polish |
| Go to the next stage? | `roblox-gate` | pass, concerns, fail or **not assessed** |

## 1. How much process?
| | Small (start here) | Normal | Big |
|---|---|---|---|
| For | jam, first game, solo | a game you will release | a team, a game that earns money |
| Docs | BRIEF, STATE | + GDD, DESIGN, DECISIONS, MISTAKES | + one page per system |
| Test | play it, look at it | + `13-TESTING.md` before each update | + reviewer and qa agents for every system |

One important system can be stricter than the rest. **Saving and purchases are always "Big".**
More paper doesn't make a better game. Go up when something went wrong because nobody had written it down.

## 2. Ask once
- One message, at most eight questions, numbered, each with the usual answer marked. "Answer any, skip any, or say: you pick."
- Take the questions from the genre sheet's **Choices**, plus: how should it feel, how does it look, how hard, what is the goal, alone or together.
- Never ask what was already said. **No second round.** Open points take the default and are marked *(default)*.
- Vague idea ("a racing game")? First two or three pitches, one line each: what you do, how you lose, what you see, what you feel.
- "Make game X"? Ask: "An original game in that genre, or with your own twist?" Never its name, characters, art or UI.

**Who wins when two sources disagree:** what the owner doesn't want, then the owner's words, then references, then the genre sheet, then the agent's taste.

## 3. The brief
One screen, `docs/BRIEF.md`. The owner's words stay word for word at the top. Every guess is marked, so the owner sees what to correct.
Big idea with many systems: each gets one mark. **In the slice** (built for real), **stand-in** (simple, but connected), **later** (not built).
Show it, ask "Build this?", wait for the yes.

## 4. The first playable
- One short session from start to end, with a goal and a way to fail. The hook first.
- Grey boxes are fine. A figure that must scare or charm needs its shape already.
- Two or three different small versions, and keeping the best one, beats ten rounds on one weak idea.
- Three changes of direction on the same idea: stop. Ask "is this the right idea, or do we only not want to lose the work?"
- Test code stays out of the real game. When it is fun, build it again properly.

**Hand it over like this:**
```text
How to play: ...            Where: place or file
Checked: starts, no red lines, phone size, first minute, two players
Not checked: ... (why)
Not as you said: ...        Still broken: ...
Guessed: ...
Not yet played by a person.
```
The last line stays until somebody played it. A screenshot can't tell whether it is fun.
Then two questions: "What was the best moment, and the worst?" and "Go on, change direction, or drop it?"

## 5. Change without breaking what was good
1. Read the brief. Does the wish hit a **Keep** or **Avoid** line? Ask first: "This changes the dash you love. Change it, or do it another way?"
2. Did the owner change something by hand since last time? Keep it, and say that you saw it.
3. Make the change. Numbers go into Config.
4. "Too easy" or "always the same" is **not** answered by bigger numbers. Add one thing that raises the pressure or gives a new choice, then tune.
5. Look at what the change touched, play it once.
6. Show it: `Changed: from → to`, `Errors: none / ... / not checked because ...`. Then: keep it or undo it?
7. Kept: commit. So every accepted change is a point to go back to. New love goes to **Keep**, in the owner's words, with its numbers:
   `- the dash feels quick *(owner)* · pins: Movement.DashSpeed 60`

`gamekit keep` compares those numbers with `src/shared/Config`. `Movement.DashSpeed` means the key `DashSpeed` in `Movement.luau`. It says when one moved or vanished:
```console
python tools/gamekit/run.py keep
```
For a game that lives only in Studio, compare them by hand.

## 6. One feature a sitting
Say the next feature. Build it, look at what it touched, keep or undo, commit, stop. Two half features are worth less than one.

## 7. Cut
Finishing means choosing what not to build. Propose cuts in this order, each with a reason from the game itself:
1. Things the brief already rules out.
2. Things that are built and still broken: cut or polish?
3. Things not built yet that no hook, goal or first minute needs.

Never propose a **Keep** line. The owner picks, nothing is cut without that. A cut thing moves to **Not now** with its reason, so nobody asks again in a month.
**Release date?** Set a freeze at about 70% of the time: from then on only fixes and polish.
On Roblox a paid thing that people own can't simply vanish. Plan what the owners get.

## 8. Gates: may we go on?
| From → to | Must be true |
|---|---|
| Idea → build | brief accepted · three closest games known · stop sign written |
| First playable → content | a person who didn't build it played it without help · understood it within two minutes · wants to play again |
| Content → polish | playable from start to end · no bug that loses progress or money · three test sessions: new player, middle, difficulty · no place where half the testers got stuck |
| Polish → release | `13-TESTING.md` full pass · phone, two players, rejoin · purchases tested · page text is true |

Four answers: **pass**, **concerns** (go on, risk named), **fail**, **not assessed**.
- Built and not fun, or broken: fail. No matter how much is finished.
- Nobody has played it: **not assessed**. Never "pass".

## 9. "I don't know" is a good result
Before any report, list what you need: data, notes from tests, measurements. For each one: found or missing.
Missing means that part says **not assessed, no data**. Don't fill the table with guesses. "Nothing found" and "nothing there to search" are different sentences. Say which one it was.

## 10. Balance
Compare each number with its goal from the brief or GDD. No goal written down: say "no goal, not judged", don't invent one.
- **Fight**: hits and seconds to kill, for each tool against each enemy. Is one tool best at everything? Can anybody become unkillable?
- **Money**: all sources and all uses per minute. Is there an endless loop? What is never worth buying? Do prices grow with income?
- **Progress**: how long until the next good thing, at minute 5, 30 and on day 3? Any gap where nothing happens?
- **Luck**: average and unlucky time for each rare thing.
- **Roblox**: four friends together, alternative accounts, trading, and time away from the game. All of them can break an economy.

## The original
It is made for Claude Code, and its best tested part builds browser games. It has 49 agents, 75 skills and 15 scripts that start by themselves on sessions, reads, writes and commits.
- **Any AI but Claude Code:** you don't need it, this page is enough. Don't copy its `.claude` folder and expect other tools to run it.
- **Claude Code:** clone it into its **own** folder and try it there. Don't pour it over an existing game: it brings its own `CLAUDE.md`, permissions and rules, and has no Roblox engine. We searched its scripts for risky things: they check files, keep logs, and once a day ask GitHub for a newer version (`updates.check: false` turns that off). We did not read every line and did not run it, so look at them first.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
