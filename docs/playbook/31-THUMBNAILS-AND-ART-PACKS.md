# 31 · Thumbnails, icons and art packs for other AI models

**Example from our game** (the art pack we gave to ChatGPT, a thumbnail our agent rendered by script, and the icon ChatGPT drew from the pack):

[![The art pack we gave to ChatGPT](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/art-pack.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/art-pack.webp)
[![Thumbnail rendered in Blender by script](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/thumbnail-1.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/thumbnail-1.webp)
[![Game icon that came back](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/game-icon.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/game-icon.webp)

The agent that writes your code is usually not the one that paints best. So your agent makes an **art pack**: a zip with clean pictures of your real models and a text with the rules.
You drop it into ChatGPT, Gemini or another picture model. We did it this way for our own game, and the finished art shows the real monsters, tools and places of the game.

## What Roblox wants (docs, December 2026)
- Up to 10 pictures or videos. **16:9, 1920x1080**. Other shapes get stretched. jpg, png, gif, tga or bmp.
- Keep 2 to 5 thumbnails active and under 3 MB each: Roblox then shows different ones to different players. It is not about finding one winner. Add new ones with big updates, then leave them alone.
- The bottom is covered by the player count. Keep faces and words away from it.
- Icon: square, at least 512x512, often seen at 150 pixels or less.
- Not allowed among others: heavy blood, weapons pointed at the viewer, crosshairs, disfigured faces, gambling, other people's brands, things that are not in the game.
Docs: https://create.roblox.com/docs/production/publishing/thumbnails

## One picture, one sentence
Say it before you make it: *"The crew runs to the light, and something big is behind them."* No sentence, no picture.

**Build**: one hero (big, a third of the picture), one threat or wish, one place, one light. The eye goes face → danger → way out. Two color groups against each other.
Test at 300 pixels wide, grey, for one second. What did you see? If you need a second sentence, take something out.

### Twelve compositions
| # | Name | Picture | Works for |
|---|---|---|---|
| 1 | Too late | hero looks at us, danger behind that they haven't seen | horror, survival |
| 2 | David | tiny player from behind, huge thing in front | boss, RPG, obby |
| 3 | One second before | the jump, the crash, the cut, just before it happens | racing, obby, physics |
| 4 | Before and after | left poor, right rich, one line between | simulator, tycoon |
| 5 | The door | dark frame, light and a secret inside | mystery, adventure |
| 6 | Hands | first person, your tool, your problem | shooter, tools, cooking |
| 7 | Crew | 3 or 4 players, each doing something different | co-op, party |
| 8 | From above | the whole crazy layout like a toy | tycoon, defense, maze |
| 9 | The wrong one | many the same, one odd | detective, hiding, puzzle |
| 10 | Table | your most beautiful things laid out | collecting, cooking, dress up |
| 11 | Quiet place | one small light in a large landscape | cozy, exploring |
| 12 | Face | one strong feeling, almost no background | icon, story |

Make three with **different** numbers, not three of the same.

**Words**: none, or up to three big ones that say what the picture can't. Never the title again, the title already stands below.

## The art pack
```
my-game-art-pack/
  READ-ME-FIRST.md      rules, characters, places, ideas, what to deliver
  0-overview.png        everything on one sheet, numbered
  1-characters/         one thing per file, plain background, front / side / back / three-quarter
  2-places/             the game's real places from a player's height
  3-items/
  4-gameplay/           untouched screenshots: size, light, camera
  5-style/              one or two pictures of the final look, logo with transparent background
```
```console
python tools/gamekit/run.py pack art/ --name "My Game" --out export/my-game-art-pack
```
It sorts your folders, makes the numbered overview, writes the readme with a row for each file, warns about dark, small or cut-off pictures and makes the zip. **Then you fill in the readme.** An empty readme gives pretty pictures of another game.

### Taking the pictures
- One thing, fills 70 to 80% of the frame, plain mid-grey background, soft light. `RayCam` or Blender for turnarounds, 1024 pixels or more.
- For each character a **sheet**: front, side, back, close-up of the face, and next to a player for size.
- Dark creatures: one normal picture so the shape is clear, one in the game's light.
- Hide UI, names, chat and test objects. No player names.
- Most chats take a limited number of pictures at once. Unpack the zip there or upload the overview plus the 3 to 6 files the scene needs. Some tools can't read zips.

### What the readme must say
1. **The game** in two sentences. Age group.
2. **The look**: shapes, surface, light, and what it is not.
3. **Characters**, each: file, what it is, size next to a player, **count of eyes, arms, legs**, colors as hex, light it gives off, how it moves, what must never change.
4. **Places and things** with file names.
5. **Not in the game yet**: never show it.
6. **Ideas** with number, sentence, files to use.
7. **Rules**: one story, one big thing, free bottom, at most three words, no other brands, no blood.
8. **Deliver**: how many, sizes, one at a time.

## Prompts to copy

### First message, any picture model
> I give you an art pack of my Roblox game. Open `0-overview.png` and `READ-ME-FIRST.md` first. Before you draw anything, tell me in your own words: what the game is, how each character looks (number of eyes, arms, colors), and what must not be shown. Then wait.

This one step saves the most time. If the model describes your monster wrong, it will draw it wrong.

### The thumbnail
> Create one 16:9 thumbnail for a Roblox game, 1920x1080 look.
> **Moment:** [one sentence].
> **Hero:** the character from image 1, exactly as shown: [2 eyes, lantern in left hand, orange jacket #D9622B]. Left third, large, looking [where], feeling [what].
> **Threat:** the creature from image 2, same body, same number of arms and eyes, about 3 times as tall as the hero, right side, half in shadow.
> **Place:** image 3. **Look:** same shapes and surfaces as in images 1 to 3: [chunky low-poly, flat paint, no realistic skin].
> **Light:** one warm light from [the fire, low left], cold blue around it. Strong bright outline on hero and creature.
> **Camera:** low, close to the hero, slightly wide lens.
> **Keep free:** the bottom fifth and all corners. **No** text, logo, watermark, frame, UI, extra characters, blood.

### Changing it
One change per message. Say what stays.
> Change only the creature's arms: it has 2, like in image 2. Keep the hero, the pose, the place, the light, the colors and the framing exactly the same.

> Same picture, but the camera is lower and 30% closer to the hero. Nothing else changes.

After four or five edits quality falls. Start again with a better first message and the last good picture as reference.

### Three really different versions
> Give me three different ideas for this game as one-line sentences, each with another composition: danger behind the hero, view from above, and a quiet place with one light. Don't draw yet. Tell me for each which files from the pack you need.

### Icon
> Square game icon, readable at 100 pixels. Only the head of the character from image 1, exactly its shapes and colors, three-quarter view, one clear feeling: [shock]. Fills 80% of the square. Plain background with one soft gradient from [#22304F] to [#4A6FA5]. Bright outline from the top left. No text, no frame, no small details.

**An icon out of a finished thumbnail is not a crop.** A square cut loses the hero or the monster. Take the layers and place them again:
- the face of the big one near the middle, nothing in front of it, the hero small in a lower corner with the whole tool
- outlines thicker than in the thumbnail, or they are gone at 100 pixels
- leave out drops, small sparkles, far things: at that size they are dirt
- look at it at 150, 100, 64 and 48 pixels. Still clear who is who?

### Logo
> Logo for a game named "[NAME]", letters exactly: "[N-A-M-E]". Letters built from [the game's material]. Thick, readable at 200 pixels wide, two lines, one small idea inside one letter: [an axe as the T]. Dark outline all around. Transparent background. No other words.

Check each letter. If the model can't spell it, let it paint the letters' **texture** and set the words yourself.

### Item pictures for the shop, all alike
> Make an icon of the item in image 1 in exactly the style of image 2: same three-quarter angle, same light from top left, same outline thickness, same empty border of 10%, transparent background. One item, nothing else.

Give **the same** image 2 every time. Twenty items one by one, not twenty in one picture.

### Texture that repeats
> Seamless square texture, top view, [mossy stone], painted, low contrast, no light direction, no large single features. The left edge continues at the right edge, the top at the bottom.

Test it 3 by 3 before you use it.

### For models that like short prompts
Subject, look, light, camera, in that order, comma by comma, 40 to 60 words, pictures as references with their strength. Rules like "no text" go into the negative field if there is one.

## Which model
Names change every few months. What stays: choose one that takes **several reference pictures** and can **edit** without redrawing everything.
As read in December 2026: OpenAI's image models take numbered inputs and exact edits, Gemini's image models take several objects and characters at once. Try the same scene in two, compare with your models, keep the better one for the whole series, so all pictures match.

## It looks "too realistic"
One owner's answer to sun rays, blur, dark corners and grass like a photo. Popular Roblox thumbnails are the opposite: flat bright light, plain cyan sky with simple clouds, clean ground in one color, white edge of light, thick black line, soft shadow. Look at ten of your genre before you choose the light.
Take the place and the models from **your** game, not from a stock picture, then clean them up.

## Layers, please
Owners like to move things themselves. Give a layered file with each finished picture: background, each figure, its outline, its shadow, effects, text, each with a name. The Python library `psd-tools` writes PSD files. Say that the outlines are pixels and have no slider.
Following somebody's picture? Take its **idea** (one animal, one golden thing, a clean sky) and build another scene with your own models. Never the same scene again.

## Before you use it
Lay picture and model side by side (`gamekit board`).
- [ ] Right number of eyes, arms, wheels, fingers. Right colors. Right size to the player
- [ ] Nothing that the game doesn't have: other weapons, other places, other characters
- [ ] No strange letters, no logo of others, no watermark
- [ ] Fits Roblox's rules above
- [ ] Clear at 300 pixels and in grey
- [ ] `gamekit thumb` or `gamekit icon`: size, free zones, file size
- [ ] Allowed: your plan with that service lets you use pictures commercially, and nothing imitates a living artist

A picture that is better than the game costs players: they come, look around, and leave. Then improve the **game's light** until it comes close.

## Without AI
A real screenshot is often stronger. Build the scene in Studio: pose the characters, one light behind, one on the face, field of view 35 to 50, fog behind, `ThumbnailPop` light. Capture large, then raise contrast a little and paint the outline light by hand.

## A 3D picture without a picture model
Blender can be driven by a script (`pip install bpy`), so your AI can build, light and render a whole thumbnail from your own models. Every detail is under control, and the next one in the series takes minutes.
1. **One story in one second:** small to big, safe to lost, before to after. Two halves with a slanted white line and an arrow tell it without words.
2. **Block it first:** a tiny render in 10 s. Camera low and wide, hero in the front, danger behind and much bigger than in reality.
3. **Light:** bright from the front, a strong rim from behind, blue sky, ground in one clean strong color. Dark pictures disappear between bright ones.
4. **Real materials:** cloth, skin and stone are not the same plastic. A little roughness and small bumps change everything.
5. **Outlines:** render a second picture in which every object has its own flat color, find the borders between the colors, draw them dark and thick. Characters get a thicker line than things.
6. **Faces big:** eyes and mouth larger than you think. Hands do something.
7. **Text last, as a layer:** at most three words or one number. Heavy font, thick dark edge. The small number small and white, the big one huge and colorful. Never over the eyes, never in the corners.
8. Look at it at 300 pixels, next to five thumbnails of your genre. Not seen first? Change the idea, not the filter.

Use only your own models. The avatar parts of Roblox belong to Roblox and other creators: look up what is allowed before you use them, and don't put them into a public repository.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
