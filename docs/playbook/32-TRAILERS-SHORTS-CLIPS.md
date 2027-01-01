# 32 · Trailers, Shorts and clips

**Example from our game** (click, then download, for the whole video with sound. Our trailer is 59 s, a shorter cut is easier to watch to the end):

[![Trailer preview](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/trailer-preview.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/trailer.mp4)
[![Short preview](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/short-preview.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/short.mp4)

Three different things. A **page video** shows the true game. A **Short** tells one story to someone who doesn't know you. A **clip** is one moment, raw and fast.

| | Page video on Roblox | Short, TikTok, Reel | Clip |
|---|---|---|---|
| Shape | 16:9 | 9:16, 1080x1920 | what you have, mostly 9:16 |
| Length | aim for 30 s, the upload page shows the limit | start with about 20 s, up to 45 if the story carries it. YouTube allows up to 3 min | 5 to 15 s |
| Sound | music from Roblox's catalog, game sound. **No voice-over, no lyrics** | voice, captions, music you may use | original sound |
| First second | best true moment | something wrong or moving | the moment itself |
| Goal | "I want to do that" | watch to the end, again | send to a friend |

**Roblox's rules for page videos** (docs and help page, December 2026): only real content of the game, no features that don't exist, no better graphics than the game, no filmed people, no "free" promises, no ads for other things.
Text from your UI, logo, cuts, camera moves and light color work are fine. Three uploads a month are free and **rejected ones count**. We also hit a limit of 100 MB. Some devices show the picture instead. Check the page before you render: https://create.roblox.com/docs/production/publishing/thumbnails

# Plan

## Stories that work for any genre
| Name | Shape | Example line |
|---|---|---|
| The rule | rule → somebody breaks it → result | "In this village nobody opens the door after nine." |
| The number | 1 → 10 → 100 → too much | "Level 1 bridge. Level 100 bridge." |
| The mistake | "I thought ... " → it goes wrong → worse | "I thought the small car was the slow one." |
| The question | question → two wrong tries → answer half shown | "Can four people carry a piano up this?" |
| Two players | one says, the other does the opposite | "I said LEFT." |
| Secret | normal place → tiny detail → what is behind it | "Nobody asks why this shop has no back wall." |
| Build | empty → fast → finished → something destroys it | |
| Developer | "a player asked for ..., so I made it" → test → chaos | |
| The wrong friend | a friend next to you, the same friend far away, something is off | "If your friend waves from the trees, count again." |
| Nothing happens | calm, calm, calm, small wrong thing | good for cozy and horror |

The last line leads back to the first, so the video loops without a visible end. One story. No list of features. End on the moment, not on "play now".

## Page video by genre, about 25 s
| Genre | 0 to 3 s | then | end |
|---|---|---|---|
| Horror, survival | safe light, one sound | one glimpse, run, door shuts | name on black, one last sound |
| Simulator, tycoon | tiny start | speed up through 5 stages, each to a beat | the ridiculous end |
| Obby, racing | mid-jump, mid-crash | 6 best places, one near miss | the finish just out of reach |
| Fighting, shooter | first hit | three styles, one big move | two players face each other |
| Cozy, roleplay | a morning, a door opens | small tasks, friends arrive | lights go on in the evening |
| Puzzle | the thing that shouldn't work | it works | the next, stranger one |
| Party | chaos | four rounds, four fails | everybody falls |

## Shot list
```
#  Length  Picture                                   Camera              Sound       Why
1  1.2 s   cup slides off the table by itself        still, low          cup, hum    hook
2  1.8 s   player turns round                        push in, slow       steps       who
```
Every shot has a **why**. No why, no shot. Change size between shots: far, middle, close. Never two the same after each other.

# Film

## In Studio, by script
`tools/client/Film.luau` (in a game made with `gamekit new`: `src/client/Kit/Film.luau`) moves the camera along paths you write as data, hides the UI and leaves the game alone. Only use it in Studio or for the owner.
```luau
local Film = require(path.to.Film)
Film.play({
	{ time = 3, from = { Vector3.new(0, 4, 40), Vector3.new(0, 6, 0), 40 }, to = { Vector3.new(6, 3, 22), Vector3.new(0, 7, 0), 32 } },
	{ time = 2, frame = workspace.Boss, side = Vector3.new(1, 0.2, 1), fill = 0.7, drift = 2 },
})
```
A shot is position, look point, field of view. `frame` measures the thing itself and fills the picture with it, so a giant and a mouse both fit.

Two more kinds of shot (calculated in `Shots.luau`, tested outside of Studio):
```luau
Film.play({
	-- fly behind a bullet: slow out of the barrel, fast, a breath before the hit
	{ time = 3.5, path = { muzzle, Vector3.new(8, 3, -200), target }, thing = bulletModel, floor = 2 },
	-- look through a scope: search, rest on one, go on, lock on the last
	{ time = 6, eye = head, looks = { { 0, Vector3.new(-40, 2, -300), 16 }, { 1.2, deer, 9 }, { 2, deer, 9 }, { 4, boss, 4 } } },
})
```

## With the free camera
`Left Shift + P` in a playtest, also in the live game for the owner and editors. WASD to fly, E and Q for up and down, wheel for zoom, Z and C to tilt, Shift for slow. `Ctrl+Shift+G`, `C`, `B`, `N` hide the different kinds of UI and names.

## Camera grammar
- Long lens (field of view 20 to 35): big things look big, calm, film-like. Wide (80 to 100): speed, narrow rooms, comedy.
- Eye height or lower for heroes. From above for plans and loneliness.
- One movement per shot: push, slide, circle, rise or still. Start before the cut and end after it, so it never begins from zero.
- Something close, something middle, something far in the picture gives depth.
- Move the camera **past** things. Check the path for walls and leaves.
- Follow with a small delay. Perfect tracking looks like a machine.
- Stay on one side of two people, or they seem to change places.

## A scene like in the cinema
What one owner sent back, again and again, until the trailer was right. Taste, but you will hear the same:
- **A fast cut of 30 seconds with big words "looks sloppy".** Almost no text. Slow where the player should look at the world, fast where something happens.
- **One action from start to end, without gaps:** walks up, looks at the weapon, eye to the scope, trigger, the bullet on its way, the hit. Then the reward, then the world, then a little real play, then the name.
- **The walk is short.** Two seconds, nothing in the way, nothing covers the figure.
- **Look for the prey.** A scope that stands on the target at once tells nothing. It searches, rests on something harmless, goes on, finds it, locks on.
- The view through a scope looks like the one **in your game**. Same glass, same cross, same zoom number.
- Hands never go through the thing they hold. Look at the hold from three sides before you film.
- Switch off for the film: names over heads, hints, chance events, particles that belong to the normal game and not to this picture.
- A normal sunny day first, the special weather as **one** part. Otherwise nobody knows what the game looks like.
- Slow zoom (1.0 to 1.1) over normal play gives it life. Recordings that are made slower or faster bend particles, better film it again.
- **Step through every cut,** picture by picture, three before and three after: jumps, an outline that flashes, a half finished effect.

## Recording
- Real players or friends look alive, scripted figures don't. Give them a task, not a pose.
- Record far more than you need: 5 to 10 tries per moment. Keep 2 s before and after.
- OBS on the PC: 1920x1080, 60 pictures per second, quality before file size. For vertical film with room left and right.
- Studio recording by tool gave us 1456x816 at 30 fps. Wait 3 to 5 s after the start, run nothing else, look at the file afterwards.
- **Check every clip at once:** `gamekit clip take1.mp4 take2.mp4` names doubled pictures (stutter), parts that stand still, black parts and broken files.
- Don't save a recording again "with 30". Studio's are a little over or under 30, and every correction doubles a picture or loses one. `gamekit video` takes such clips picture by picture.
- First use up every window that opens only once (gift, tutorial, news), or it pops up in your best take. Look at the file size of each clip at once: almost nothing means the recording failed.
- Highest graphics setting, no names, no chat, no admin buttons, no error text.
- Record game sound alone as a second pass. It saves the mix.

# Edit

## With gamekit
Write the cut list as data, then one command:
```json
{ "size": [1080, 1920], "fps": 30, "music": "music.wav", "music_db": -20, "voice": "voice.wav",
  "shots": [
    { "file": "clips/door.mp4", "start": 3.2, "length": 1.4, "x": 0.4, "zoom": [1.0, 1.12] },
    { "file": "clips/run.mp4", "start": 0.5, "length": 1.1, "x": [0.3, 0.6], "effect": "punch" } ],
  "captions": [ { "at": 0.1, "end": 0.9, "text": "NEVER open", "color": "#FF5A4F", "key": "NEVER" } ] }
```
```console
python tools/gamekit/run.py video cut.json --out export/short.mp4 --stills
```
`x` is where the crop looks in a wide picture, 0 left and 1 right. Two values pan. `zoom` moves in. Effects: `punch`, `flash`, `shake`, `fade`. The music gets quieter under the voice, loudness lands near −14 LUFS.
More for a film scene:
```json
{ "size": [1920, 1080], "bars": 2.39, "music": "song.wav", "music_at": 21.5, "music_start": 11.8,
  "sounds": [ { "file": "sfx/step1.wav", "at": 0.3, "db": -20, "pan": -0.2 }, { "file": "sfx/shot.wav", "at": 12.02, "db": -3 } ],
  "shots": [ { "file": "walk.mp4", "start": 0.9, "length": 2.3, "effect": "fade" }, { "file": "lake.mp4", "length": 4, "dissolve": 0.2 } ] }
```
`bars` are black bars for a picture of that shape. `sounds` lie at a second of the video. `music_at` is when the music begins, `music_start` which part of the song. So its big hit lands on your cut: start = second of the hit in the song minus (second of the cut minus `music_at`).
`dissolve` lets a shot melt out of the one before, both keep moving.
`--stills` writes one picture per cut and a contact sheet. **Look at that before you render the whole thing.** For hand work: DaVinci Resolve (free) or CapCut, check the license of its music and effects.

## Rhythm
- Short: a cut each 1 to 1.5 s, faster toward the end, then one long shot. Calm games: 2 to 4 s are fine, and stand out.
- Page video: cut on the beat. At 96 beats per minute a bar is 2.5 s. Big things on the first beat.
- Cut **on movement**: from a swing to a hit, from a turn to what is seen.
- Leave a gap of silence before the biggest moment. 0.3 to 0.5 s.
- Transitions: 95% straight cuts. One whip or flash where it means something.

## Captions
1 to 3 words at once, in time with the voice. Heavy rounded font, about 95 pixels high at 1080 wide, white, black outline 10 to 12, soft shadow, **one** colored key word. Middle to two thirds down: the lowest fifth and the right edge are covered by buttons. Small pop of 0.08 s.
Word times: `faster-whisper` or `stable-ts` (page 18) give a start and end per word. Read them once, names come out wrong.

## Voice
Own voice beats all others, also with an accent. Computer voice: `kokoro-onnx` runs on your PC, check the license of the voice too. Short sentences. A pause before the word that counts. Speed 1.05 to 1.15.
Never copy the voice of a real person.

## Sound
Order of loudness: voice, one hit per cut, music, room. Music 12 to 18 dB below the voice.
**A scene without music, only with sounds, feels like cinema.** It needs many: our 20 seconds had about 200. Go through the picture and ask what moves:
- feet on **this** ground (grass, then wood), cloth and strap with every step, hands on the tool, its small clicks
- looking through the glass: the world gets dull and far, breath and heart get close. At the trigger everything goes quiet
- a shot: crack, body, low push, then the echo from far away three times, each later, softer and duller. The shell falls a second later
- flying with something: wind that rises, and a short whoosh for each thing it passes, left and right in turn
- a big moment begins 0.8 s **before** it: a sound that grows, then the hit
Quiet steps next to a loud shot: make the loud ones softer, not the quiet ones louder. The AI can only measure it, a person has to listen with headphones.

A low hit under big cuts, a rise before them, the real sound of the thing you see. Music only with rights: Roblox's catalog **for Roblox**, YouTube's audio library for YouTube, or your own. A song from Roblox's catalog is not automatically allowed on TikTok.
**Same film, other song** (one version for Roblox, one for YouTube or GitHub): look for a free song whose bars fit your cuts. Cuts every 2.77 s, a song at 165 beats per minute has two bars in 2.91 s: play it 5% faster and every cut lands on a bar. Up to 8% nobody hears.

# Upload

| | Title | Rest |
|---|---|---|
| Short | says the start of the story, not the game's name: "Never open this door" | name of the game in the first comment and in the description, 2 or 3 tags |
| Page video | none | first picture must also work as a still |

- AI pictures or voices that look or sound like something real must be marked on YouTube. Clearly unreal game scenes don't. Read the rule on upload.
- **AI video** (Veo, Sora and others) is **not** allowed as the page video, since it isn't your game. For socials it can make a hook, but people who come and find another game are gone in a minute. Better: use it to plan a shot, then film it for real.
- A prompt for that: *camera + who + what they do + where + look and light + sound*, one action per clip of 4 to 8 s, your real screenshot as the first frame.

## Look at the numbers after 48 hours
- **Kept watching vs swiped away**: the first second. Below about 65% kept: new first shot, same video.
- **Average watched**: below 80% in a Short of 20 s: where does the curve drop? Cut that part.
- Views count starts and repeats, so they say little.
- Visits to the game that day compared with a normal day. That is what counts.

**What our first Short taught us** (one video, so a hint and no law): 38 s was too long, the average viewer left a little after the middle. The next one got 20 s, a stranger first second and a title that asks a question instead of praising the game. A third of the watch time came from TVs: captions must be readable from the sofa, and the picture must work without touching anything.

A Short can have its own cover: YouTube Studio, Content, Shorts, edit, Thumbnail, 2160x3840. We could only do it with a verified account (December 2026).

One evening of filming gives 5 to 10 Shorts: same material, other first shot, other story. Post them over two weeks. Keep the shape that worked and change the content.

## Final check
- [ ] First frame is not black, not a logo
- [ ] Makes sense without sound, and with closed eyes
- [ ] No names, chat, other games or brands
- [ ] Everything shown exists in the game
- [ ] Loud enough, not distorted, checked on a phone speaker by a person
- [ ] Page video: length, size, no voice, music allowed

## What our own Shorts taught us
Three Shorts are few, so take this as a hint and measure yours.
- **About 20 seconds** were watched almost to the end by those who stayed. Twice as long: a bit more than half.
- **The first second decides** if they swipe. Show the whole idea in the first frame, with something moving. Story and voice only help those who stay.
- **Views come in waves,** with quiet hours between. Don't delete or change it because it stands still for a while.
- Compare the same three numbers each time: stayed instead of swiped, average part watched, shares. Views alone say little.
- One moment of the game per Short. If you can't find one, that says something about the game.

<!-- nekokit -->
```text
          z Z
 /\_/\___
( -.- )__)___)~   NekoKit, github.com/zielonyxiom/NekoKit
```
