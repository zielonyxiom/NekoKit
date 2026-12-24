---
name: roblox-prototype
description: "From an idea to a first playable, and safe changes after a test: one round of questions, one-page brief, small build, honest handover, keep or undo. Use for a new idea, a quick test of a mechanic, or when the owner says what they love or hate after playing."
---
# First playable
Page: `docs/playbook/35-STUDIO-METHOD.md` sections 2 to 6. Genre: `docs/genre-sheets/README.md`, then only the sheets that fit.

**New idea**
1. Take the owner's words exactly. Vague? Two or three pitches, one line each, in the same message as the questions.
2. One message, at most eight questions, usual answer marked. No second round.
3. Write `docs/BRIEF.md`. Mark guesses. Show it. **Stop** for the yes.
4. Build features 1 to 3: hook, goal, a way to fail. Values in Config, server decides.
5. Run it: no red lines, first minute, phone size, a second player if it is for more than one.
6. Hand over with the text block from the page. It ends "Not yet played by a person".
7. After play: best and worst moment? Go on, change direction, or drop it? Love goes to **Keep**, hate to **Avoid**.

**Change**
1. Read the brief. Hits Keep or Avoid? Ask first. Keep what the owner changed by hand.
2. "Too easy" needs a new pressure or choice, not only numbers.
3. Look at what you touched, play once, run `python tools/gamekit/run.py keep`.
4. Show `Changed`, `Errors`, `Not checked`. Keep or undo? Kept: commit, if the owner lets you commit.

Never: copy a named game, judge fun from a screenshot, build menus and a shop before the hook works.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
