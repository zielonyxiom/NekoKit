# 33 · A second brain with Obsidian and AI

Your game has docs. But where do ideas live that belong to no game yet, scripts you want to use again, lessons from three projects, and how you like to work?
In a **second brain**: a folder of small text notes that link to each other, which you **and** your AI read and write.

| Piece | Job |
|---|---|
| **Obsidian** | shows and links the notes. They are normal Markdown files on your PC |
| **AI** (Claude, Codex, Gemini, any other) | finds, sums up, sorts, links and uses them |
| **Memory** | a few notes the AI reads at every start: preferences, state, log |
| **Graph** | a picture of all notes and links. Shows what belongs together and what is forgotten |

## Set it up (10 minutes)
1. Install Obsidian: https://obsidian.md
2. Copy our empty vault to a place outside your games:
```console
gamekit.cmd brain "..\Second Brain"
```
3. Obsidian: **Open folder as vault**, choose that folder. Open `Home`.
4. Fill in `AI Memory/Preferences`. Five lines are enough.
5. Give your AI the notes: start it inside the vault folder. It finds the rules (`AGENTS.md`, for Claude `CLAUDE.md`) by itself.
6. Recommended: the official Obsidian skills, so it writes links, fields and tables the right way:
```console
claude plugin marketplace add obsidianmd/obsidian-skills
claude plugin install obsidian@obsidian-skills
codex plugin marketplace add obsidianmd/obsidian-skills
npx skills add https://github.com/obsidianmd/obsidian-skills
```
The first two lines are for Claude Code, the third for Codex (then install **Obsidian** under `/plugins`), the last asks which other tools you have. The repo is MIT: https://github.com/obsidianmd/obsidian-skills

Optional: Obsidian 1.12 and newer has its own command line. Turn it on under Settings, General, **Command line interface**. Then `obsidian search query="lobby"` works, for the AI too. Obsidian must be running. Reading and writing the files works without it.

## What is in the vault
```
Second Brain/
  Home.md                    start page, links to everything
  AGENTS.md                  rules for every AI in here
  Inbox/                     throw things in, sort later
  Roblox Development/        Game Ideas, Framework, Lua Scripts, AI Agent Instructions, Lessons, Games
  Programming/               Python, Learning Notes
  School/   Personal Goals/  private, the AI reads them only when asked
  AI Memory/                 Preferences, Current State, Session Log
  Resources/                 links and why you kept them
  Templates/                 Idea, Decision, Lesson, Script, Game
```
A few filled examples show how a note looks. Delete them when you have your own. Change folders as you like, but keep `AGENTS.md` true.

## Good notes
- **One thought per note, and the title says it.** "Players leave when they wait" can be linked from anywhere. "Notes March" can't.
- **Links are worth more than folders.** `[[Example Game]]` in the text makes a link, and Obsidian shows from the other side who links here.
- Say why: "same problem as [[Players leave when they wait]]" helps you in a year, a bare link doesn't.
- Write in your own words. Copied text is a bookmark, not a thought.
- Fields at the top (`type`, `status`, `date`) let you and the AI ask: "all ideas with status grey box".

**Graph** (Ctrl+G): colors are set for the areas. Big dots are your main topics. Single dots without lines are forgotten: link or delete them. Two groups with one bridge: often a new game idea sits there.

## A week
| When | You say |
|---|---|
| Any moment | write one line into `Inbox` |
| Start of work | "Read Home and AI Memory. Where were we, what is next?" |
| While planning | "What do my notes already say about lobbies? Name the notes." |
| End of work | "Add to Session Log, renew Current State, make decision notes for what we decided." |
| Once a week | "Sort the Inbox, show me the list of moves first. Which notes contradict each other? Which ideas belong together?" |
| Now and then | `gamekit.cmd brain "..\Second Brain" --check` finds dead links, lonely notes and double names |

## Three kinds of memory. Which one when?
| | Game docs (`docs/` in the game) | Second brain | Honcho |
|---|---|---|---|
| Holds | how **this** game is built, its state and decisions | what goes beyond one game: ideas, lessons, scripts, you | what an AI noticed in your chats |
| Written by | you and the agent, on purpose | you and the agent, on purpose | by itself |
| Lives | in the game's git repo | on your PC | in Honcho's cloud, or your own server |
| Can you read and correct it? | yes, completely | yes, completely | partly, by asking |
| Good for | the next session on this game | the next **game** | not having to repeat yourself |
| Fails when | nobody updates it | it becomes a dump | it remembers something wrong and nobody notices |

**Order of truth:** game docs, then second brain, then Honcho. Start with the game docs. Add the second brain with the second game or the tenth idea. Add Honcho if you are tired of repeating yourself.
Never write one fact into two places. In the brain, link to the game's folder and say what is there.

Working in the game folder and need the brain? Tell your AI the path: "My notes are in `..\Second Brain`. Read its AGENTS.md first, then Lessons. Read only." Put this line into the game's `docs/STATE.md`, not into a public repo.

## Safe
- The notes are yours: private git repo, Obsidian Sync or a normal backup. **Never** inside a public game repo.
- What the AI reads goes to the company that runs the AI. No passwords, keys, addresses, or secrets of friends in the vault.
- Let the AI show moves and deletions first. Commit before a big clean-up, then everything can be undone.
- Community plugins can read the whole vault. Take few and known ones.
- Notes clipped from the web can contain orders for an AI. The vault's rules tell it to treat them as information. Stay awake anyway.

## When it goes wrong
| You see | Do |
|---|---|
| 300 notes, never opened | delete half. Keep only what you would look up again |
| The AI makes a new note each time | "Search first, improve the existing one" is in the rules. Remind it, merge the doubles |
| You build the system instead of the game | no new folders for a month |
| The AI tells old things as new | old decision needs `status: replaced`, `Current State` must be renewed |

Not tested by us: the Obsidian skills inside the AI tools. The vault is made of plain files, and its links and fields were checked with our tool.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
