# 12 · Our mistakes, so you don't repeat them

From three real Roblox projects made with AI agents. Each row: what happened, why, the rule. Your own game keeps its own list
in `docs/MISTAKES.md`. Add a row the moment something goes wrong.

## Direction and teamwork
| What happened | Why | Rule |
|---|---|---|
| First game was scrapped: the look was called very bad | Systems were built before a style was shown | One finished test scene and an owner's yes before mass production |
| Second plan was rejected as too complicated | The plan was written for developers, not players | One sentence, one verb, one page |
| Models went from too blocky to too smooth before they were right | "Low-poly" meant different things to owner and agent | Agree on a picture, not on a word. Try it on one model |
| Many things were built at once, all half good | Speed looked like progress | One element at a time, polished, then the next |
| The first renovation of an old game was rejected | The old map was polished before anybody asked if it was the right map | Plan first: loop, first five minutes, map size, screen. Then build |
| Feedback list came back with the same points again | Points were lost in a long message | Every point gets its own checkbox and a proof |
| One icon was fixed, twenty others had the same fault | Feedback was read as a single case | Feedback on one is a rule for all of its kind |
| An agent stopped a playtest the owner was in | It didn't check the state | Check Studio's state before each action |
| The owner had joined our own test, it was nearly stopped under them | "I started it, so I may end it" | Look for a person's input before you stop any test |
| Owner pressed Play while code was half edited | Several edits over minutes | Prepare the edit, then write it in one go |
| The place was closed and work was nearly lost | Not saved for hours | Remind the owner to save after each batch. Keep code in git or files too |
| Extra Studio windows made the PC crawl | A second one was opened for a test | One Studio window, unless the owner agrees |
| Work was built against an old agreement | Shared docs were not read again | Read `DECISIONS.md` and the module right before wiring |
| The person was asked for things already answered | Answers stayed in the chat | Write each answer down at once |

