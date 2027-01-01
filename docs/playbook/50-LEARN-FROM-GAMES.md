# 50 · Learn from other games (reverse engineering)

A good game shows you all its answers, you only have to measure them. This page turns an evening with somebody else's game into numbers and rules for **yours**.

## 1. What is fair
| Fine | Not fine |
|---|---|
| play, watch videos, read the store page, comments, public numbers | tools that copy a place or read its scripts |
| measure times, prices, sizes, colors | use its models, icons, music, map, names, texts |
| build the same **idea** with your own look and a change of your own | the same game with other colors |

You only need what every player sees. Found a leaked copy of a game? Leave it: it is stolen, and often has strange code inside.

## 2. One evening, four recordings
Use a fresh account or a game you never played. You see the first minute only once.

| Recording | How | For |
|---|---|---|
| **First 10 minutes** | don't cut, don't pause, sound on | first minute, tutorial, waiting times |
| **Shop tour** | open each window, scroll slowly to the end | prices, offers, screens |
| **One thing, close** | stand still, do the best moment five times | motion, sound, feel |
| **Walk** | from one end of the map to the other | sizes, places, what pulls you on |

Then `gamekit study clip.mp4`, or tell your AI: "study this recording". It makes one sheet of the seconds that decide (0, 1, 2, 3, 5, 8, 12, 20, 30, 60 ...), finds cuts, and counts how often something new sounds. An edited video tells you nothing about waiting times, and the tool says so.

## 3. Seven questions, from the outside to the inside
1. **Sentence.** You do what, where, and what is the problem?
2. **Loop.** Write each step with its seconds: walk 6, shoot 2, film 3, walk back 8. Where is the fun, where is only walking?
3. **First minute.** First thing you may press, first reward, first money spent, first "wow".
4. **Money.** Section 4.
5. **Screens.** How many things are on it at rest? What is biggest? What opens by itself?
6. **Return.** What is waiting tomorrow? What did I see that I can't have yet?
7. **Others.** What do I do with a stranger? What makes me look at another player?

Write **seen**, **measured** or **guess** behind each line. A guess that sounds sure is the most expensive mistake here.

## 4. Money, read backwards
**Income.** Cut the counter out of the recording:
```console
gamekit.cmd study clip.mp4 --zone 0,0.85,0.22,0.15
```
The zone is left, top, width, height as shares of the picture. You get a column of the counter with times. Two readings and the seconds between them are the income.

**Prices.** Write them down in the order you can buy them, and the minute when you could:
```console
gamekit.cmd study --prices 10,25,60,150,375 --minutes 0,1,3,7,15
```
It says: each costs 2.47 times the one before, the waits double, and what the next three would cost.

| You find | It usually means |
|---|---|
| x1.1 to x1.3 | many small steps, one thing bought again and again |
| x2 to x4 | new tools or zones, each one is an event |
| one jump of x8 or more | a wall. Look what they sell or explain right there |
| waits grow evenly | planned |
| waits jump | not planned, or the place where people pay |

These ranges are our experience, not a law.

**Chances.** Paid random things must show their odds, so read them. For others count: after 60 tries without one, it is probably rarer than 1 in 20 (divide 3 by your tries). Ten tries say nothing.

Now put **your own** prices into `gamekit economy` and aim at their waiting times, not at their prices.

## 5. Sizes, without opening the game
- A normal character walks **16 studs per second**. Seconds of walking times 16 is the distance. Is the speed changed? Compare with a stretch you know.
- A classic character is about 5 studs tall. Put a screenshot beside it: a door of 1.5 characters is 7 to 8 studs.
- Time from spawn to the first fun thing. Good games stay under ten seconds.
- Stop at any place, turn once around: how many things want to be looked at? One to three is calm.

## 6. Motion and feel
Stand still, record the moment, then measure only its place:
```console
gamekit.cmd study clip.mp4 --start 3.5 --end 6.5 --zone 0.3,0.2,0.4,0.6
gamekit.cmd frames clip.mp4 --start 4 --end 4.6 --count 16
```
The first one says when it starts to move and for how long, the second one shows it picture by picture. Write it as a recipe:
```text
press   0.00  button shrinks to 92%
hit     0.08  white flash, 2 pictures. Sound: short, low
pop     0.10  target 120%, back in 0.25
number  0.12  flies up 3 studs, fades after 0.6
camera  0.10  shakes 0.15
```
Then build your own with other shapes and sounds. `10-GAME-FEEL.md` has starting numbers.

## 7. Look
- **Colors:** `gamekit palette` on five screenshots. Write down the color of grass, shade, sky, main button.
- **Light:** how dark is the shade compared with the sunny side? Are shadows soft or sharp? That decides the look more than any texture.
- **Shape:** black lines or none, round or sharp, how many parts on a prop.
- **Order:** hide the HUD in your mind. What do you see first? Why: size, color, light or movement?

Compare with your game side by side, same size, same angle. More: `05-ART-DIRECTION.md`, skill `roblox-references`.

## 8. How did it grow?
Today's version has a hundred updates in it. You will build **version one**, so look for that:
- the oldest videos of the game, sorted by date
- its badges: the first ones belong to the first version
- the update texts: what came first, what came back, what disappeared

Ask of each part: did it make the game big, or was it added **because** it was big? Trading, clans and a big shop are nearly always the second.

## 9. Why does it work?
For each thing you want to take, finish this sentence: *It works because ...* Then look for a game that has it too and failed. Found one? Then your "because" is wrong.

| Take | Turn round | Leave |
|---|---|---|
| the reason, the pace, the clear order of screens | the verb, the place, who you are, what it costs | its look, names, creatures, jokes |

**The test:** show both games to somebody for five seconds. If they say "the same", change the verb or the place, not the colors.

## 10. The page you end with
`docs/research/<game>-<date>.md`, one page:
```text
In one sentence
Loop              step and seconds
First minute      0 / 5 / 20 / 60
Money             rule, waits, walls             seen, measured, guess
Best moment       recipe with times
It works because
It annoys         from comments and from me
We take           3 reasons, not 3 things
We change         1 big thing
We try this week  1 test, and when we stop
```

**Say to your AI:** "Here is a recording of a game I like. Take it apart, measure the waiting times, and tell me three things my game can learn from it without being a copy."
Then ask: "Which of these are measured and which did you guess?"

More about finding games worth studying: `20-MARKET-RESEARCH.md`. Inventing your own: `30-DEEP-RESEARCH.md`.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
