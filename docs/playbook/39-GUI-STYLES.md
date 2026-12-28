# 39 · GUI styles: rebuild a look from screenshots

Ready styles with code and pictures are in the kit under `gui-styles/`: https://github.com/zielonyxiom/NekoKit/tree/main/gui-styles
From the kit, `gamekit gui` lists them and `gamekit gui <preset> <game folder>` puts one in.
Rules for every screen stay in `08-UI.md`. This page is about taking a look apart and building it again as your own.

## What you may take
Layout, sizes, order, contrast, the way a button is built: yes. Icons, art, characters, logos, names and texts of the other game: no. Draw your own. Screenshots stay out of a public repository.

## Take it apart by measuring
1. **One scale.** Find something that shows up on several pictures, for example a hotbar slot, and check that it has the same size. Then all numbers fit together.
2. **Sizes** of window, head, gap, card, button, corner, line. Read them in pixels, don't guess.
3. **Read colors down a column of pixels**, not one spot. That shows the gradient, the light rim, the dark foot and the line, layer by layer.
4. **Zoom 4 times** into one button, one card and one window corner. Most of the look is in the 3 to 8 pixels at the edge.
5. **Fonts.** Compare letters with the Roblox fonts. Often it is Source Sans or Builder Sans in the heaviest weight with a line around it. No match? The Creator Store has many Google fonts as font families, for example Barlow and Work Sans. `Font.new("rbxassetid://...")` takes them.

## Build it in layers
A shiny card from back to front: glow, foot, line, face with gradient, darker sides, rays or pattern, rim, picture, words, button. Each layer is one Instance. If it looks flat, a layer is missing.

- Keep colors in one file, building blocks in a second, screens in a third, motion in a fourth.
- `UIStroke` with `BorderStrokePosition` Inner and a `UIGradient` with transparency makes the light rim.
- Pack icons on sheets of 1024 with `ImageRectOffset`: 16 icons are one upload. Icons that are shown big need their own picture (`08-UI.md`). Repeating patterns need their own file.
- Draw icons at the size of the sheet, but look at them at the size of the HUD. At 74 pixels the outline must still be 3 wide.
- `UIShadow` makes the soft shadow below a window, the colored glow around a card and the dark inside of a well. No blurred pictures needed.
- The Robux sign is a letter: `utf8.char(0xE002)`.

## Bring it to life
Put all TweenService moves in one file and use the same few everywhere: open and close, the content one by one, hover, press, tab, toggle, slider, count up, coins flying to the counter.
- Move a `UIScale`, not the size. AnchorPoint 0.5, 0.5, or it grows from the corner.
- A window that opens covers the button below the mouse, and the button never hears that the mouse left. Let it go by code, or it stays big.
- Only one thing open at a time: a window closes the backpack and the panels, and the other way round.
- Screens in StarterGui are copied a moment later. Wait for the copy before you build your own, or everything is there twice.

## Check it
- Your screen and the reference side by side, same crop, same size. Look at one thing at a time: position, then color, then edge.
- Phone 844x390 as well. A panel that fits on a PC covers the numbers on a phone.
- `gui-styles/preview` draws plain Luau screens without Studio. It is good for layout and color. Fonts, input and speed still need Studio.

## Make it better, not only the same
Fill empty states, show progress inside the bars, give each window a fitting icon, make the one useful button loud, and add phone sizes. Then change the head colors and the icon set, or it still looks like the other game.

## Let your AI redo your GUI
1. Safety copy (`gamekit backup`), and a picture of **every** old screen. Write down what each button does.
2. Show the look you like: two or three screenshots, and what you like about each.
3. One screen first, the shop or the HUD, next to the old one at the same size. Go on only after your yes.
4. Then colors, buttons and motion into shared files, and the other screens from them. Functions stay, only the look changes.
5. Turn the old screens off, not away, until everything was clicked once on PC and phone.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
