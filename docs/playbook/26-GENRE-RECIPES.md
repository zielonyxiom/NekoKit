# 26 · Genre recipes

Genre groups follow Roblox's own list (creator docs, read December 2026). Each recipe: the loop, the first minute, what the server must own, what makes people return, what usually
kills it, and a **twist** list to get away from the standard version. Numbers are common start values. We have only built a few of these genres ourselves, so measure yours.

How to use one: take the recipe, change **two** rows on purpose, write them into `docs/GDD.md`. A recipe with no changed row is a clone.

**More detail:** 69 sheets, one per genre from rhythm to extraction, are in `docs/genre-sheets/`. Read its README first, then only the one you need.

## Simulator, incremental, idle
**Loop** act → number → better tool → new area, 5 to 15 s. **First minute** five rewards, one upgrade you can see.
**Server** currency, multipliers, offline time with a cap. **Return** next area, collection, something that finished while you were away.
**Dies from** numbers without meaning, ten currencies, all growth from one button.
**Math** cost of level n = base × growth^n, growth 1.07 to 1.15 for things bought often, 1.3 to 2 for milestones. Income must rise a bit slower than cost. Rebirth when the next unlock would take about 3 times longer than the last.
**Twists** the number is a physical pile; growing has a downside; players grow one thing together; you shrink instead.

## Tycoon and builder
**Loop** earn → place → earn faster, first machine within 20 s. **Server** owned things, income, placement checks. **Return** next floor, a base to show.
**Dies from** a straight line of buttons with nothing to decide, waiting, bases that look the same.
**Twists** layout matters; customers with wishes; two bases must trade; disasters test your plan; the machine is visible from inside.

## Obby and platformer
**Loop** see → try → fail → retry in under 1 s. **Server** checkpoints **in order**, times. **Return** next stage, own best time, ghosts.
**Dies from** unfair jumps, camera problems, long way back, skip for money at each corner.
**Numbers** with default movement keep the standard gap at 60 to 75% of the longest jump. Teach a new thing safely, use it, then combine it.
**Twists** one move that changes everything (rope, slide, shrink); the level changes with music; two players on one string; you build the way for the next player.

## Round and party
**Loop** gather → explain in one line → 2 to 4 min → result → again. **First minute** never an empty lobby: throw late players into the round, or give the lobby its own toy.
**Server** state machine of the round, votes, leaving. **Return** friends, funny moments, new rounds.
**Dies from** waiting, dead players with nothing to do, six modes nobody plays.
**Twists** the dead haunt the living; roles nobody knows; the losers pick the next rule; one map that decays over ten rounds.

## Co-op survival
**Loop** gather → prepare → danger → repair, one cycle 6 to 12 min. **Server** health, items, world, enemies. **Return** one more night, new role, friends.
**Dies from** a goal nobody understands, a safe corner, doing nothing at night, players split over two places.
**Learned** many new players never leave the lobby: the way in must be the only big thing they see. Automate the second half of an action nobody guesses.
**Twists** the safe place moves; one tool for four people; the enemy learns your route; the danger is weather.

## Horror
**Loop** quiet task → doubt → chase → relief. **Server** monster, objectives, doors. **Return** next chapter, other ending, playing it with a friend who doesn't know.
**Dies from** jump scares without build-up, darkness where nothing can be read, a monster that is always there.
**Rules** hide the monster for the first third. Sound before picture. Give the player one tool that sometimes fails. Check Roblox's content rules for blood and faces.
**Twists** it only moves when you talk; you are the thing; a normal job with one wrong detail each shift; everything happens at noon.

## Fighting and battlegrounds
**Loop** approach → read → hit or dodge → reset. **First minute** a dummy, three moves, a win. **Server** hits, damage, cooldowns, position checks.
**Return** a new character to learn, rank, style. **Dies from** lag, endless stuns, one best character.
**Numbers** wind-up 0.12 to 0.3 s light, 0.4 to 0.7 s heavy. No combo over about 2 s without a way out. Each strong move has a visible weak moment.
**Twists** the arena is a weapon; one shared health bar for two; moves are found in the map; only throws.

## Shooter
**Loop** find → aim → trade → recover. **Server** checks shots by ray, fire rate, ammo, distance. Client shows the shot at once.
**Dies from** scripts that move the aim, long time until the next fight, spawn killing.
**Numbers** respawn 3 to 5 s, next contact in under 20 s, time to kill 0.4 to 1 s for fast games, 1.5 to 3 s for slower ones.
**Twists** ammo is also money; no walls, only smoke; each kill changes the map; the weapon is on a string between two players.

