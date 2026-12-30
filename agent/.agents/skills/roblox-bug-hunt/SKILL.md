---
name: roblox-bug-hunt
description: "Find the real cause of a Roblox bug and fix it: errors, things not loading, stuck players, wrong values, desync, broken UI. Use when something does not work as expected."
---
# Hunt a bug
1. **Something vanished** or a script is suddenly short? `gamekit place new.rbxl --against old.rbxl` says what is gone. Studio keeps older versions: File, Save to File after opening one. Bring back only the lost piece.
1. **Facts**: where, steps, how often, which device, since when. Red lines from server and client: `gamekit errors output.txt` (or piped in) counts them, shows the line of code and says what each one means. Begin with the first. What changed last?
2. **Reproduce** it. Can't? Add short logs at the borders (server got it, client got it, shown) and try the special cases: late join, second round, after death, slow loading, two players, phone.
3. **Look it up**: `docs/MISTAKES.md` and `docs/playbook/12-MISTAKES.md`. Many bugs are old friends: object not there yet, key listeners twice, simple collision, cached module, remote with wrong keys.
4. **One theory at a time**, with a test that could prove it wrong. Say the cause in one sentence before you fix.
5. **Smallest fix** at the cause. No blind waits, no `pcall` that only hides it.
6. **Prove**: the steps from 1 no longer fail, ten times for rare ones. Test the neighbours.
7. **Same mistake elsewhere?** Search for the pattern and fix all.
8. Remove the logs. Add a row to `docs/MISTAKES.md` with a rule you can check.

After three failed fixes: stop. List what you know for certain, throw away the theory, look from the other end or ask `reviewer`.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