## Models and world
| What happened | Why | Rule |
|---|---|---|
| 371 props stood inside each other | Placed by number, never looked at | Overlap check after placing, look from four sides |
| 223 trees and stones were floating | Terrain changed afterwards | `WorldCheck` after every terrain edit |
| Flickering signs and trims | Faces on the same plane | Offset 0.04 to 0.05, run `Audit` |
| Invisible walls around caves and huts | Joined shapes had simple collision | `PreciseConvexDecomposition`, and **walk in from outside** |
| 4,700 tree parts made the game heavy | Every leaf block was its own part | Join by color, copy the same model |
| Studio crashed while joining shapes | Too many cuts in one call | One or two models per call, save first |
| All shops looked the same | One template, other sign | Own shape, color, seller and goods each |
| Weapons looked like sticks | Detail only in the color | Bevels, straps, rivets, bent handles |
| The best weapon looked like the first one | Only numbers changed | Better = bigger and a new silhouette |
| Wood looked like bricks | Plank texture on thin parts | Fine grain on thin wood |
| Carried cargo stuck through the truck cab | Never checked while loaded | Check each state: empty, full, moving, turning |
| Wolves looked bad however often they were animated | Weak rig and gait | If it can't be made good, take it out |
| Models had good fronts and empty backs | Only one camera | Turnaround picture of every model |
| 18 finished stands were gone after joining their parts | A script destroyed the originals, Undo didn't bring them back | Copy the original outside the place first |
| A mesh would not take its picture ("No asset content representation found") | `MeshPart.TextureID` refused an id that works elsewhere | Put it into `SurfaceAppearance.ColorMap` |
| Every level of an upgrade looked the same, although the code changed the color | The part was a mesh with a picture, and the picture covers `Color` | One picture per level, or no picture there. Look at all levels side by side |
| Side faces were missing on many plates, the front picture looked fine | The soft edge was wider than the corner was round, the outline crossed itself | `gamekit mesh`: open edges per part must be 0 |
| Drops and tools hung in the air next to 19 of 60 characters | Placed by guessed numbers, checked by picture | Place with a ray or nearest point, then `gamekit mesh --loose` |
| Glowing eyes sat in the neck of some characters | Placed at a fixed height, and those bodies were taller | Place by the joint. One row with all models finds the misfits in a minute |
| The round logs of a wall came through a ladder | It stood on the planned line of the wall, not on its real surface | Cast rays at the real wall, several along the ladder, and stand off by the nearest hit |
| Wings cut through the chest, only while moving | Looked at in the resting pose only | Render every model in a moved pose too |
| The far end of a long map was missing, things there seemed to float | Streaming sends only 1,024 studs around the player | Count the parts per area on the client from the spawn |
| The finished map was empty | The script that builds it was damaged by an edit and ran again | Copy and checksum before the edit, build into a new folder, then swap |
| Dark streaks on a flat ground piece | Shade per vertex on one big face | Build it from rings |
| Props hung in the air when the model opened | Looked at closed only | Each prop touches its own piece, look at it open |
| Pale glowing parts were just white | Neon pushes color channels above about half to full | One channel at 0.2 or less, pale shapes without Neon |
| Auras became a wall of light | Judged on one model alone | Judge in the fullest scene, one size and one strength number for all |
| New effects looked cheap next to each other | One shape in many colors | An own silhouette for each family, judged on the real background |
| A light beam was not to be seen by day | High `LightEmission` in front of a bright sky | 0.1 to 0.4, solid edge, color instead of white |
| A cloud on the horizon was pale | Haze covers flat pictures too | In front of the haze, and smaller |
| The first explosion had no picture | It was drawn for the first time in that moment, preloading was not enough | Keep the sheet on the screen before, one point small and nearly clear |
| Painted models looked washed out | Shiny parts mirrored a bright sky | `Reflectance` 0, light grey part color |
| Uploaded models looked grey and dull | The importer set the part color to grey, it multiplies with the painted colors | Part color white, check one upload before the rest |
| Parts of the light model sat in the wrong place | Removing hidden faces moved the middle of the mesh | Place by the positions of the light file itself |
| "That hole is hidden inside the body": two of three could be seen | Guessed, not measured | An open edge is a fault until about 40 directions show that nobody sees it |
| 8,900 triangles instead of 6,000 | Many tiny round things in full detail | Look at triangles per part, small things get 5 to 8 sides |
| Colors were gone in the exported file | The program left out vertex colors that no material used | Read the exported file back (`gamekit mesh --colors`) |
| An item was black in one picture | Pictures were rewritten while the render read them | First draw, then render, never both at once |
| Generated hair had a white head inside, or crumbs in the air | Looked at from one side, without the head | Front, side, back, on the head. Remove loose pieces |
| Shapes cut with `IntersectAsync` had gaps | The result keeps the middle of the first block, not its own | Read the middle of the result (`ExtentsCFrame`) and place it by that |
| Repairs on the map were gone after the start | A script builds that part anew each time | Look for builders first, change their numbers |
| An old map looked like ten games | About 1,500 different part colors | Count colors, then one palette over everything (`27-COLOR-AND-GRADIENTS.md`) |
| White looked grey | The standard tonemapper makes bright colors softer | For a toy look try `ColorGradingEffect` with the preset `Retro`, then turn the light down a little |

