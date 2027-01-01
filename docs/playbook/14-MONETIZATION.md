# 14 · Earning fairly

Decide in `GDD.md` whether the game sells anything, and what it never sells.

## What fits which game
| Game | Usually fits | Usually hurts |
|---|---|---|
| Simulator, tycoon | multipliers, auto, extra slots, cosmetics | selling the only way forward |
| Round based, versus | skins, effects, emotes | power that wins rounds |
| Co-op | revive, helper, skins, starter pack | locking a friend out |
| Obby | skip stage, trails | checkpoints for money |
| Hangout | outfits, houses, vehicles | constant popups |
| Horror | revive, skins | breaking the mood with offers |

## Rules
- Free players can reach the end. Money saves time or looks good.
- Exact thing, exact price, exact effect, before the click.
- Price on the button from `GetProductInfoAsync`. Prices can differ per player.
- No fake "was 999". No timer that restarts. A thing sold as limited really leaves on its date.
- Paid random items: don't. If you must, read Roblox's current policy, show the odds, respect regions where they are blocked.
- Offers show in calm moments and in the shop, never over a fight or the tutorial.
- Small, clear starter offer. A few price steps. Not forty buttons in one heap: one large offer first, then sections.
- An offer on the HUD is small, sits at the edge and goes away while the main action runs.
- Thanks for a purchase comes when the server has granted it, never when the Roblox window closes. The player may have cancelled, or it is still on its way.
- **Test every gift and paid item against what a player already owns, at each stage:** first hour, middle, late. Tie rewards to the player's own income ("20 minutes of what you earn"), not to a fixed amount or multiple, or a late player pays and gets nothing useful. (From a money simulation, not confirmed in a running game yet.)
- **Playing while away from the keyboard** (a held button, an auto clicker) must not beat real play. What worked: after 10 seconds without moving the aim only a fifth of the gain, and all of it again with the first move. A line says so. One formula for server and client.
- One-time buys are hidden once bought. What was bought survives rejoin, death and updates.
- A revive offer also has a free way: a friend, waiting, or a restart.

## Making products
1. List with name, price, what it gives, icon, one-time or repeat → owner says yes to the list.
2. Build and test the effect **before** the product is created.
3. Create once. Write ids into Config and `docs/PRODUCTS.md` at once. Never create them again: duplicates can't be cleaned up nicely.
4. Buy each once with a test receipt: arrives once, saved, works.

**Taking a paid thing out** is one step with five places: shop card, text of bundles that contained it, gifts, the sale switch on Roblox, the test list. Miss one, and somebody pays for nothing. Those who bought it keep it or get something of the same worth.

**Pictures of passes and products** are cut to a circle. Keep the thing inside about 80% of the radius.

## Friends and members
Rewards for playing with friends are allowed when both sides win and nobody has to spam. Roblox has its own invite prompt, use that.
Membership benefits: check the current name and API in the docs, they were changed in 2026.

## Watch after launch
Share of players who buy, first item bought, where they stop, refunds, complaints. Complaints beat charts.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
