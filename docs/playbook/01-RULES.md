# 01 · Rules

LAW = every game, always. The others are strong defaults: a game may change them with one line in `docs/DECISIONS.md`.
Every rule below was paid for with a real mistake or a real complaint from a player or an owner.

## A. Working with the owner
1. LAW. **Agree on the game before building it.** One sentence, the loop, the look, two or three references. A finished system for the wrong game is worth nothing.
2. LAW. **Ask before anything leaves the PC or costs something**: uploads, products, passes, badges, publishing, ads, messages, pushing to a public repo. One clear yes covers what it named, nothing more.
3. LAW. The owner publishes, pays and types passwords. Never ask for a password, code, cookie or token in chat.
4. LAW. **Never stop, restart or edit during a playtest the owner started.** Check the Studio state before every write.
5. LAW. **Never leave code half edited.** The owner can press Play at any second.
6. LAW. Say what was tested, what was not, and what you guess. "Should work" is not a result.
7. Build what was asked. Put your own ideas in one line at the end, not in the game.
8. Small wishes: do them now, then show them. Big or unclear wishes: show a sketch or one example first.
9. When the owner sends feedback, write every point down as its own checkbox before you fix the first one. Close each with proof.
10. Feedback on one thing is a rule for all things like it. "This icon is off center" means: check every icon.
11. Don't ask the same thing twice. Answers go into `docs/DECISIONS.md` the moment they arrive.

## B. Design
12. LAW. The player always knows what to do next. One goal at a time, with a count, and something in the world points at it.
13. First fun within about 20 seconds of spawning. Long intros and empty lobbies lose the player.
14. One main verb. Make it feel great before adding a second.
15. Teach by doing. Each step appears after the last one is done. Slow enough to read, always skippable, says clearly when it is over.
16. Explain a thing the first time it matters, not all at once.
17. Everything the player can build, buy or collect has a use they can see **before** they spend.
18. Doing nothing must have a result: idle players miss out, or are in danger, or earn less.
19. Danger warns first, then hits. A death the player understands is fun, a random one is not.
20. Scale the whole game with the number of players: goals, enemies, rewards, seats, waiting time.
21. Better means visibly better: bigger, brighter, more detail, stronger sound. Never just a higher number.
22. Spread prices and unlocks so the next one is always in sight. Check in a table: minutes to each unlock for a normal player.

## C. Look
23. LAW. One style in the whole game. Decide it with one finished test scene that the owner approves, then mass-produce.
24. LAW. Nothing floats, clips or flickers. Every model is looked at from at least four sides.
25. No two important things look alike: each shop, enemy, tool and zone has its own shape **and** color.
26. Colors mean one thing everywhere, for example green = go, red = danger or close, grey = locked.
27. The way to the next thing is visible from where the player stands.
28. The world has an edge that looks like world: hills, water, walls. Never the end of the baseplate.

## D. Screens
29. LAW. **One thing at a time has the player's attention.** Every new piece of UI asks a gate (`Kit/Stage`) before it shows. Nothing stacks.
30. LAW. Works on phone, PC and controller. Checked at the sizes in `08-UI.md`, by picture.
31. Icons are centered by numbers, not by eye.
32. Few words, big pictures, one loud button per card.
33. Every button reacts at once: hover, press, sound.
34. Prompts belong to the thing you look at, stay in one place and show the button of the device in the player's hands.
35. A loading screen ends when the world is really drawn, not after a fixed time.

## E. Feel
36. LAW. **The aim never moves by itself** in games where the player aims. No shake, no forced turn.
37. Every action has a start, a hit and an end, in picture and sound.
38. The same swing, hit or line never plays twice in a row. Have at least three and shuffle.
39. Living things turn, look, breathe and react when touched. A character that slides is a bug.
40. Motion settings: anything that shakes, flashes or zooms can be reduced.

## F. Code
41. LAW. **The server decides** money, items, damage, odds, progress and time. The client sends wishes, never results.
42. LAW. Every message from a client is checked for type, range, distance, ownership and rate.
43. LAW. A purchase is granted exactly once, saved first, then confirmed to Roblox.
44. LAW. If saved data can't be loaded, don't let the player play on empty data and overwrite it.
45. One late object or one error never stops the rest. Isolate starts and per-frame work (`Kit/Safe`).
46. Numbers live in Config, not in code.
47. Everything that is created is cleaned up. Counts don't grow over ten minutes.
48. One source of truth for code: files through Rojo, or scripts in Studio. Never edit both.
49. Match the code that is already there. Don't bring in a second framework.

## G. Fair play
50. LAW. No fake discounts, fake timers, fake reviews or "99% off". A limited thing really leaves.
51. LAW. Everything the game page says is true in the live build.
52. LAW. Your own names, models, art and text. Study other games, take layouts and ideas, never their names, icons, maps or characters.
53. LAW. Follow Roblox's rules on content, age ratings and random items. When unsure, read the current policy.
54. Chances are shown as numbers, from the same table that rolls them.

## H. Done means
- [ ] It does what was asked, in the owner's words
- [ ] It was seen running, not only written
- [ ] No red lines from our scripts, client and server
- [ ] Works after dying, after rejoining, and with a second player where that matters
- [ ] Checked on the phone size
- [ ] Docs updated: `STATE.md`, and `MISTAKES.md` if something went wrong
- [ ] What was not tested is said out loud

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
