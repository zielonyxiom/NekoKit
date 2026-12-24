# 22 · A website for the game

Only when it has a job: a page to link in videos, a press page, a wiki, patch notes. The Roblox game page comes first, that is where players press Play.

## Before the first line
1. **One goal** for the page. Almost always: press Play. Everything else is smaller.
2. **Who and where from**: mostly phones, mostly from a video. The first screen must work at 390 px wide.
3. **Real material**: screenshots from the real game, the real logo, the real icon, one short real clip. No invented reviews, player numbers, awards or "as seen on".
4. **Two or three references** (skill `$roblox-references`), and what exactly you take from each.

## Tool
Use the design skill [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) (MIT). It picks a layout, writes text and checks the result in a browser:
```console
npx skills add Leonxlnx/taste-skill --skill design-taste-frontend
```
It is made for web pages. For Roblox UI use page 08, where buttons, safe areas and thumbs work differently.

## Structure that works for a game
1. First screen: name, one sentence, **Play on Roblox**, picture or clip of the best moment.
2. Three moments from the game, each one picture and one line. Not three icon cards with features.
3. What is new, with a date.
4. Questions players really ask.
5. Second Play button. Contact, credits, privacy if you collect anything.

## Look
- Colors, font mood and materials come from the game (page 05). The page should be recognizable without the logo.
- Things agents always do, so don't: purple gradient, glass cards, three equal boxes, a badge above every headline, glowing blobs, emoji as icons, fade-in on every block.
- One strong idea, for example a trail through the map as you scroll, beats ten effects.
- Text: short, concrete, true. "Chop wood by day, don't get caught at night" and not "An immersive experience".

## Build
- Plain HTML, CSS and a little JavaScript is enough for one page. A framework only for many pages.
- Pictures as WebP or AVIF, with width and height, the first one under 200 KB. Clips muted, short, with a still picture. Nothing heavy before the first screen.
- Works with keyboard, visible focus, text contrast at least 4.5 to 1, `prefers-reduced-motion` respected, alt texts.
- `<title>`, description, share picture 1200 x 630, favicon. Test the share picture by sending the link to yourself.
- Many players are children: no tracking, no forms for names, mail addresses or passwords, no login that looks like Roblox. Never copy Roblox's look or claim to be official.
- Use the Roblox name and logo only as their brand rules allow. Look them up.

## Check, with pictures
Open it with the browser tool (Playwright MCP). Look at 390, 768 and 1440 px, top to bottom. Click every link. Look at the console. Then list the three weakest spots and fix them, twice.

## Put it online
GitHub Pages, Cloudflare Pages or Netlify are enough. Going online is public: **ask the owner before the first publish** and for a paid domain. Keep the site in its own folder `website/` or its own repo, never inside the folder that Rojo syncs.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
