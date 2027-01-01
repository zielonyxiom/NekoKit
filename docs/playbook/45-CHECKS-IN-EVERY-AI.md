# 45 · Checks that run by themselves

A rule in a text works as long as the model remembers it. A small model or a long chat forgets. So the kit lets **scripts** check what scripts can check, and keeps the text short.

## The sign
```text
(=^.^=) NekoKit 2.26.0 is ON - 37 skills, team of 14 - sign 7F3A
```
The first answer of your AI starts with it. The four characters at the end come from today's date and all kit files in this game. Get them yourself:
```console
python tools/gamekit/run.py on
```
Same sign: it was really checked, today, with your files. Another sign or none: ask "run the NekoKit check". `(=x.x=)` means something is missing, and it says what.

`on` tests: rules, skills, roles and guides are there and can be read, your AI's own files are right, the code check finds two mistakes that we hide in a test, the self-checks answer, and **when an AI really started them last**.
It can't test whether a model follows a rule about taste, or whether Studio is connected. Your AI looks at Studio itself.

## What is checked
![gamekit check finds three mistakes in a new file: a loop that freezes the game, saving without pcall, LocalPlayer on the server](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/check.webp)

| When | What | What happens |
|---|---|---|
| Session starts | the kit | sign and short rules, also after a long chat was shortened |
| You write a message | which skill fits your words. Works for English and Polish, with typing mistakes too | the AI gets the name of the skill, once per chat. Your words stay on your PC |
| Code file changed | Luau traps, endless loops, old Roblox names (`wait`, `BodyVelocity`, `FindPartOnRay`), saving and web calls without any `pcall`, client scripts that ask for server-only places, `LocalPlayer` on the server, `loadstring`, foreign code by number, keys in files. In the starter structure also network messages outside of `Net` | goes back to the AI with file and line |
| Code sent into Studio | the same traps | goes back to the AI |
| First time saving, purchases, network or screens are touched | | one sentence with the most important rule |
| AI wants to stop | all of it again, loved numbers from `docs/BRIEF.md`, STATE page, one review for money and saving | it has to go on. After two tries it stops and tells you |
| Commit | all of it for the files in it | git refuses |

Only **new** mistakes count. What was in your old game before is not blamed on today's work. Everything fine means: no words, no cost.

## Which AI can be forced, and which only asked
From the tools' docs in December 2026. These things change often.

| Tool | Start | After an edit | Before the end | What you must do |
|---|---|---|---|---|
| Claude Code | by itself | by itself | by itself | trust the folder |
| Codex | by itself | by itself | by itself | trust the project, then type `/hooks` and approve them. Again after an update of the kit |
| Gemini CLI | by itself | by itself | by itself | trust the folder |
| Cursor | by itself | by itself | by itself, as a new message | nothing, but look at the Hooks page in its settings |
| Antigravity | by itself | at the end | by itself | look at its hooks page |
| Copilot, OpenCode, Windsurf, Cline | asked | asked | asked | nothing. They follow `AGENTS.md`, and git checks at the commit |
| Chat in the browser | no | no | no | paste the code into a tool above, or run `check` yourself |

**What we have really tested:** the scripts themselves with the messages each tool sends, on Linux. We also gave a new game to a small model (Claude Haiku): it showed the right sign, said hello, and built a daily gift from the ready parts with a clean check. We have not watched the self-checks inside all of these programs. `gamekit on` tells you if yours has started them.
"Forced" means: the mistake comes back to the AI. A model can still repair it badly. For taste and fun nothing can be forced.

## By hand, any time
```console
python tools/gamekit/run.py check           files changed since the last commit
python tools/gamekit/run.py check --all     everything
```

## Small plan, small model
The checks run on your PC and cost nothing from your plan. Only what they **say** is read by the AI, usually under 100 words.
| Level | |
|---|---|
| `full` | the usual one |
| `light` | mistakes only. No extra turn for STATE and review |
| `off` | nothing |

`python tools/gamekit/run.py on --checks light`

A game that lives only in Studio has no files to read. Then the code is checked on its way into Studio, if your tool shows it to the script. For real safety use Rojo (guide 16).

## Is this safe?
You let a script run by itself, so you should know what it does: `tools/gamekit/hook.py` reads the files of this game and writes `.nekokit/session.json`. It starts git to see what changed. It sends nothing to the internet. A fault in it never stops your AI.
Your own settings for these tools stay. A copy from before is in `.nekokit/before`. To take the checks out, delete the entries with `tools/gamekit/hook.py` in them, or use `off`.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
