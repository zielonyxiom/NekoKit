# 44 · Level design

A level is not decoration. It is a row of questions the player answers with their feet. First the way, in grey blocks. Beauty comes after the grey version is fun (guide 09).

## 1. Measure your player
Stand in a test place, measure, write it on a wall there and into `docs/systems/Level.md`. Your numbers count, not these. This is the usual Roblox character with 16 walk speed and 7.2 jump height:

| | About | Use |
|---|---|---|
| Runs | 16 studs/s | a way of 10 s is 160 studs. Longer needs something to see or do |
| Jumps high | 7 studs | easy step 4, hard 6 |
| Jumps far | 8 to 9 studs of gap in theory | easy 4, normal 6, hard 7.5 |
| Character | 5 high, 4 wide | doors from 8 high and 6 wide, a group needs 12 |
| Camera behind the player | 10 to 15 studs | low rooms push it into the wall: ceilings from 14 |

Another speed, a vehicle or a double jump: measure again. Never build a gap by eye.

## 2. The way
- **See the goal early,** reach it late. The way bends, the landmark stays visible.
- **One landmark per area,** different in outline, not only in color. Players say "at the crane", not "north-east".
- **Pull the eye** in this order: movement, light, contrast, lines on the ground, an arrow. If you need the arrow, try the first four again.
- **Main path wide and bright, side paths narrow and curious.** Every side path pays: a chest, a view, a joke.
- **Shortcuts** that open from the far side make a place feel like home.
- **No dead way back.** After a long branch let the player drop back to the middle.

## 3. Teach without words
1. **Safe:** the new thing where nothing can happen. A moving platform over a small step.
2. **Test:** the same with a small loss.
3. **Together** with something they already know.
4. **Surprise:** the same thing used in a new way.

One new thing at a time. The first 60 seconds contain only what the player needs for the first success.

## 4. Tension
Write a number from 0 to 10 for each minute: `2 3 5 3 6 8 2 4 7 9 1`. After each peak a rest. The biggest peak at about 85%, then a short happy end.
In a rest: a view, a joke, a shop, something to collect. Players talk to each other there.

Checkpoints: after each hard piece, never before a long boring one. Losing costs under 30 seconds of repeating.

## 5. By kind
| Kind | What carries it | Measure |
|---|---|---|
| Obby | rhythm of jumps, fair edges, a clear next platform | falls per stage. One stage with twice as many as its neighbors is a wall or a fault |
| Arena | three lanes or a ring, cover every 15 to 25 studs, no spot that sees everything | where people die, and from where |
| Race | wide, narrow, fast, slow. A curve you can see early | time gap between first and last. Under 15 s feels exciting |
| Dungeon | room, choice, room. A loop instead of a tree | rooms without a decision |
| Open map | something to see from every point, every 10 to 20 s | way without anything to do |
| Tycoon plot | next button always in view | seconds from money to button |
| Lobby | one huge way into the game | seconds from spawn to play. Aim under 10 |
| Horror | short views, sounds from places you must go to, a place that is safe | how often the threat is seen, less is stronger |
| Tower defense | long path near itself, few very good spots | share of spots never used |

## 6. For groups
Rooms for the number of players **plus the camera**. Two things to do at the same time, so nobody waits. Put meeting points where paths cross. Slow players: a way to catch up, for example a lift that opens after the first one arrives.

## 7. Grey blocks
Five colors, the same everywhere: floor, climbable, danger, goal, cover. No textures, no light mood. Change it ten times a day. Keep each version in its own folder until the next one is better.

Making levels by rule (seed, rooms, checks): guide 21, part 7.

## 8. Walk it
- [ ] somebody who never saw it, without a word from you. Watch where they look, note where they stop
- [ ] backwards, and against you: jump over it, squeeze between, fall out of the world
- [ ] four people at once
- [ ] phone with thumbs on the glass
- [ ] twenty times by yourself. What is boring at the twentieth time?

Where two of five people get stuck, the level is wrong, not the people.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
