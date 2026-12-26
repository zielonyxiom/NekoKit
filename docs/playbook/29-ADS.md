# 29 · Managing ads

Roblox's Ads Manager docs, read December 24, 2026: https://create.roblox.com/docs/production/promotion/ads-manager . Prices, goals and limits change, so open the page before you spend.
**The owner pays and presses Publish.** The agent prepares, checks, reads the results and says what they mean.

## Before the first coin
Ads multiply what is there. A game that loses people in the first minute loses them faster.
- [ ] At least five strangers played, and you watched where they stopped
- [ ] Every step of a new player is counted: joined, found the way in, first action, first reward, minute 5, minute 15
- [ ] No red errors in the last days, works on a cheap phone
- [ ] Page is true, and the first 30 seconds **are** the picture
- [ ] Enough server slots, and all places published with the same build
- [ ] You know what one player may cost and when you stop

Our lesson: we counted steps from the first day and saw that many new players never left the lobby. More ads would only have bought more people standing in a lobby.

## Goals. You can't change it afterwards
| Goal | Finds | Use it for | Know this |
|---|---|---|---|
| **All plays** | most players for the money, all ages | reach, testing pictures | many leave fast |
| **Only longer plays** (Beta) | players likely to stay | testing a new game or update | mostly 18+, fewer and more expensive plays |
| **Earnings** | players likely to spend | games with a working shop | not for every game |
| **Roblox Kids and Select** | highly engaged, age-checked players who count for that threshold | opening the game to all ages | costs more per play, stops by itself. No progress after 3 to 5 days: fix the start of the game first |

New game with little money: small **Only longer plays** to learn, then **All plays** when the start of the game holds people. Read the goal aloud before publishing.

## What is fixed
| You can change later | You can't |
|---|---|
| name, amount of the budget, schedule, pictures | goal, audience, daily or lifetime budget, way of paying |

## Money traps
- Robux turned into ad credit can **never** be turned back. Convert only what this campaign needs. Smallest amount is one credit.
- **Daily budget** is per day. Times the number of days it is your total. **Lifetime budget** is the whole thing. Check which one is selected.
- **Auto-reload** buys more credit each day when it runs out. Look at the switch before you publish, and turn it off if you want a hard end.
- Unused credit of a campaign comes back when it ends.
- Under 18 and groups pay with ad credit only. Cards need 18+. The first card use charges 5 USD up front.
- Pay from the right account: personal or group. Groups need the Ad Manager permission for a role, and another one for converting money.
- Canceling is only for before the start (up to six hours). **While it runs, pause it.** Pause at once if the game breaks.

## Audience
Start with **All players**. New, recent and lapsed players, gender and genre only reach people with personalized ads, so the group gets much smaller. Recent players needs 10,000 of them, lapsed 20,000.
Narrow only for a reason: language of the game, a device it doesn't run on.

## Pictures
Up to 25 per campaign, shown evenly, each can be switched off while running. That makes ads the best picture test you have.
1. Start with 4 to 6 **different ideas**, not 6 colors of one idea: danger, reward, friends, a question, the place, a funny fail.
2. Leave them alone until each has some thousand views. Rule of thumb for noise: with 20 clicks a result can easily be off by 40%, with 100 clicks by 20%.
3. Turn off the weakest half, make 3 variants of the best, repeat.
4. A picture with many clicks and short play time promises something else than the game. Fix the picture or build the promise.

More about pictures: `31-THUMBNAILS-AND-ART-PACKS.md`.

## A first campaign
| Phase | Share | Question | Go on if |
|---|---|---|---|
| 1 Check, 1 to 2 days | 10 to 15% | does it work for strangers? | no errors, first step reached by most |
| 2 Learn, 3 to 5 days | 25% | which picture, where do they leave? | one picture is clearly better, first minute improved |
| 3 Push, around an update or weekend | 45 to 50% | does the game keep them? | average session is not falling |
| 4 Reserve | 15% | something broke, or something works | |

Between the phases **change the game**, not the ad. One big day helps co-op and round games, because servers fill up. A small steady stream suits solo games.

## Reading the numbers
- **Click rate** = clicks ÷ views. About the picture.
- **Cost per play** = spent ÷ plays. Compare only with your own campaigns with the same goal.
- **Play through** = players who are still there after minute 1, 3, 10. From your own counting.
- **Cost of a stayer** = spent ÷ players who came back or reached your minute 15. This is the honest price.
- **Cost of a paying player**, **ROAS** = earned ÷ spent. Below 1 is normal at the start.

Views and clicks are live. Plays and earnings can take up to 48 hours, the last day still changes. A new player's later sessions count for the ad for up to 30 days. Day 1 and day 7 in Creator Analytics are for **all** players.

| You see | Probably | Do |
|---|---|---|
| Few views | budget, narrow audience, game looks like others, still in review | widen, wait a day, look at the status |
| Views, no clicks | picture | new idea, not a new filter |
| Clicks, no plays | loading, device, age limits | join from a phone with another account |
| Plays, gone in 60 s | start of the game or a false promise | film a stranger's first minute |
| Stay, don't return | no reason for tomorrow | page 04, retention |
| Good numbers, few earnings | shop unclear or not wanted | page 14 |

**Ads and discovery:** the docs now say that running ads does not change how Recommended For You ranks you, and that what ad players do is left out of those signals. Developers had reported the opposite earlier in 2026. So ads don't buy organic rank, and weak ad players don't pull it down.

## Launch data
In the advanced options an ad can carry a word that arrives with the player: `player:GetJoinData().LaunchData`. Use it to count what those players do and to start them at the right spot. It is visible and can be copied, so **never** give anything valuable for it.

## Other ways to be found
| Way | Costs | Good for |
|---|---|---|
| Shorts and TikTok | time | games with moments (page 32) |
| Updates with an event on the page | time | bringing players back |
| Invites and referral rewards | small gifts | co-op and round games |
| Creators | Robux, access or nothing | ask small ones who already play the genre, give them something to discover, agree on what is said, paid work is marked |
| Rewarded video ads **in** your game | attention | earning, not finding players. Needs an ID-checked owner of 13+ and 2,000 visitors a month. The reward is a developer product, never Robux |

Never: bought likes or visits, bots, fake giveaways, "free Robux", other games' names in the title.

## With an agent
Your AI can read campaigns through the Studio MCP if the owner enables `ad.campaign:read` under MCP permissions. Leave `ad.campaign:write` **off** unless the owner wants it for one named task. Without that, screenshots of the table are enough.

Prompt: *"Use roblox-ads. Here is my campaign table and my step counts. Tell me the one place where I lose the most players, whether it is the picture or the game, and what to try next. Don't suggest spending more until the start works."*

Keep a log in `docs/LAUNCH.md`: date, goal, spent, views, plays, minute 3, came back, what you changed after.

## What our own campaigns taught us
- **Don't judge the first day.** The table is late by up to two days, and time per player is the last number that becomes right. Compare it with what your own game counts.
- **The start of the game decides, not the ad.** When many leave in the first half minute, more money only buys more people who leave. Fix the first minute, then spend.
- **Choose the goal slowly.** It can't be changed after publishing. Need a certain kind of player for a Roblox program? Then "all plays" is the wrong goal, even if each play is cheaper.
- **Pause, don't cancel.** Cancel is final. Look at "auto-reload" and the daily budget before you press Publish.
- **Write down before you start:** which number must be reached, by when, or it stops. Later you will find a reason to go on.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
