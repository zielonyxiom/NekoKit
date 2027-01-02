# 47 · Running a live game

The game is out. Now you want to change a number without throwing players out, see errors before players report them, and not break a rule of a country you have never been to. Roblox has a tool for each. Menus below were checked in Roblox's docs in December 2026.

## 1. The day of an update
1. Everything unfinished is behind a switch that is **off** (part 2).
2. Publish at a quiet hour. Players on old servers keep playing the old version.
3. Look at the **Error Report** for ten minutes, filter "New errors since" the last version (part 3).
4. Good? Turn the switch on. Bad? Leave it off and repair in peace.
5. Restart servers only when old and new can't live together, for example when saved data changed its form (part 4).

## 2. Change things without publishing: Configs
Creator Hub > your game > **Configs**, or in Studio **File > Open Configs**. A config is a key with a text, number, boolean or JSON value. New values wait as "staged", where only your team's Studio tests see them. **Publish now** brings them to all servers in about 15 seconds to a minute.

The starter game has it built in for switches: put the switch into `Config/Flags.luau`, ask `FlagService:Get("Trading")`, and make a boolean config with the same name when you want to change it live.

Numbers work the same way, on the server only:
```lua
local ConfigService = game:GetService("ConfigService")
local BOSS_HEALTH = 500 -- used when there is no config or no answer

local ok, snapshot = pcall(ConfigService.GetConfigAsync, ConfigService)
local health = if ok then snapshot:GetValue("bossHealth") or BOSS_HEALTH else BOSS_HEALTH
```
- A snapshot stands still on purpose. Call `snapshot:Refresh()` between rounds, not in the middle of a fight.
- `GetConfigForPlayerAsync(player)` gives different values to groups you choose, for example new players.
- Test with `ConfigService:SetTestingValue("bossHealth", 50)`. It changes only this one server.
- Write what you changed and why into the publish message. The History page can bring the old value back.
- **Good for configs:** event on or off, drop rates, prices in game money, difficulty. **Not for configs:** secrets, prices in Robux, anything saved in a player's data.

## Live events and the admin panel
Low gravity, golden hour, boss night: an event is easy to start and hard to end cleanly.
- **One engine starts and ends all of them.** It promises the end, also when the event's own code breaks in the middle. `Events` in the ready systems does that: every change first says how to go back, and each step back runs on its own, so one error doesn't leave the rest behind.
- Never "remember what I found, put it back later" when two things can change the same value (gravity, light, music). The second one finds the change of the first and brings that back forever. Either one event at a time, or set it through `Wishes` in the ready systems: a list of who wants what, the strongest counts, the normal value comes from Config.
- **Values of a player** (speed, size, jump): at the end work out the normal value again from what the player has now, never put back a remembered one. During the event players die, join and buy boosts.
- **Events that run together** need a list, not one "current event". `Events.many` keeps it: each has its own end, and its own entry in `Wishes`, so the end of one never ends another. Put a cap on the sum of their boosts (`Wishes.sum`), or three events together break the economy. Is there older code that reads one "current event"? Keep that value as the newest of the list, and move the code over piece by piece.
- **An event that shows nothing is reported as a broken button.** Each one needs three things: a title when it starts, a sign with the time that is left, and something you can see in the world.
- Many at once on the screen: a big title only for the first one and when the last one ends. Each one gets a small sign with a picture and a clock, not only the newest.
- **A free boost and the same boost bought** have separate end times. With one shared end, stopping or starting the free one cuts short what somebody paid for. `Boosts` does it with two entries, "coins2x:bought" and "coins2x:event". Test: buy, start the free one, stop it, the bought time is unchanged.
- **Big things in the sky** (a moon, a ship, a giant): look at them from where players stand, at phone size, with every sign on. Ours looked great in the empty picture, and on the phone its face was behind a sign.
- One queue for all titles and one sign at the top. A show that was started by another show stays silent.
- Places come from Config, never from numbers of the first map.
- Hits are checked by the server: a direction of length 1, reach, a little slack for the network (`Hits`).
- Test each: write down speed, gravity, light and boosts, start it, end it, compare. All must be as before. Also stop it in the middle, run the longest one from start to end, and let a player leave while the goal is open.

**A new weather touches more places than you think.** Write the list once, as one table in Config that all of them read. In one game a single weather needed: sky (sides, top, below), haze, light, water color, falling things, sound, sign on the screen with picture and name, boost, color of the things you can get, its place in the day, the money simulation. Each one that is forgotten looks like a bug.
**Two slow changes after each other:** a sky that swaps after 2 seconds compared the new one with the one that was **asked for** last, not with the one that hangs there. The next weather came sooner, and the green sky stayed for good. Remember what is really shown, set it in the moment it is shown, compare with that. Test: start two weathers within one second.
**A clock that can be stopped:** a running clock is an end time, a stopped one is a fixed number. Who moves the end time forward every second instead makes it jump between 0:31 and 0:30 on every screen. One function answers both:
```luau
local function left(): number
	local still = workspace:GetAttribute("Still") -- a number while it is stopped, otherwise nil
	return if still then still else math.max(0, workspace:GetAttribute("Ends") - workspace:GetServerTimeNow())
end
```

