---
name: roblox-deep-analysis
description: "Think a big or risky thing through before building: money, saving, a new game, a big change, a problem that came back. Facts, numbers, ways it can fail, two options, one decision. Not for small clear jobs."
---
# Deep analysis
Page: `docs/playbook/41-DEEP-ANALYSIS.md`. Result: one page in `docs/research/<date>-<topic>.md`, never more. Building starts after it.

1. **The question** in one sentence, and what changes depending on the answer. Nothing changes? Then it isn't a deep job, do it quickly.
2. **What must be true** at the end, with numbers: "60 frames on a five-year-old phone with 40 enemies", not "fast".
3. **Facts.** Table: known (with source: file and line, docs link, own measurement), assumed, unknown. Read the code and the docs now, not from memory.
4. **Numbers.** Calculate or simulate the part that decides: `gamekit economy`, a small Luau test, messages per second, triangles, minutes. Write the units.
5. **How it fails.** At least five ways, with chance, damage, how you would notice, what prevents it. Always think of: leaves in the middle, two at once, slow phone, cheater, old save, Roblox is down.
6. **Two real options** and "do nothing". For each: gain, cost, risk, can it be undone? The strongest reason **against** the one you like.
7. **Decision** in one sentence, how sure you are, and what would change your mind.
8. **Smallest test** that can prove you wrong, before the big work. Do it.
9. **Tell the owner**: five lines, the decision first. Can't be undone or changes their game: wait for the yes. Write it into `docs/DECISIONS.md`.

Afterwards compare: what did you expect, what happened? One line into `docs/MISTAKES.md` if it was different.

Too long already? Stop at step 5 and ask what the owner can live with. A page nobody reads is not analysis.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