## RPG
**Loop** quest → fight → loot → stronger → harder place. **First minute** one swing, one drop, one equipped thing that looks different.
**Server** everything about items; unique ids for rare things so copies are found. **Return** build choices, daily boss, party.
**Dies from** "kill 10 wolves", bags full of junk, damage numbers without different play.
**Twists** the weapon grows, not you; a turn takes as long as the music's bar; quests are given by other players; monsters are the shops.

## Tower defense and strategy
**Loop** place → watch → adjust → upgrade, waves 30 to 60 s. **Server** all of it, the client only draws. **Return** new units, harder maps, team roles.
**Dies from** one best unit, nothing to do while waiting, too much on screen.
**Twists** you rebuild the path; you play the attackers in the second half; units get tired; one tower that you stand in.

## Racing and vehicles
**Loop** 60 to 120 s race → time → part → next. **First minute** driving within 15 s. **Server** checkpoints in order, lap time sanity. **Return** best times, cars, tracks by friends.
**Dies from** slippery steering, long menus, one lap lead for the best car.
**Order of tuning** grip, brakes, steering at speed, camera, then top speed.
**Twists** one drives and one repairs; the road is built while racing; slowest wins; the car falls apart.

## Roleplay, life, dress up, social
**Loop** choose who you are → do a small scene → show it → change. **First minute** an outfit, a house or a job. **Server** items, trades, permissions for houses.
**Return** friends, home, events, new clothes. **Dies from** empty servers, locked doors everywhere, no reason to talk.
**Do** objects for two people, poses, photo spots, jobs with a real little game in them. Filter all text.
**Twists** the town has a newspaper made of what happened; every outfit gives a line of dialogue; the weather asks for clothes; one house for the whole server.

## Puzzle, escape, story
**Loop** notice → idea → test → "of course". **Server** solved steps, per player or per team. **Return** new chapters, secrets, hosting friends.
**Dies from** guessing what the author thought, one player solving all.
**Do** each room teaches one idea in three steps. Hints by themselves after 90 s without progress, first where to look, then what to do.
**Twists** two rooms, two halves of the picture; time only runs when you move; sound is the clue; the solution of one group is the puzzle of the next.

## Rhythm and music
**Loop** hear → hit → chain. Judge on the client's audio clock, let the player set a delay, and let the server check only if the result is possible.
**Dies from** unlicensed music and delay on phones. **Twists** you walk the song; wrong notes build the level; four players are four instruments.

## Sports
**Loop** position → pass → score. **Server** ball and score. One person owns the ball's physics at a time, and handing it over is the hard part.
**Dies from** one player keeping the ball, lag on the ball. **Twists** the goal moves; the field is a slope; the ball is alive.

## Education, showcase, hub
One clear thing to try in the first 20 s, a path that needs no text, and a place to take a photo. Come back when something new is shown.

# Systems by genre
| | Round state | Currency | Inventory | Enemy AI | Hit checks | Trading | Two places |
|---|---|---|---|---|---|---|---|
| Simulator, tycoon | | ● | ○ | | | ○ | |
| Obby | | ○ | | | | | |
| Round, party | ● | ○ | | ○ | ○ | | |
| Co-op, horror | ● | ○ | ● | ● | ○ | | ○ |
| Fighting, shooter | ● | ○ | | | ● | | |
| RPG | | ● | ● | ● | ● | ○ | ○ |
| Defense | ● | ● | | ● | | ○ | ○ |
| Racing | ● | ○ | | | | | ○ |
| Roleplay | | ○ | ● | | | ● | |

● needed, ○ often useful, empty: leave it out until a player misses it. A system nobody needs costs the same work as one that carries the game.

# Mood is a second choice
Genre says what you do. Mood says how it feels. The interesting games choose an unexpected pair.

| Mood | Tempo | Sound | Camera | UI | Failing |
|---|---|---|---|---|---|
| Cozy | slow, no timers | quiet, near | wide, still | cards, much air | a shrug |
| Tense | slow then sudden | low, gaps | close | almost none | costs something |
| Silly | uneven | mouth, squeak | reacts to chaos | odd on purpose | the best part |
| Epic | builds up | wide, low | low angle, far view | few big words | noble |
| Competitive | exact | sharp, clear | steady | time, score | instant restart |
| Melancholic | long pauses | single notes | far away | thin text | quiet fade |
| Mysterious | normal, one thing off | normal, one thing off | frames doors | no answers | a new question |

A cozy shooter, a competitive café, an epic obby, a melancholic racing game: each is one sentence and already sounds like nobody else's.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
