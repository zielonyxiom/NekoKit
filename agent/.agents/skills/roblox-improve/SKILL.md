---
name: roblox-improve
description: "Find one thing in the code of a working Roblox game that is worth fixing, and prove the gain with a number from before and after. Use for: clean up the code, find something to improve, why must I change this in four places, too many saves or remotes, would the tests notice a mistake, the AI keeps forgetting a rule. Not for new features, a known bug, or how the game looks."
---
# One improvement, with proof
Looks and feel: `roblox-polish`. A bug they can name: `roblox-bug-hunt`. Lag they can feel: `roblox-performance`.

**How far:** "only look" changes no file at all. "Quick" tries one idea. Otherwise look a second time from another side after the first find. Stay in what they named; nothing named: the path that players use most or that changed last.

1. **Choose by proof, not by taste.** First a wrong result you can repeat, then the biggest measured waste, then code that can go. Say in one line what you chose and why.
2. **Write down before:** the number or the failing case, faults that were there already, and what must stay the same.
3. **Try to prove yourself wrong.** Who else calls this? Search attributes, tags, `require` by name and text in configs too. Which input would break the simple fix?
4. **Smallest change at the cause.** Same measurement after it, same input. Not clearly better, or something else changed? Take back only your own change and say so.
5. **Leave a guard:** a test, or a line in the check, so it can't come back.

| Side | Look for | Count |
|---|---|---|
| Wrong results | zero, one, many, the limit and one more, twice quickly, leaving in the middle, the older answer arriving last | a test that fails before and passes after |
| Waste | saves, remotes, bytes, new instances and rays for **one** player action, then with 10 players and 10 times the things | the number per action. A budget, not "feels faster" |
| Time | one way from click to result, or from joining to moving. Warm and cold apart, three times each | the middle and the range. Inside the usual swing means no gain |
| Tangle | one wish that needs changes in several files, functions that only pass on, two that look the same but differ in one rule | places to edit. Never lines |
| Tests | `python tools/gamekit/run.py faults src/shared/Util/Format.luau` hides small mistakes in a copy and shows which ones no test noticed | noticed of tried. Money, saving and trading first |
| Rules for the AI | a rule in `AGENTS.md` that a script could check | break it once on purpose: the check has to say no. Only then shorten the text. Permissions and safety stay as text |

**Report:** the result first, or "nothing worth changing, here is what I looked at". Before and after, how to repeat it, what the fix costs, what is only a guess. No product, price, saved data format or message between client and server changes without the owner's yes.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
