# 30 · Deep research: find, judge and test game ideas

`20-MARKET-RESEARCH.md` is the weekly hour. This page is for the big question: **what should we build, and how do we find out before it costs us two months?**

## The six steps
**Question → Collect → Take apart → Invent → Test cheaply → Decide.** Most people collect for days and never test. Give each step a time: 30 min, 3 h, 3 h, 1 h, 2 to 5 days, 30 min.

## 1. A question that can be answered
Bad: "what is trending?" Good: "Which co-op games younger than 90 days hold more than 2,000 players on weekdays, and what do they share?"
Write down first: hours per week, what you do well, device, age group, what you never want to make, and what you believe now. Later you check whether you were wrong.

## 2. Collect: where ideas are
| Source | Look for | Trap |
|---|---|---|
| Roblox charts, all sorts, several days | new names, not the giants | one hour of ads looks like success |
| Trackers (page 20) | curve over weeks, date of birth, update dates | copied numbers without a date |
| "Players also like" | neighbors, holes between genres | |
| Bad comments and ideas in the game's group | "I wish", "why can't I", "boring after" | loud people are not all people |
| Shorts and TikTok, last 14 days, sorted by views | which **moment** is filmed | the edit is funny, the game isn't |
| Steam: small successes, demos, "most wished" | mechanics that Roblox doesn't have yet | too complex for a phone |
| Browser and jam games (itch.io, Ludum Dare) | one odd idea, finished in 48 h | odd is not the same as fun |
| Old arcade, console and board games | rules that work without graphics | |
| Schoolyard, toys, crafts, jobs, sports | things children already do | |
| Your own play tests | what people do that you didn't plan | the best source, and nobody uses it |

**Ask young players** (with their parents): "Show me what you play and what annoys you", never "would you play my game?". People are polite about ideas.

Every note: what, link, date, number, one sentence why it matters. **Mark guesses as guesses.**

### Mining comments
Take 100 to 200 comments of three games. Sort into: want more, stopped because, confused by, paid for, played with. Count. The fattest group in "stopped because" across all three is your opening.

### Reading a curve
| Shape | Means |
|---|---|
| Spike, then half within a week | joke, meme or ads. Only if you can ship in days |
| Stairs, each step at an update | content game. You must deliver for months |
| Slow climb over 6 weeks | the loop works, friends bring friends. Study this one |
| Flat for a year | loyal genre, hard to enter, but the genre pays |
| Rises only at weekends | needs friends online at the same time |

**Timing**: if five copies exist, you are third in line. If it takes you 8 weeks, the trend must be a genre and not a joke.

## 3. Take apart
For three hits, one flop and one strange small game (`roblox-game-teardown`): one sentence · verb · first minute by seconds · what repeats · what changes from hour 1 to hour 5 · why friends · what is filmed · where it annoys. Then one table with all five. **What do the hits share that the flop lacks?**
Always study a flop. Hits alone tell you what everybody does, also the ones who failed.

## 4. Invent
Make 20 bad ideas in an hour. Quantity first, judging later. Tools:
- **Cross**: a verb from A, a place from B, a rule from C. Roll dice.
- **Turn round**: hunter becomes prey, build becomes destroy, collect becomes give away, player becomes the boss.
- **Take away**: a shooter without aiming, a tycoon without buttons, an obby without jumping.
- **Limit**: one room, one button, 60 seconds, no text.
- **Together**: what can two people do that one can't?
- **Fix the annoyance** from the comments, and make the fix the whole game.
- **Moment first**: draw the 5 second clip people would send to a friend. Build backwards.

Write each as: *You [verb] as [who] in [where], but [problem], and with friends [what changes].*
Throw away everything where the "but" is missing.

### Score
Use the table in page 04. Two people score alone, then compare. Differences are the interesting part. Then three hard questions:
1. Which **existing** game would a player close to play this?
2. Why are they still there on day 7? One concrete thing.
3. What is the hardest part, and can we try it this week?

## 5. Test cheaply, in this order
| Test | Time | Do | Good sign | Stop sign |
|---|---|---|---|---|
| Sentence | 10 min | tell it to 5 players, no picture | they ask or add ideas | "cool" and silence |
| Picture | 2 h | 3 thumbnails for 3 ideas next to 9 real ones, "which one do you click?" | yours is picked by a third or more | nobody can say what you do in it |
| Grey box | 2 to 3 days | only the verb, blocks, no menu, no reward | they go on after you say stop | they ask what the goal is |
| Friends | 1 evening | 3 or 4 people, you only watch | noise, laughing, own rules | each plays alone |
| Slice | 1 week | 10 minutes with the final look | somebody asks when they can play again | needs you to explain |
| Small public test | 3 to 5 days | private link, Experience Beta or a small ad for longer plays | minute 3 and next day hold | most leave in the first minute twice in a row |

Rules: write the stop sign down **before** the test. Say nothing during the test. Watch hands and face, not answers. Never advertise a game that doesn't exist to collect clicks: show the pictures to people instead.

## 6. Decide
One page in `docs/research/YYYY-MM-DD-idea.md`:
```
Question            What we wanted to know
Answer              one sentence
Because             3 facts with link and date
Against             the best reason not to do it
Idea                You ... as ... in ..., but ..., and with friends ...
What is ours        the part nobody else has
Tests done          what we saw, not what we hoped
First week          the riskiest part
We stop when        date + sign
Sure?               low / medium / high, and what would change it
```
An honest "no" after four days is a good result.

## Signals to plan for
Roblox's Recommended For You looks most at: play from the page, leaving in the first 60 seconds and before minute 3, days played (day 1, days 2 to 7, days 8 to 28) and playtime per player. Also: playing with friends on purpose, and spending. ([docs](https://create.roblox.com/docs/discovery))
So each idea needs an answer to: what do they see in second 10, minute 3, tomorrow, next week, and with a friend?

## Give the job to a research model
ChatGPT, Gemini and others have a deep research mode. It reads much, and it believes what it reads.
> You research the Roblox market for a two-person team. Question: [...]. Today is [date].
> Use sources from the last 60 days for player numbers, Roblox's own docs for rules. For every number give link, date and how it was measured.
> Find: 10 games younger than 120 days that still have 40% or more of their best week, what they share, what players complain about, and 3 holes nobody fills. Include 3 games that failed with the same idea and why.
> Separate **facts**, **what people say**, and **your guess**. List what you could not find. Don't fill holes with estimates.
> End with a table: game, link, born, players now with date and hour, verb, first minute, complaint.

Then a second model or a new chat gets the result: *"Try to prove this wrong. Open the links. Which numbers are not in the source? Which conclusion doesn't follow?"* Open the five most important links yourself.

Use the skill `roblox-deep-research` with the `researcher` agent. For big questions split by source, not by topic: one reads charts, one comments, one videos, then one writes.

## Idea bank
Keep `docs/research/ideas.md`: sentence, date, where from, score, killed because. Look again every two months. Good ideas come back when a new Roblox feature makes them possible, so read the release notes with the bank open.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
