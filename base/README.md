# <Game>

One sentence: what do players do here, and why is it fun? (Your AI fills this in from `docs/GDD.md`.)

**Play:** link to the game page, once it is public

## Work on it
1. Install the tools once: `rokit install`, then `wally install`.
2. `rojo serve`, and press Connect in Studio's Rojo plugin.
3. Start your AI in this folder and say hello. It reads `AGENTS.md` and `docs/STATE.md` by itself.

## Where things are
| Folder | What |
|---|---|
| `src/server`, `src/client`, `src/shared` | the code. Services and controllers start by themselves |
| `src/shared/Config` | all numbers, prices and switches |
| `docs` | design, state, decisions, mistakes. `docs/playbook` holds the guides |
| `tests` | `lune run tests/run.luau` |
| `tools` | helpers. `python tools/gamekit/run.py check` looks for mistakes |

GitHub runs the same checks after every push (`.github/workflows/check.yml`).

Made with [NekoKit](https://github.com/zielonyxiom/NekoKit).
