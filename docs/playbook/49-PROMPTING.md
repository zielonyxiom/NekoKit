# 49 · Writing good prompts

What you don't say, the AI guesses. Ten seconds more writing saves whole rounds.
Ready sentences: guide 19. This page explains how to write your own. It comes from 360 real messages of one game build.

![A weak prompt and a strong one](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/prompt.webp)

## 1. Five parts
| Part | Ask yourself | Example |
|---|---|---|
| **Where** | which screen, place, device, moment? | "Shop window, on a phone, when the bag is full" |
| **Now** | what do I see that is wrong? | "the price lies on the picture" + screenshot |
| **Wanted** | what should it look like or do? | "price below the picture, like on the tool cards" |
| **Keep** | what must not change? | "colors and card size stay" |
| **Done when** | how do we both see it is finished? | "picture of the running game at 844 x 390" |

Small fix: where + wanted is enough. New system: all five. Don't know "wanted"? Write "show me two ways, don't build yet".

## 2. Words that cost rounds
Each of these sounds clear and can mean ten things.

| You write | The AI may build | Write instead |
|---|---|---|
| "make it better" | a new design | the one thing that bothers you: too small, too dark, too slow |
| "fix" + picture | the wrong fault in the picture | mark the spot, add five words |
| "more premium", "no slop" | more glow and more stuff | "fewer things, thinner line, like this picture" |
| "match the style" | a box around it | "same font, line and button as the shop. Nothing behind it" |
| "add a shadow" | a dark plate | "small soft shadow on the letters" |
| "make new ones based on this" | the whole set | "only Invite and Gifts. The others stay" |
| "delete the box" | the box goes, the price stays | "only the icon and the name should be left" |
| "like game X" | everything of X | "from X we take the calm grass and the big buttons" |

The best sentence we know: **"After the change I want to see ..."**

## 3. Pictures
- One picture, one marked spot, one sentence. Three faults: number them 1, 2, 3 in the picture.
- Say what kind of picture it is: **our game, wrong** or **another game, wanted**.
- Show the reference **before** the building starts. A reference that comes later means building twice.
- For motion send a short clip and the second: "at 0:04 the arm jumps".

## 4. One message, one topic
Ten wishes in one message are fine when they are a **list**. Ten topics in one sentence are not.
```text
Shop, phone:
1. buy button bigger (must)
2. icon in the head (must)
3. a sale sign (if there is time)
Don't touch: colors, order of the cards.
```
- Small things: collect for ten minutes, send one list. Each new message in the middle of a job makes the AI turn around.
- Say **must** and **if there is time**. Else everything has the same weight.
- New idea during a fix? Start it with "Later:". It goes to the board, not into the work of today.
- You change your mind? Say so: "New decision: the pads move away from the pens. This replaces yesterday." Else both rules stay alive.

## 5. Big jobs in three messages
1. **Plan.** "Goal, people who play it, what we take from these three pictures. Ask me what you need. Plan only."
2. **Sample.** "Build one corner, one creature, one window. I say yes before you make more."
3. **Go.** "Build steps 1 to 4 of the plan. Show pictures after step 2. Stop if money or saving changes."

Decide look, twist and money in message 1. Those three are expensive to change later.

## 6. Questions that save time
- "What did you understand? Three lines." Before a big job.
- "What did you **not** test?" Better than "done?".
- "What do you need from me?" When it stands still.
- "What is the strongest reason against it?" Before you fall in love with an idea.
- "Find the cause first, don't fix yet." When a fault comes back.
- "Write that rule down so the next session knows it." A rule you said twice belongs into `docs/DECISIONS.md` or `docs/DESIGN.md`, not into the chat.

## 7. Passing on messages of testers
Paste them, and add one line: **which ones you agree with.** Testers see the fault well and the cure less well. "Lobby too big" can mean: walking is too slow.
Ask testers for: device, what I did, what happened, what I expected, picture.

## 8. For the AI: when the prompt is short
People write short. That is normal, and the work is still yours to get right.
1. Look at the picture first and say in one line what you see. Mark the spot.
2. Change only the named thing. Something else looks wrong too? Name it, leave it.
3. Two meanings, cheap to undo: take the likely one and say which. Expensive: ask **one** question, with your suggestion.
4. Vague word? Turn it into something you can measure: "too weak" becomes a 2 to 3 pixel line.
5. New wish against an old rule? Name both, ask which one counts, write the answer down.
6. Several wishes: repeat them as a list, tick them off, and don't lose the small ones.
7. Show the running game beside their picture. Say what you did not test.
8. Refused twice: stop making versions. Ask for a picture or take the thing out.
9. "Done?" three times means: you are too silent, or the step is too big.

## 9. Instructions that stay (`AGENTS.md`, skills)
- Short. Each line must change what the AI does, else delete it.
- Say what to do, and why. "Text at least 14 px, because most play on phones" works better than "NEVER small text".
- Show one good example instead of five adjectives.
- Say what "done" means and the command that proves it.
- A rule a script can check belongs into a script.
- The same mistake twice: add one rule. Not before.

**Sources:** [Claude: prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/be-clear-and-direct) (be clear, say why, give examples, limit the scope), [Codex: best practices](https://learn.chatgpt.com/guides/best-practices.md) (goal, context, constraints, done when; lasting rules into AGENTS.md). Read January 2027.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