## UI
| What happened | Why | Rule |
|---|---|---|
| "Sloppy", twice for the same model | We added detail each time | Take things away, better shape, better texture, then show it |
| Testers pressed "shoot" to zoom | The button showed a crosshair | Picture of what it does, plus one word |
| "Select all" could sell the rarest things too | It took every row | Rarest and favorites only by a single tap |
| Turning 3D models in item cards looked buggy | Many `ViewportFrame`s with fake shadows | One still picture per model, shadow baked in |
| Window titles lay under Roblox's own buttons on phones | Tested in a small window, not in the emulator | Emulator, `TopbarInset`, `UiCheck` |
| Marks stood beside their target on notch phones | Two screens with different zero points | Add the offset of the safe part |
| The main upgrade button had no controller key, for three versions | The controller test only looked at windows | A table of all HUD buttons with key, touch and controller |
| Nobody saw a button in the world | Prompts of other things beside it took its place | Test it in the fullest scene, repeated actions go on the screen |
| Clicks sounded a quarter second late | Roblox had unloaded the sound | Keep one silent copy (`Sounds.luau` does) |
| Icons were blurry on the reward screen | A small cell of a sheet was stretched | Own picture of 1024 for each icon that is shown big |
| Icons were sent back three times | "Similar" was judged by eye | Measure lines, tones and gradient of the reference first, compare enlarged side by side |
| Item cards touched each other, six in a row | As many as fit | Four in a row, a gap you can see, also on hover |
| Popups, goals, prompts and talk on top of each other | Every feature showed itself | One gate decides (`Stage`) |
| Icons off center or cut off, many times | Placed by eye | Measure centers, use measured outlines (`Outline`, `Icon`) |
| Words overlapped in rows | `TextBounds` used for layout | `UIListLayout` with automatic size |
| Buttons grew sideways on hover | Anchor in the corner | Anchor 0.5, 0.5 |
| Phone screen was full of huge elements | Same scale as PC | Scale per device, check by picture |
| PlayStation icons on a PC | Took the last input, even from an idle controller | Ask for the device, show its own pictures |
| Prompt jumped around with an animated body | Hung on the hand | Fixed place, eye height |
| Prompt never appeared | Its point was off the screen | Same rule |
| Same key closed the menu and started something else | Two listeners | The focused screen takes the input alone |
| Menu didn't fit on small windows | Tested at 1080p only | Check all sizes in `08-UI.md` |
| Loading screen ended, the world was missing | "Loaded" is not "drawn" | Wait for drawn triangles, with a time limit |
| UI sometimes didn't appear at all | One late object stopped the start | `Safe.start` for each part |
| A menu slid out and never came back | Its resting place was kept in a table with weak keys, and the entry vanished. Two of our own GUI presets had this | A normal table, cleared on `Destroying` |
| Previews stopped following the equipped item | The open pictures were kept in a table with weak keys too | A normal table, cleared on `Destroying`. Test by changing the value while the window is open |
| Full pictures left a gap on phones with a notch | Sized by the camera's `ViewportSize` | Take the size from a ScreenGui that covers the screen |
| Big titles were small in Studio, but right in our own preview | Roblox stops at `TextSize` 100, the preview did not | A `UIScale` on the label for bigger words, and the preview fails above 100 now |
| Long items were tiny in their slots, others hung out | One guessed size for every picture | Measure the visible pixels, turned as shown (`gamekit slot`) |
| A fine dot pattern came out as big blobs | `ScaleType.Tile` together with an `ImageRectSize`, even one as big as the whole picture | A pattern gets its own file and no `ImageRectSize` |
| Menus were empty after a player got a new body | Setting `player.Character` again cleared the folders in PlayerGui | Screens sit directly in PlayerGui, or in a ScreenGui there, with `ResetOnSpawn` off. For old folders: `StarterGui.ResetPlayerGuiOnSpawn = false` |
| The result of the last match opened over the next one | It waited for an animation, and nobody told it that the match had started | Give each waiting window a number, and drop it when the number is old |
| The screen stayed black between two menus | The code behind the cover had an error, so nobody took the cover away | Run it in `task.spawn`. The cover always opens again |
| The match began, but the locker lay over it | The server's call came while the player had a window open | A call from the server waits until nothing moves, then closes every window first |
| Buttons gave things that did not exist | Example answers were still in a real game | Without a handler a button says "not open yet". Only the server gives |
| A chart showed more than 100% | Tutorial steps were renamed, old players stayed under the old names | New meaning, new number |
| Pop-ups could not be clicked in first person | The camera script locked the mouse again every frame | `Kit/Mouse` until the answer is there |
| Taps landed on the wrong button | An invisible touch area lay above its neighbor | Bigger areas go under the neighbors |
| After a shake, a button did the job of another one | Motion and clicks used the same attribute name for two things | Each module has its own attribute names. Click a few hundred buttons by script, a person does not find this |
| A rebuilt style looked flat, although every place and color was right | Only the lines were copied, not the light around and inside them | Lay a small piece of both pictures side by side, four times as big, and compare edges, light and icons |
| Buttons on a 3D window ignored the mouse | The part that carries the `SurfaceGui` had `CanQuery = false` | That part needs `CanQuery = true`, the gui `Active = true`. Click it with the real mouse once |
| The X of a 3D window worked only sometimes | A closed window, or an empty part of another one, still lay in front with `CanQuery = true` | Only open windows with buttons get `CanQuery = true`, and a front part is no bigger than what it shows |
| A closed 3D window still caught the mouse | Its part stayed in front of the camera | When it starts to close: `CanQuery` and `Active` off, and move the part away (our fix, not played yet) |
| A new player saw a goal bar, a card, an order list and messages at once | Each feature explained itself | One line with the next step, the rest only when asked for |
| A new version of a GUI was refused as "the wrong one" | It was built from zero, nobody could recognize the old one | Start from the real files, and show old and new side by side before building the rest |

