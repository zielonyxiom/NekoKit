# 17 · Memory between sessions

A new session knows only what is written down.

1. **The game's docs are the truth**: `STATE.md`, `DECISIONS.md`, `MISTAKES.md`, `DESIGN.md`. If memory and docs disagree, docs win, or they get fixed.
2. **AGENTS.md** holds rules, not news. Codex reads it at the start of a session. Keep it under 32 KiB, otherwise the end is cut off. Restart Codex after changing it.
3. **Honcho** remembers across sessions and projects: preferences, how the owner likes to work, what was tried.

4. **Second brain** in Obsidian holds what goes beyond one game: ideas, lessons, scripts, preferences. Guide, empty vault and a table which memory to use when: `33-SECOND-BRAIN.md`.

## Honcho with Codex
From Honcho's guide (December 2026): Codex 0.136 or newer, Node.js 22 and an account at https://app.honcho.dev.
```console
npm install -g @honcho-ai/codex-honcho
codex-honcho install
codex-honcho login
```
Restart Codex, look at `/hooks`, then in the game's folder: `codex-honcho status`.
Guide: https://honcho.dev/docs/v3/guides/integrations/codex

Good to know:
- It sends your chats to Honcho's cloud as they are. **Never paste passwords, cookies or keys into the chat.** It can also be self-hosted (the server is AGPL).
- `.honcho/` belongs into `.gitignore`. In the starter project it already is.
- To keep one project out: `.honcho/config.json` in it with `"enabled": false`.
- We use Honcho with another coding agent and it works there. We have not run the Codex version ourselves.
- One memory plugin is enough. We had two, and one had silently not saved for weeks. Test it: tell it something, start a new session, ask for it.

## What to save
Decisions and why. What the owner likes and hates. Names and places of things. Traps. State at the end of the session.
Not: what git or the code already says, long logs, secrets, private things about people.

End of session, ask Codex: "Update docs/STATE.md and add new rows to DECISIONS and MISTAKES."

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
