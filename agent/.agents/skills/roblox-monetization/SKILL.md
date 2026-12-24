---
name: roblox-monetization
description: "Plan, build and check fair Roblox passes, developer products, shops, prices and receipts. Use for anything sold for Robux. Creates nothing on Roblox without the owner approving the list."
---
# Sell fairly
Page: `docs/playbook/14-MONETIZATION.md`. Current policy: look it up in Roblox's docs, it changes.

1. What does the game sell, what never? Fit the genre. Write it into `docs/GDD.md`.
2. List: name, price, exact effect, one-time or repeat, icon, where offered. The owner approves the list, once.
3. Build and test each effect with a pretend receipt.
4. Creating products needs the owner's yes. Once each. Ids at once into Config and `docs/PRODUCTS.md`.
5. Receipts: one handler, loaded data, remembered `PurchaseId`, save, then `PurchaseGranted`.
6. Shop: `$roblox-ui`. Price from `GetProductInfoAsync`, too poor and owned states, no popup in the middle of play.
7. Test: each product once, twice quickly, leave while buying, rejoin, already owned.
8. Let `reviewer` read the receipt code.

Never: fake discount, fake timer, hidden odds, pay to escape an annoyance we built in, sale of random items without checking the policy and asking the owner.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