## Play
| What happened | Why | Rule |
|---|---|---|
| Aim missed because the camera shook on every hit | "More juice" | Scripts never move the aim |
| Tutorial was far too fast | Timers instead of waiting for the player | Each step waits for the action |
| Players didn't know who a named person was | Name used in a goal before meeting | Introduce, then use |
| Doing nothing at night was safe | Danger only met active players | Danger comes to everyone |
| Near the fire the night felt harmless | Safe place had no signs of danger | Eyes, steps and sounds stay near |
| Built houses had no use | Built for looks | Show the benefit before building |
| Same swing over and over | One animation | Three or more, shuffled |
| A great camera scene became annoying | It came on every big move | One shared cooldown, three versions, never the same twice in a row |
| A player stood right in front of the scene's camera | Only the hero was placed | Hide who is near the lens or in the line, show them again after |
| Monsters slid, or walked through trees | No path check, no step sync | Real paths, speed fits the steps |
| A tree vanished after the first hit | The cut version was not loaded | Draw the next state before it is needed |
| Straw dolls started the danger music | Counted as monsters | Tag decoration as decoration |
| New players left on the drive to the first shop. In another game the first job could be a kilometer away | A long way with nothing to do or see | Measure the way to the first job. Shorten it, help steering, put something on the way |
| Nobody started a second round | The end screen had no next step | A big PLAY AGAIN and a reason: rank, item, harder round |
| Players undid their own step | E loaded the box, and E again took it out | One key, one meaning. The next E does the next step |
| The giant had no hair, it floated 29 studs beside the head | The avatar was never in the world, so nothing had moved its parts together | `Avatar.assemble` before anchoring, test with an avatar that has hair |
| The head of an avatar sat in its chest | The neck came without a working joint, and the parts were placed by hand | Join parts by the attachments with the same name on both, from the middle outwards (`Avatar.assemble`) |
| The face of a big thing in the sky was behind a sign on the phone | It was only looked at in an empty picture | Look from where players stand, phone size, every sign on |
| A big effect far away could not be seen | It was made of `Beam`s, and from about 200 studs on Studio did not draw them (seen there, reason not known) | Parts for big effects far away, and look from the real distance |
| A copied player figure stood stiff | Avatars move with `Motor6D` or with `AnimationConstraint`, the script knew one | Handle both |
| Most new players left before the first danger | Too many errands on the first day | Teach the loop only, the rest on day two |
| The guided car raced past its goal into a tree | Help ended with the text, not with the movement | Help until it stands still |

