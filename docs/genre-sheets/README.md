# 69 genre sheets, and how to read them for Roblox

The sheets, `chipsets.yaml`, `mashups.md`, `sources.md` and `art-direction.md` are from
[Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) by Donchitos, MIT license (`LICENSE.txt`), unchanged,
commit `abc0de7` (November 9, 2026). Only this page is ours. The method around them: `docs/playbook/35-STUDIO-METHOD.md`.

## Use one
1. Search `chipsets.yaml` for the genre. Read `sheets/<name>.md`. **Only the sheets that fit**, one or two, never all.
2. Two genres in one game: also `mashups.md`. It says which genre leads which system.
3. Take **Card defaults** and **Feel** as a list of what players of this genre expect. Take **Choices** as questions for the owner.
4. Then change something on purpose. The defaults alone are a clone. Twists: `docs/playbook/26-GENRE-RECIPES.md`.

These lines are the author's reading of good games, not measurements. The sheets say so themselves.

## They were written for small browser games. On Roblox:
| The sheet says | On Roblox |
|---|---|
| "needs a server: not built yet" (co-op, leaderboards, daily runs) | You have servers. Build it, server decides: `docs/playbook/11-CODE-DATA-SECURITY.md` |
| "bots in the empty seats" | Real players. Plan for one player, a full server, and somebody leaving in the middle |
| "not built yet" (paid boosts, ads) | Possible, with Roblox's rules: `docs/playbook/14-MONETIZATION.md` |
| "touch: not tested yet" | Phones first: `docs/playbook/08-UI.md` |
| camera `static`, `topdown`, `strategy` | Scriptable camera: the whole board, from above, or free to pan and zoom. Try it on a phone early |
| camera `follow2d` | Scriptable camera from the side. Keep the character on one plane |
| camera `chase` | behind the vehicle, `docs/playbook/10-GAME-FEEL.md` |
| camera `orbit` | Roblox's normal camera |
| camera `first` | `CameraMode = LockFirstPerson`, or your own camera with arms |
| a key for each action | a key, a gamepad button and a thumb button for each. More than four thumb buttons are too many |
| "a loss restarts the level" | Only for that player. Others are still playing |
| pause, slow motion, hit stop for the whole game | Impossible with others on the server. Freeze only the animation and camera of the one who hit |
| "one-shot", "grow it", "change it after play" | first playable, later version, small change after a test |
| `starter`, `config.js` | `src/shared/Config`, and `docs/playbook/10-GAME-FEEL.md` for hits |
| Zombies, blood, gambling, scary themes | Check the age rating questions before you build it |

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
