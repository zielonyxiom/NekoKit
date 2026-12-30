---
name: roblox-project-docs
description: "Create or update the documents of a Roblox game project (GDD, DESIGN, STATE, DECISIONS, MISTAKES, BOARD, PRODUCTS, QA, system specs). Use when docs are missing, outdated or at the end of a session."
---
# Project docs
Table of files and their purpose: `docs/playbook/03-WORKFLOW.md`, section 8.

- One page each. Facts, names and paths, no essays. Write for an agent that knows nothing about yesterday.
- Check against the game before writing "works". Mark guesses.
- `STATE.md`: replace old text, don't pile up. Sections: works, broken, next, where things live, how to test, not tested.
- `DECISIONS.md`: date, decision, who, why. A changed decision gets a new row that names the old one.
- `MISTAKES.md`: what happened, cause, rule. The rule must be something you can check.
- `systems/<Name>.md` from `_TEMPLATE.md`, for systems with money, saving, enemies or more than one script.
- `PRODUCTS.md`: id, name, price, effect, one-time or repeat, created on, tested on.
- The owner wants to see where the game stands? `gamekit page` puts state, mistakes in the code, prices, products and last changes on one page in the browser. It reads these docs, so update them first. A price list in `docs/*.json` (format of `gamekit economy`) gets drawn.
- No keys, passwords or private data of players.
- Contradictions between docs and game: find out what is true, ask only if you can't.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
