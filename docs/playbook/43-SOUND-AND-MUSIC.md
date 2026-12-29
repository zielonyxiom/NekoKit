# 43 · Sound and music

Half of "this feels expensive" is sound. And it is the half an AI can't judge: it can't hear. So this page splits the work: the AI plans, builds and measures, **you** listen.

## 1. What a sound is for
| Kind | Tells the player | Loudness |
|---|---|---|
| Warning | "look there, now" | highest, short |
| Own action | "it worked" | high |
| Reward | "well done" | high, rare |
| Others and enemies | "somebody is there" | by distance |
| Menu | "I heard your click" | low |
| Ambience | "this is a place" | low, always |
| Music | "this is the mood" | lowest under play, higher in menus |

Two things at once? The upper one wins. Turn the lower ones down for a moment, don't pile them up.

## 2. Build one good sound
- **Layers:** a body (low, the weight), a detail (high, the material), a tail (the room). An axe hit is a thud, a crack and a little echo.
- **Variants:** three to five for what is heard often, never the same twice in a row, speed 0.94 to 1.06.
- **Start at once:** cut silence at the front. 50 ms of nothing feels like lag.
- **Keep it loaded:** Roblox unloads a sound that nothing holds, and the next click is a quarter second late. One silent copy of each short sound stays in `SoundService`. `Sounds.luau` does that by itself since 2.13, `Sounds.missing()` names what isn't loaded. Check an old `Sound` right when it starts: `TimeLength` must be over 0.
- **Grow with success:** the fifth hit in a row a little higher. The rare drop has its own sound that is used for nothing else.
- **Length:** clicks under 0.15 s, hits under 0.6 s, rewards up to 2 s.
- **Silence is a tool.** Before the monster comes, take the birds away.

## 3. Music
- One track per mood, not per place: calm, busy, danger, win. Change over 1 to 3 s.
- Players hear it for hours. Quiet, without a strong melody at the front, 2 minutes or longer, no click where it starts again.
- Often better: one track in two layers of the same length. Add the drums when danger comes.
- Always a switch and a slider, saved. Many play with their own music.

## 4. Where sounds come from
| Source | Watch out |
|---|---|
| Creator Store, sounds by Roblox and partners | search by action: "whoosh", "thud", "coin", "ui click" |
| Made by yourself, recorded with a phone | clean it, cut it. A stick on a sofa is a fine punch |
| Free libraries | read the license of **each file**. CC0 is easy, CC BY needs the name in your credits |
| Sound generators | only if your plan allows use in a game. Keep the name of the tool and the date |
| Songs you know, from videos or other games | never |

Write source and license into `docs/systems/Sound.md` on the day you take it.
Files you upload, as read in December 2026: `.mp3`, `.ogg`, `.wav` or `.flac`, under 20 MB and 7 minutes, at most 48 kHz ([docs](https://create.roblox.com/docs/audio/assets)).

Same loudness for all of them:
```console
python tools/gamekit/run.py audio assets/sounds
```

## 5. In the engine
Roblox now recommends its audio objects for new work: `AudioPlayer` plays, `AudioEmitter` is a speaker in the world, `AudioDeviceOutput` is the player's headphones, `Wire` connects them. `Sound` and `SoundGroup` still work, and the docs call them discouraged ([docs](https://create.roblox.com/docs/audio/objects)).
An existing game stays with what it has. Mixing both makes the loudness hard to control.

One module plays everything by **name**, so nobody has ids spread over fifty scripts. It is ready: `tools/client/Sounds.luau` in the kit, `src/client/Kit/Sounds.luau` in a new game.
```luau
Sounds.play("coin")                 -- in the player's ears
Sounds.at("tree_fall", position)    -- in the world
```
What it takes care of:
- a table: name, variants, volume, group, how many at once
- groups: master, music, effects, ambience. The settings menu moves the groups
- a limit per kind: 20 coins at the same moment are one richer coin sound
- far sounds are not even started
- everything it creates ends. Loops stop when the tool is put away, the enemy dies, the player leaves

Sounds of your own action play on your client at once. The server tells the others.

## 6. Accessible
Never only by sound: a warning is also seen, at the edge of the screen or on the enemy. Many play without sound, on the bus or in class. Nothing suddenly loud: jumpscares too stay under your loudest normal sound plus a little.

## 7. Check
The AI can: list events without a sound, count how often each plays, measure loudness (`gamekit audio`, or an `AudioAnalyzer` and its `RmsLevel` in Studio), find loops that never end.
You listen, with headphones and then on a phone speaker:
- [ ] the ten most frequent actions, each twenty times. Annoying?
- [ ] warning in the middle of a fight. Heard?
- [ ] eyes closed: where is the enemy?
- [ ] five minutes of standing still. Is there a place around you?
- [ ] sound off. Can you still play?

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
