# Mistakes of a brainrot game, as rules

Read the topic you work on **before** you build. Each line happened to us.

## Asking and answering
| What happened | Rule |
|---|---|
| Asked for a name on a sign, got a new box | change only the named thing |
| "New ones, based on these" became the whole icon set | redo only what was named, show those first |
| A button got smaller than its neighbours | same kind of thing = same size, line and light |
| A new stand with its own design | new things copy the approved ones |
| "Without the box" meant "without the price" too | ask what should be left after the change |
| Trails refused, then made in two more kinds | refused twice: take it out, also from shop and texts |
| The quiet sound was really a late sound | measure before you name a cause |
| "It always works now", then it froze again | say how often it worked |

## World and light
| What happened | Rule |
|---|---|
| First map blocky and without textures | real meshes with painted textures, or a clear block style. Not half of each |
| Colors wrong three times | measure both pictures, light first |
| Shaded cliffs nearly black | ambient around 230 by day |
| Map full of small things | open grass, decoration on the hills |
| Waterfall out of thin air | every piece has a start and an end. Look from below and from the side |
| Trees like green balls | leaf cards, sky shines through |
| Brass and paint washed out | no reflection from the sky |
| The best far zones were empty | streaming ends at 1024 studs. Stand at home and count far parts |
| 2 million shadow triangles | only near and large things cast a shadow |
| The moon as a model burnt out | the moon is in the sky picture |
| The old sky stayed after the weather | compare with what is shown, not with what was asked |
| Fences of all levels were white | a picture on a mesh covers its color |
| Signs on a far wall too small | a SurfaceGui stops at 100 px letters: fewer pixels per stud |

## Creatures, tools and effects
| What happened | Rule |
|---|---|
| Zone full of creatures, names over each other | 3 to 5 at once, the nearest name wins |
| Small ones swam through the boss | rows near a boss stay empty |
| The giant filled the screen | big things between eye and player turn see-through |
| Stars around a giant looked like a plate | flying things are single pieces that face the eye |
| One aura fine, a full pen too much | size and strength of all effects in two numbers on top |
| Ring and smoke cut off by water | lift it, leave the lowest sixth of the picture empty |
| Explosion of balls | drawn fire with points, line and flat tones |
| First explosion without pictures | keep effect pictures loaded, nearly clear, one point big |
| Something flew into the camera | it ends 12 studs before the eye |
| Long tool covered the face | look at each tool in the hand, in first person, in the shop |
| Arms trembled while holding | work out the elbow yourself, count changes of direction |
| Bang 0.4 s before the flash | record picture and sound together |
| Interface sounds late | keep one silent copy of each sound loaded |

## Screens
| What happened | Rule |
|---|---|
| Ten notices at once | one queue for everything |
| Notice on the title of a window | over a window, messages stand at the top edge |
| Equipped slot green and big | thin white line, same size |
| Reward picture blurry | picture as large as it is shown |
| Strip much longer than its text | width follows the text |
| A click between two buttons closed the window | an invisible catcher over the window |
| "Select all" would sell the best ones | rare things only go when tapped one by one |
| The best-equip button hid when the pen was full | test buttons in the fullest case |
| Shoot and scope button mixed up | picture of the thing plus one word |
| Two signs at the top in bad weather | test each new sign together with all others |
| Number of creatures unexplained | every number has an icon or a word |
| A rainbow button with another edge looked foreign | special fill, same edge |

## Phone, tablet, controller
| What happened | Rule |
|---|---|
| Money under the jump button | other places on touch |
| Titles under Roblox's own buttons | 208 x 58 points free, top left |
| World signs under buttons | measure them against the HUD too |
| Marks beside the target | add the offset of the safe area |
| Good on a long phone, broken on a short one | 667 x 375 as well |
| Tabs 16 points high | an unseen larger touch area |
| A button without a controller key | name mouse, touch and controller for every button |

## Start and tutorial
| What happened | Rule |
|---|---|
| "Open your present" as a step | each step teaches the loop |
| The arrow came back later | after the end nothing of it returns |
| Walked far to the first pen | give out the middle pens first |
| Training not found | its sign is visible from the start, also when the stand is hidden |
| "Is it a bug that I see nothing there?" | a wall that says what is missing |
| The stand lifted a running player | put the player in place first |

## Money
| What happened | Rule |
|---|---|
| The simulation forgot the weather | everything that gives money is in it |
| All tools at once after a good catch | open by zone and in order |
| One zone twice as long as the one before | table of minutes per zone |
| Training while away paid like playing | a fifth after 10 s without moving the aim |
| The running income ignored the event | one function for the shown and the paid number |
| The paid creature was weak later | check against the end of the game |
| Two places decided what "great" is | one shared function |

## Server and players
| What happened | Rule |
|---|---|
| Others saw a shooter float | speed 0, not `Anchored` on the client |
| Target gone before the bullet arrived | each screen removes it when its bullet lands |
| Good shots refused | the server checks the eye point, with some tolerance |
| Fast taps and purchases lost | allow short bursts, limit the average |
| Signs gone after a reset | `ResetOnSpawn = false` in the one function that makes signs |
| Camera stuck after a death in a film | one function that tidies up, for every way out |
| A new rarity broke the film | search every table that is indexed by it |
| The event took the giants away | rare things are left out of a refresh |
| Own news spoiled the surprise | everybody gets the message except the lucky one |
| Reset would have deleted paid things | what can be bought stays |
| The clean-up was in the thing that got deleted | somebody who stays tidies up |
| The stopped clock jumped | stopped = a fixed number, running = an end time |

## Live shows
| What happened | Rule |
|---|---|
| 32 shows, most only to look at | what does the player **do**? Nothing: cut it |
| Two shows changed gravity | one list of wishes, the strongest counts |
| A boss called by hand never left | whoever starts a thing also ends it |
| A goal got stuck when people left | it shrinks with them |
| Runners were never in the game | start field open for the first seconds, one hint |
| Gifts stopped after 40 | pay less, never stop |

## Work
| What happened | Rule |
|---|---|
| Map lost by a cut and an undo | copy, print the size of the cut, no undo. Studio's version history can bring it back |
| The backup held old files | compare length and checksum of each script |
| Files cut off at a length limit | save in parts, compare lengths |
| A test read an old copy | break the code once on purpose, the test must fail |
| A function name existed already | search before you add to a shared module |
| Tested alone, broken with two | every change others can see: two players |
| New wishes one hour before publishing | freeze a day before |