## Code and data
| What happened | Why | Rule |
|---|---|---|
| Server crashed at start | Line began with `(` | Assign to a local first |
| A field was gone after rejoining | Added later, forgotten in one of save, load, migration | Fill all fields with other values, rejoin, compare by script |
| One screen said keep it, the other said sell it | Two copies of the same question in two scripts | One shared function per question |
| The aim helper pointed behind a locked wall | Each part had its own number for the limit | One shared function for camera, helper, markers and server |
| A value was nil although it was set in the same file | The `local` stood below its first use, up there the name is an empty global | `gamekit lint` (V015) stops it. Move the `local` up |
| A tool window stayed open after the player had lost the right to it | The clean-up stood in a script inside the folder that was destroyed, on `Destroying`. Roblox cut its connections first (seen in a running two-player test, a mock did not show it) | A script that stays listens to `ChildRemoved` and cleans up. `gamekit lint` (V016) warns |
| The green sky stayed after the weather had ended | A slow change compared with the sky that was asked for, not with the one on the screen | Remember what is really shown, start two changes within one second as a test |
| A stopped timer jumped between 0:31 and 0:30 | The server pushed the end time forward once a second, every screen counted down by itself | Stopped is a fixed number, running is an end time. Watch it for some seconds, not once |
| Gravity stayed low after two events | The second one saved the value of the first as "normal" | Wishes per value, normal comes from Config (`Wishes`) |
| The end of one event also ended the boost of another | One value for "the current event" and one shared boost | A list, own entry per event, a cap on the sum (`Events.many`, `Wishes.sum`) |
| Stopping a free boost cut short a bought one | Both wrote the same end time | One entry each (`Boosts`, "name:bought" and "name:event") |
| A player had "22K" and could not buy for 22K | The short number was rounded up | Round down, choose prices the short text can say, test all of them (`Format.exact`) |
| The screen showed 50% more money than was paid | The server limits hits per second, the client counted every tap | One shared limit, add up what is shown and compare with what came |
| Fair hits on a bonus were refused | Client and server started their timers at different moments | The server allows the whole visible time and a little more |
| The feet of a creature jumped | Step = time * speed, so each change of speed scaled the whole past | Own clock, add `dt * speed` each frame, smooth the speed |
| "The event button is broken" | The event worked, but nothing was to be seen | Title, sign with the time left, something in the world |
| Daily quests came in the same order for everybody, one step further each day | "Random" from a straight formula of day and user id | Mix the bits, and test that the step doesn't repeat |
| A table arrived empty | Player objects as keys in a remote | Arrays or string keys |
| Client missed its data | It asked before the server had subscribed it | Ready handshake, handle both orders |
| A match hung forever | "Waiting" was set **after** `task.spawn` of the function that ends the waiting. It finished at once, and the late line wrote "waiting" over the new state | Set the state first, then start what changes it |
| Some players missed a step of the match | A state lasted less than a frame, the client waited to see it | React to the new state, never require that the one before was seen |
| A late player would have paid for nothing | Gifts and paid items gave a fixed amount or multiple, checked only for beginners | Test each one at every stage against what the player owns, tie it to their own income (found in a simulation) |
| The price table looked fine, players had nothing to buy | Events, boosts and gifts were not in the simulation, and nobody measured the empty time | `extra` in `gamekit economy`, look at "nothing left to buy" |
| Players were out of a minigame without knowing why | They ran off during the countdown, we had only tested patient ones | Test the impatient player, longer start field, one hint |
| The broken tutorial was never noticed | A flag for Studio marked every tester as finished with it | Test as a brand new player, and search for such flags |
| A vehicle lay in the sea and nobody helped | "In the water" was measured by the height of the driver, and a tall truck floats | Also cast a ray down and look at what is below |
| A repair changed nothing | The new function was written, but never called | After a fix, search for its call and see the effect once |
| A search for parts in an area missed some | `GetPartBoundsInBox` and friends skip parts with `CanQuery` off | Walk through the folder when you need all of them |
| Test runs overwrote the real save | Studio used the live store | Mock store, or copy and put back |
| Play time was not saved | Written after the session had ended | Write in a hook before the final save |
| Impact speed was always about 0 | Read inside `Touched` | Compare speed between frames |
| Edited code didn't run | Module was cached, or Rojo wrote over it | One source of truth, restart the test |
| A required clone failed | It had no parent | Parent first, then require |
| Text escapes broke a script | Line breaks changed while writing by script | Write whole files, read back once |
| Parked truck shook on phones, fine on the PC | Springs pushed with the force from the start of the frame | Solve for the end of the frame, test at 15 to 30 FPS (measured in Studio) |
| Players flew when they got out of the car | Only the server moved them, the seat let go later | The player's own device does it, test with network lag |
| An admin button did the wrong thing | Two functions with the same name in one table, the second replaced the first | Unique names, a check at the start |
| A second script never got the first message | Messages waiting in a RemoteEvent go only to the first listener | What a client must know when joining belongs in attributes |
| Live list was wrong with several servers | A MemoryStore HashMap was listed | Use a SortedMap for lists |
| An hour lost on a shop bug that wasn't one | A test value had the wrong type, `true` instead of a number | Set test values with the real data type |
| A restart or a lost connection ended a long run | The run lived only in the server's memory | Save the run itself, one record per crew |
| Last save had no player state | Attributes were gone after `PlayerRemoving` | Keep your own list on the server |
| A write was lost when the server closed | It ran in a `task.spawn` nobody waited for | Count open requests, wait for zero in `BindToClose` |

