---
name: github-repo
description: "Set up or clean a GitHub repo for a game, tool or kit - first commit, private repo, README, license, releases, issues, secret check before going public."
---
# GitHub repo
Read `docs/playbook/23-GITHUB-REPO.md`.

1. `git status` and `git remote -v` first. Unknown changes belong to someone: don't touch them.
2. Check `.gitignore`, then read the full list of files before the first commit. Search for keys, tokens, mail addresses, `.env`.
3. New repos are **private**. Public only after a clear yes, and after a search through the whole history.
4. Small commits that work. Message = what changed for the player or developer.
5. For repos others use: README with install steps you tried in an empty folder, LICENSE, AGENTS.md, one test command.
6. Never force-push, reset, clean or delete branches without a yes.

Report: link, visibility, what is in it, what was left out and why.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