**What makes people talk about an event** (seen in popular games, not measured by us):
the whole map changes its look, the maker appears in person as a giant, everybody breaks one thing together, a villain with a story, a concert, creatures that come only now, a gift for everyone who is there, a countdown.
- **Worth building** when you can say in five words what the player **does**. Build-up, one shared task, a surprise, a reward. Only something to look at? Then it is the surprise inside another event.
- **A goal for everybody** grows with each one who really helps, not with those who only stand there, and shrinks when a helper leaves. It never ends by leaving: at least one more hit is needed. Hits count double in the last seconds, so a small server can win too. The prize goes once, to those who helped. `Together` in the ready systems does the counting.
- A festival, not a daily thing. Boosts that are too big or too often make the normal game feel slow afterwards.

- **Games of moving and stopping** ("red light, green light"): half a second of grace plus a short slide for slow connections, and gates on the way, so nobody jumps to the goal. Test with a simulated **fair** runner on a bad line, not only with a cheater. Compare the way to the goal at full speed with the time of the first danger: ours could be won before the first look.
- **Test the impatient player.** Whoever ran off during the countdown was out, and nobody told them. Give a longer start field in the first seconds and one short hint for those who come from the side.
- **Who comes in the middle never saw the start line.** Every rule needs an answer for them: put them on the field, let them watch, or let them join at the next round, and say it.
- **A silent limit looks like a bug.** After the tenth gift nothing came any more, and players reported it as broken. Pay less after the limit, but never nothing (`Falling.pay`).
- **Things that fall:** with the pivot at the bottom a turning gift dives into the ground, and random places lie on top of each other. `Falling` in the ready systems works out both, the same on the server and on every device.
- **Look at 0, 0, 0 while each event runs.** Models that are made in advance stand there in a pile until somebody hides them. Hide them in the moment they are made. `WorldCheck.report(workspace)` lists them.
- Look at big decoration from the **outermost** places where players stand, not only from the middle. It blocks the view and the shots of those at the sides.
- **Add the rewards up** as minutes of normal play, usual and best case. One "small" pay per second turned out to be twenty minutes.
- A chance says 70%? Count what is on the screen after three seconds. Old things that stayed had made it 30%.

**The admin panel**
- Give the panel's scripts only to people with the role, and take them away with it. What can be taken away must not clean up after itself: the panel registers a clean-up function with a client script that stays, and that one calls it when `PlayerGui.ChildRemoved` fires. Test taking it away in the running game, with the window open and in the middle of using it (a free camera freezes otherwise).
- Admin actions are checked on the server like any other message, by user id, and written into a log.
- **"Start this player over"** keeps everything that can be paid with Robux, and makes a safety copy of the save first.

## 3. Errors you don't see yourself
Creator Hub > your game > Monitoring > **Error Report**: errors and warnings of all servers and players, with count, first time and first version.
- Look after every update, and once a week.
- Sort by count. One error with 10,000 is more important than ten with 3.
- Filter by platform. "Only on phones" is a finding.
- Fix the cause. Don't wrap it in a `pcall` to make the list shorter.

## 4. Restart servers without making people angry
Creations > your game > Configurations > **Server management** > Restart Servers.
- Always tick **Restart only servers with outdated versions**.
- **Delay server restart** gives 1 to 60 minutes. Ten is friendly. Rounds longer than that? Take more.
- Players of one server land together on the same new one.
- `game.ServerRestartScheduled` tells your scripts. The starter shows the players a message. Long rounds should save here (`38-CONTINUE-A-RUN.md`).
- Look at the number of players first. Nobody there means nobody is annoyed.

## 5. Rules that depend on the player
Some countries and ages have their own rules, and Roblox tells you per player:
```lua
local PolicyService = game:GetService("PolicyService")
local ok, rules = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
local mayBuyLuck = ok and not rules.ArePaidRandomItemsRestricted
local mayTrade = ok and rules.IsPaidItemTradingAllowed
```
| Ask before | Field |
|---|---|
| Selling a random item for Robux, or for a currency that is bought with Robux | `ArePaidRandomItemsRestricted` (true: not allowed) |
| Trading things that were paid for | `IsPaidItemTradingAllowed` |
| Showing pictures, videos or texts made by players to others | `IsContentSharingAllowed` |

No answer means **no**: hide it and ask again later. Hide the button on the client, and refuse on the server too.

## 6. Other languages
- Creator Hub > your game > Localization > Settings: turn on **Capture text from experience UI while users play**, then turn on the languages you want. Roblox fills empty lines by itself and never writes over yours.
- New text can take days to show up. Faster: Studio, Window > Localization > Localization Tools, turn on text capture and play through the menus. It takes one or two minutes.
- Turn `AutoLocalize` off for names and numbers.
- Text inside pictures is not translated. Keep words out of icons.
- Many languages need more room than English. Leave a third of every button free, or use `TextScaled` with a limit.
- Read the main menu once in each big language, or ask a player who speaks it.

## 7. Badges
- Five new badges per day and game are free (the day changes at midnight GMT). More cost 100 Robux each. Plan ten badges for two days.
- `BadgeService:AwardBadgeAsync(player.UserId, id)` on the server, in a `pcall`, only while the player is there.
- One in the first two minutes, some on the way, one that few people own.
- Write the ids into Config at once, and never make the same badge twice.

## Every week, 15 minutes
Error Report, then the first ten minutes (`37-FIRST-MINUTES-AND-UPDATES.md`), then what players write. Pick **one** thing for the next update.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