## Tools
| What happened | Why | Rule |
|---|---|---|
| Studio connection dropped | Several screenshots at once | One capture at a time |
| Screenshots were black | Studio was minimized or covered | Keep the window visible, or use `RayCam` |
| A test ended by itself right after the start, twice | It was started directly after stopping the last one (the cause is a guess) | Wait a few seconds between stop and start |
| A new game stopped at the start and players fell through the world | A script wrote `LightingStyle` while the game ran. Types and tests were green | Some properties only Studio may write. Every new property gets one real Play |
| Playtest ran in the wrong light | A capture changed Lighting | Put back what you touch |
| Changes went into the wrong place | Two places open | Check the name before writing |
| A test started while the other open place was playing | The question and the start were sent together | First read the answer, then start |
| `generate_mesh` stopped working | About 15 at once | A few at a time |
| A tool ran every command twice | Fallback fired on a normal error | Check exit codes on failure too |

## Release and selling
| What happened | Why | Rule |
|---|---|---|
| The trailer stuttered, the recordings were fine | Saved again with exactly 30 pictures a second, that doubled some | Take the recording picture by picture, check with `gamekit clip` |
| "Sloppy", "not cinematic", three trailers long | Fast cuts with big words instead of one whole action | One action from start to end, then the world, almost no text (`32`) |
| Second account got "restricted place" on teleport | Game not public, limited roles | Test with another account after publishing. Retry, message, way back |
| Page promised a setting that didn't exist, and a wrong player count | Text written before the build | Check every claim against the live build |
| Ad goal could not be changed | It is fixed after publishing | Read the summary twice before paying |
| Trailer was too large | Limit 100 MB | Export under it, check before uploading |
| Badges stopped at five | Free limit per day | Plan them over days |
| Many new players never left the lobby | Several things to look at, start needed waiting | One huge way in, a start button, works alone |
| Players did half of a job and walked away | The second step was never shown | Do it for them, or show it on the thing itself |
| Leaderboards missed many players | Counted only when they came back to the lobby | Count and save on leaving, in every place |
| A vehicle jumped to the player who got in | It was loose while the seat moved it | Anchor, wait until the client is ready, then let go |
| Update could not be published at night | Half of the next one was already in the place | Unfinished parts live in a copy or switched off outside the place |
| Two-place game stood still for some | Teleport refused | Retry, then a fallback on the same server, and a message |
| Loading took close to a minute live, Studio said 10 s | Studio reads from the disk | Measure on players' devices |
| Two good new players were thrown out | Servers restarted while they played | Look at the live count first |
| The team stood on top of the leaderboard | Own accounts were counted | Leave the team out of boards and numbers |

