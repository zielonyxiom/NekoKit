# 46 · Playing together

People come to Roblox with friends and stay because of them. A game that is better with a friend finds its next players by itself.

## 1. Four steps of together
| Step | Example | Needs |
|---|---|---|
| Next to each other | everybody has a plot | see what others have, go and look |
| Help | lift me up, trade, heal | one button, a thank-you both can see |
| Need | one holds the light, one works | roles anybody can take, also with strangers |
| Against | teams, races, boards | fair teams, short rounds, rematch |

Most games gain more from one honest **help** than from a big team mode.

## 2. Good for one, better for two
- It must work alone. At three in the morning nobody else is there.
- With friends: more fun or a little faster (10 to 25%), never the only way.
- Difficulty follows the number of players in **things to do**, not only in enemy health. Leaving players must make it easier again at once.
- Drops: everybody gets their own. Nothing to steal between friends, unless that is the game.
- Joining late: into the action within 20 seconds, with enough to be useful.

## 3. Inviting
Ask at the moment when a friend would really help, not at the start: a door for two, a boss that just won, a build to show.
- `SocialService:PromptGameInvite` with a message that says **why**. Ask `CanSendGameInviteAsync` first. Launch data brings the friend to the right spot ([docs](https://create.roblox.com/docs/production/promotion/invite-prompts)).
- Launch data can be faked. It may choose a place to start, never a reward.
- Reward both, small, once per friend. Roblox has a system for that, look up "Friend Invite Reward System".
- Friends who come together: same team, same server, near each other. Look up parties in `SocialService` and custom matchmaking.
- No reward for spam. No popup in the first minutes.

## 4. Say something without typing
Many players can't or don't want to type, and not everybody can see each other's chat.
- Six quick signs: come, help, thanks, look here, wait, well done. A ping in the world, seen through walls for 3 s.
- Emotes that do something: a high five that needs two.
- Free text typed by a player and shown to others must go through Roblox's filter, everywhere: names of pets, signs, plots. Look up `TextService` and `TextChatService`.

## 5. Strangers behave better when
- helping is seen and rewarded, and disturbing brings nothing
- one player alone can't ruin it: no pushing into lava, no closing doors on others, no voting out without a limit
- the one who leaves is replaced by the next, or the group is made smaller
- there is a way out: leave the team, hide others, turn off trades and requests

Protect the young: no private contact outside of Roblox, no asking for names, age or pictures, no links. Follow Roblox's rules for social features, they change.

## 6. Trading
Only if things are worth it, and then with care: `Trade` in guide 42 handles the last-second trick. Also: show what is rare, a pause after each change, a log for the owner, no trade in the first hours of an account, a switch to turn requests off. Selling things for money outside of Roblox is against the rules.

## 7. Boards that don't hurt
A board of the best 100 of all time says to a new player "never". Better: this week, friends, my own best, "you are 3 trees away from Anna". The team of the game is not on it.

## 8. Test it with people
Not one AI with two windows. Two to four people:
- [ ] join together, are you together?
- [ ] one leaves in the middle, one comes back
- [ ] one is fast, one is new. Do both have fun?
- [ ] what did you say to each other? No words means no together
- [ ] slow line: who sees what too late?

Studio can start several players on one PC for the technical part (guide 13).

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