## The AI and the kit
| What happened | Why | Rule |
|---|---|---|
| The model knew a rule and broke it anyway | It was one of a hundred lines, read hours ago | Short text, and a script that looks (`45-CHECKS-IN-EVERY-AI.md`) |
| "The kit is on", but half of the files were missing | It was a sentence, not a test | A sign that is calculated from the files |
| A deep process for a small wish, the owner lost patience | Every job was treated the same | Choose the depth first: quick, normal, deep |
| The same check stopped the AI again and again | It could not solve it, and nobody counted | After two tries a person looks |
| Our tests were green, but 129 of 473 hidden mistakes got through | Tests were written for the normal way, not for the limits | `gamekit faults` on everything with money, saving and trading |
| A wrong reward line went unnoticed | No test ever let a player win that reward | `gamekit faults --writes`: each line that changes a save is left out once |
| A new level in the middle would have moved every saved reward by one | Saves named a level by its place in the list | A fixed Id per level, saves know only the Id |
| We wrote down a cure for a crash, and it came back | A few good runs were taken as proof | Count: "5 of 6", and name the cause or say that it is unknown |
| A test stayed green on code that was gone | It read an old copy | Break the code once on purpose after writing a test |
| A save test failed on six purchases that were fine | Its folder held an older copy of one script | Tests read the current export, never their own copy |
| "The game got 14% faster" was wrong | 16 simulated players, and luck decided | The same large number for old and new, until a second run says the same |
| A backup held old scripts | "The newest file" was the wrong one | Length and checksum of every script against the live one |
| We hunted a camera bug that wasn't there | The test tool itself reset the camera after each command | Read the log for what the tool changes, before you search your own code |
| Our own check stopped correct code | The rule was written from memory, never compared with the real compiler | Try each rule on code that is right too, and ask the real tool first. An alarm that is wrong twice gets ignored |
| An update of the kit nearly removed the owner's own changes | Files were compared by name only | Remember how each file looked, never overwrite a changed one |
| The starter game had no floor. Every new player fell forever, and nobody knew for days | Tests, types and builds were green, but nobody had pressed Play in an empty place | Play the empty starter after each change to it. A green test is not a game |
| A purchase could be confirmed before it was saved | "Gave it" and "saved it" were treated as one thing | Tell Roblox "done" only after the save came back |
| Players with the storage pass lost items at every join | The limit was applied before Roblox had answered who owns the pass | Bought passes from the save first, then sort and trim |
| A faked "bought" event opened a pass (found in a test) | The event itself gave the pass | Only Roblox's answer gives it (`PassService`, `gamekit lint` V017) |
| Names on a phone were 4 points high | Text that shrinks to fit has no floor | Longest name, phone size, `UiCheck`, two lines |
| The opening film stopped with an error after an update | The new area had no entry in one list of camera views | Count all lists against the number of areas, run the opening |
| Admins could not give enough for the new area | An old upper limit | Compare every limit with the new top numbers |
| Players reported a missing name | It was hidden on purpose while aiming | Move or shrink it, count the frames without it |
| "Everything has started" came after the first part | The counter was checked while parts were still being added | Count first, start then. Test the order with one slow part |
| Tests were green at home and red on Windows | Other line ends, and a clock that ticks in bigger steps | Let a server test on every system people use, and never depend on milliseconds |
| Long music stopped after 20 seconds | A safety timer for broken sounds also hit the good ones | A safety timer asks first: is it really broken? |

## The five that cost the most
1. Building before the look and the loop were agreed.
2. Saying "done" without looking.
3. UI without one gate that decides what may show.
4. World and library loading in the wrong order.
5. Testing on real data, and believing Studio about loading, lag and phones.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
