--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Demo: every word, price and number on the screens. Put your own game here, the screens build themselves from it.
-- Real numbers come from your server later, see Live.
local Demo = {}

Demo.Title = { "TIP", "OFF" } -- the logo: two words
Demo.Example = true -- the clocks, scores and meters move by themselves. Your game sets this to false
Demo.Intro = true -- false: no loading and no title screen, the lobby is there at once

Demo.Player = {
	Name = "PLAYER7",
	Tag = "@player7",
	UserId = 0,
	Level = 7,
	Part = 0.45,
	Stars = 5250,
	OVR = 72,
	Playtime = "2H 14M",
}

Demo.Tips = {
	"HOLD THE SHOT BUTTON LONGER WHEN YOU ARE FAR AWAY.",
	"JUMP WHEN THE SHOOTER JUMPS, NOT BEFORE.",
	"YOU MOVE SLOWER WHILE YOU HAVE THE BALL.",
	"A PASS IS ALWAYS FASTER THAN A RUN.",
	"RUN BACK FIRST, STEAL SECOND.",
}

-- The chances of a spin. They have to add up to 100, and the player always sees them before a spin.
Demo.Odds = {
	Order = { "Rare", "Epic", "Legendary", "Mythic" },
	Normal = { Rare = 60, Epic = 30, Legendary = 8, Mythic = 2 },
	Lucky = { Rare = 0, Epic = 70, Legendary = 24, Mythic = 6 } :: { [string]: number }?, -- nil: no lucky spins
}
Demo.Spins = { Styles = 15, Auras = 3, Lucky = 1 }
Demo.Pity = { Goal = 50, Styles = 12, Auras = 4 } -- after this many spins the player picks one

export type Power = {
	Name: string,
	Rare: string,
	Text: string,
	Color: string,
	Has: boolean?,
	Stars: number?,
	Robux: number?,
	Played: number?, -- matches with it
}
Demo.Styles = {
	{
		Name = "Rookie",
		Played = 31,
		Rare = "Free",
		Color = "FFD34D",
		Has = true,
		Text = "STEP BACK, AND YOUR NEXT SHOT RING IS BIGGER.",
	},
	{
		Name = "Sniper",
		Played = 20,
		Rare = "Rare",
		Color = "35F2C2",
		Has = true,
		Text = "SHOTS FROM FAR AWAY KEEP A WIDE GREEN ZONE.",
	},
	{
		Name = "Racer",
		Rare = "Rare",
		Color = "35BDF2",
		Text = "A SHORT SPRINT THAT IS 45% FASTER.",
		Stars = 3000,
		Robux = 99,
	},
	{
		Name = "Wall",
		Rare = "Epic",
		Color = "8FA4FF",
		Text = "BLOCKS SHOTS FROM FARTHER AWAY.",
		Stars = 3000,
		Robux = 119,
	},
	{
		Name = "Sky",
		Rare = "Epic",
		Color = "7FE0FF",
		Text = "DUNKS FROM THE FREE THROW LINE.",
		Stars = 3000,
		Robux = 119,
	},
	{
		Name = "Hook",
		Rare = "Legendary",
		Color = "FF7A4A",
		Text = "LOOSE BALLS NEAR YOU FLY INTO YOUR HANDS.",
		Stars = 3000,
		Robux = 149,
	},
	{
		Name = "Ghost",
		Rare = "Legendary",
		Color = "C9A6FF",
		Text = "FAKE A SHOT, AND THE DEFENDER JUMPS AT NOTHING.",
		Stars = 3000,
		Robux = 149,
	},
	{
		Name = "Coach",
		Rare = "Mythic",
		Color = "FF4F79",
		Text = "ONE CALL FILLS THE STAMINA OF THE WHOLE TEAM.",
		Stars = 3000,
		Robux = 149,
	},
} :: { Power }
Demo.Auras = {
	{ Name = "Blaze", Rare = "Rare", Color = "FF7A2E", Has = true, Text = "RUN 12% FASTER WITHOUT THE BALL." },
	{
		Name = "Tide",
		Rare = "Rare",
		Color = "2FA8FF",
		Text = "REACH FARTHER WHEN YOU STEAL.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Frost",
		Rare = "Epic",
		Color = "8FF0FF",
		Text = "THE PLAYER YOU GUARD GETS SLOWER.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Thunder",
		Rare = "Epic",
		Color = "FFE14D",
		Text = "YOUR FIRST STEP IS A FLASH.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Bloom",
		Rare = "Legendary",
		Color = "FF7FC4",
		Text = "EVERY ASSIST GIVES STAMINA BACK.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Stardust",
		Rare = "Legendary",
		Color = "D9B3FF",
		Text = "SHOTS FLY HIGHER, SO NOBODY BLOCKS THEM.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Eclipse",
		Rare = "Mythic",
		Color = "9A5CFF",
		Text = "THE COURT GETS DARK FOR THE OTHER TEAM.",
		Stars = 6000,
		Robux = 249,
	},
	{
		Name = "Sunrise",
		Rare = "Mythic",
		Color = "FFB52E",
		Text = "A SECOND JUMP IN THE AIR.",
		Stars = 6000,
		Robux = 249,
	},
} :: { Power }
Demo.Using = { Styles = "Rookie", Auras = "Blaze" }

-- How to earn spins, shown by GET SPINS
Demo.Earn = {
	{ "Medal", "WIN A MATCH", "+1 SPIN" },
	{ "Star", "REACH A NEW LEVEL", "+2 SPINS" },
	{ "Clock", "FINISH A DAILY QUEST", "+1 SPIN" },
	{ "Gift", "USE A CODE", "+3 SPINS" },
}

-- Everything you can own. Stars or Robux is the price, How says how to get what is not for sale.
export type Good = {
	Id: string,
	Name: string,
	Kind: string,
	Picture: string,
	Rare: string,
	Text: string,
	Stars: number?,
	Robux: number?,
	How: string?,
	Has: boolean?,
}
Demo.Goods = {
	{
		Id = "Classic",
		Name = "CLASSIC BALL",
		Kind = "Balls",
		Picture = "BallClassic",
		Rare = "Free",
		Has = true,
		Text = "THE ONE EVERYBODY KNOWS.",
	},
	{
		Id = "Melon",
		Name = "WATERMELON",
		Kind = "Balls",
		Picture = "BallMelon",
		Rare = "Rare",
		Stars = 300,
		Text = "FRESH, ROUND AND VERY BOUNCY.",
	},
	{
		Id = "Moon",
		Name = "MOON",
		Kind = "Balls",
		Picture = "BallMoon",
		Rare = "Rare",
		Stars = 300,
		Text = "ONE SMALL SHOT FOR YOU.",
	},
	{
		Id = "Sushi",
		Name = "SUSHI ROLL",
		Kind = "Balls",
		Picture = "BallSushi",
		Rare = "Epic",
		Stars = 450,
		Text = "PLEASE DON'T EAT THE BALL.",
	},
	{
		Id = "Galaxy",
		Name = "GALAXY",
		Kind = "Balls",
		Picture = "BallGalaxy",
		Rare = "Legendary",
		Robux = 49,
		Text = "STARS SWIRL INSIDE WHILE IT FLIES.",
	},
	{
		Id = "Lava",
		Name = "LAVA",
		Kind = "Balls",
		Picture = "BallLava",
		Rare = "Legendary",
		Robux = 49,
		Text = "THE LINES GLOW WHEN YOU SHOOT.",
	},
	{
		Id = "Puffer",
		Name = "PUFFERFISH",
		Kind = "Balls",
		Picture = "BallPuffer",
		Rare = "Legendary",
		Robux = 49,
		Text = "IT GETS BIGGER WHEN YOU HOLD IT.",
	},
	{
		Id = "Gold",
		Name = "SOLID GOLD",
		Kind = "Balls",
		Picture = "BallGold",
		Rare = "Mythic",
		Robux = 99,
		Text = "HEAVY? NO. SHINY? YES.",
	},
	{
		Id = "Rainbow",
		Name = "RAINBOW",
		Kind = "Trails",
		Picture = "TrailRainbow",
		Rare = "Epic",
		Robux = 69,
		Text = "SIX COLORS FOLLOW YOUR SHOTS.",
	},
	{
		Id = "Blossom",
		Name = "BLOSSOM",
		Kind = "Trails",
		Picture = "TrailBlossom",
		Rare = "Epic",
		Robux = 69,
		Text = "PETALS FALL WHERE THE BALL FLIES.",
	},
	{
		Id = "Popcorn",
		Name = "POPCORN",
		Kind = "Trails",
		Picture = "TrailPopcorn",
		Rare = "Rare",
		Stars = 900,
		Text = "ENJOY THE SHOW.",
	},
	{
		Id = "Harbor",
		Name = "HARBOR",
		Kind = "Jerseys",
		Picture = "JerseyMint",
		Rare = "Rare",
		Stars = 600,
		Text = "MINT AND NIGHT BLUE.",
	},
	{
		Id = "Festival",
		Name = "FESTIVAL",
		Kind = "Jerseys",
		Picture = "JerseyCoral",
		Rare = "Rare",
		Stars = 900,
		Text = "RED LIKE THE LANTERNS.",
	},
	{
		Id = "Night",
		Name = "NIGHT COURT",
		Kind = "Jerseys",
		Picture = "JerseyNight",
		Rare = "Legendary",
		Robux = 79,
		Text = "THE NUMBER GLOWS IN THE DARK.",
	},
	{
		Id = "Sky",
		Name = "SKYLINE",
		Kind = "Jerseys",
		Picture = "JerseySky",
		Rare = "Epic",
		Robux = 79,
		Text = "FOR PLAYERS WHO LIVE IN THE AIR.",
	},
	{
		Id = "Cream",
		Name = "OLD SCHOOL",
		Kind = "Jerseys",
		Picture = "JerseyCream",
		Rare = "Epic",
		Robux = 79,
		Text = "FROM A TIME BEFORE THREE POINTERS.",
	},
	{
		Id = "Champion",
		Name = "CHAMPION",
		Kind = "Jerseys",
		Picture = "JerseyGold",
		Rare = "Mythic",
		How = "WIN 100 MATCHES",
		Text = "NOBODY CAN BUY THIS ONE.",
	},
	{
		Id = "Vip",
		Name = "VIP",
		Kind = "Passes",
		Picture = "Vip",
		Rare = "Mythic",
		Robux = 299,
		Text = "GOLDEN NAME, VIP TAG AND +20% STARS FOREVER.",
	},
	{
		Id = "Twin",
		Name = "TWIN STARS",
		Kind = "Passes",
		Picture = "Twin",
		Rare = "Legendary",
		Robux = 249,
		Text = "EVERY MATCH PAYS TWICE THE STARS. FOREVER.",
	},
	{
		Id = "Wheel8",
		Name = "8 EMOTE SLOTS",
		Kind = "Passes",
		Picture = "Wheel8",
		Rare = "Epic",
		Robux = 49,
		Text = "A SECOND PAGE FOR YOUR EMOTE WHEEL.",
	},
	{
		Id = "EmoteSpin",
		Name = "BALL SPIN",
		Kind = "Emotes",
		Picture = "EmoteSpin",
		Rare = "Free",
		Has = true,
		Text = "ON ONE FINGER.",
	},
	{
		Id = "EmoteWave",
		Name = "HELLO",
		Kind = "Emotes",
		Picture = "EmoteWave",
		Rare = "Free",
		Has = true,
		Text = "SAY HI TO BOTH TEAMS.",
	},
	{
		Id = "EmoteClap",
		Name = "GOOD GAME",
		Kind = "Emotes",
		Picture = "EmoteClap",
		Rare = "Free",
		Has = true,
		Text = "FOR EVERYBODY WHO PLAYED WELL.",
	},
	{
		Id = "EmoteFlex",
		Name = "STRONG",
		Kind = "Emotes",
		Picture = "EmoteFlex",
		Rare = "Rare",
		Stars = 400,
		Text = "AFTER A BIG DUNK.",
	},
	{
		Id = "EmotePoint",
		Name = "YOUR TURN",
		Kind = "Emotes",
		Picture = "EmotePoint",
		Rare = "Rare",
		Stars = 400,
		Text = "NOW IT IS YOUR TURN.",
	},
	{
		Id = "EmoteSit",
		Name = "SHORT BREAK",
		Kind = "Emotes",
		Picture = "EmoteSit",
		Rare = "Rare",
		Stars = 400,
		Text = "THE MATCH CAN WAIT.",
	},
	{
		Id = "EmoteDance",
		Name = "WIN DANCE",
		Kind = "Emotes",
		Picture = "EmoteDance",
		Rare = "Epic",
		Stars = 800,
		Text = "LEFT, RIGHT, AND AGAIN.",
	},
	{
		Id = "EmoteStand",
		Name = "UPSIDE DOWN",
		Kind = "Emotes",
		Picture = "EmoteStand",
		Rare = "Epic",
		Robux = 49,
		Text = "DON'T TRY THIS WITH THE BALL.",
	},
} :: { Good }

Demo.Shop = {
	Tabs = {
		{ "Featured", "Star", "FEATURED" },
		{ "Balls", "Ball", "BALLS" },
		{ "Trails", "Comet", "TRAILS" },
		{ "Jerseys", "Jersey", "JERSEYS" },
		{ "Emotes", "Face", "EMOTES" },
		{ "Passes", "Crown", "PASSES" },
	},
	Big = "Night", -- the large one on the first page
	Next = { "Galaxy", "Blossom", "Vip", "Twin" }, -- the four beside it
	Ends = (6 * 86400 + 14 * 3600 + 13 * 60) :: number?, -- seconds until the first page changes, nil: it stays
}

-- What you wear, and the four emotes on the wheel
Demo.Wear = { Balls = "Classic", Trails = "", Jerseys = "", Tags = "", Cards = "" }
Demo.Wheel = { "EmoteSpin", "EmoteWave", "EmoteClap", "", "", "", "", "" }
Demo.Locker = {
	{ "Emotes", "Face" },
	{ "Balls", "Ball" },
	{ "Trails", "Comet" },
	{ "Jerseys", "Jersey" },
	{ "Passes", "Crown" },
}

-- The big offers at the right side of the lobby: picture, words, what opens
Demo.Offers = {
	{ "JerseyNight", "NIGHT COURT", "Night" },
	{ "BallGalaxy", "GALAXY BALL", "Galaxy" },
	{ "Twin", "2X STARS", "Twin" },
}

Demo.Teams = {
	Home = "TIDES",
	Away = "EMBERS",
	Starts = 20, -- seconds until the match begins
	-- a place on the own half: how far from the own basket, how high, what it is
	Places = {
		{ "GUARD", 0.80, 0.5 },
		{ "SHOOTER", 0.60, 0.17 },
		{ "WING", 0.60, 0.83 },
		{ "FORWARD", 0.40, 0.5 },
		{ "CENTER", 0.17, 0.5 },
	},
	Taken = { Home2 = "RIVER", Home5 = "MOSS", Away1 = "KITE", Away4 = "PIXEL", Away3 = "COCOA" } :: { [string]: string },
}

Demo.Stats = {
	{ "Star", "LEVEL", "7", "FFD34D" },
	{ "Ball", "POINTS", "418", "FF6B8B" },
	{ "Hand", "ASSISTS", "96", "35F28A" },
	{ "Hoop", "3 POINTERS", "61", "35C8F2" },
	{ "Shield", "BLOCKS", "23", "FF5FC0" },
	{ "Clock", "MATCHES", "38", "C9D2F4" },
	{ "Dunk", "DUNKS", "44", "FFC63D" },
	{ "Ankle", "ANKLE BREAKERS", "12", "FF8A3D" },
	{ "Crown", "MVP", "9", "FFB52E" },
	{ "Trophy", "WINS", "21", "A56BFF" },
}

Demo.Codes = {
	Hint = "TIPOFF",
	Good = { TIPOFF = { "+3 SPINS", "Styles", 3 }, STREET = { "+500 STARS", "Stars", 500 } } :: { [string]: { any } },
}

Demo.Quests = {
	{ "Star", "+150", "PLAY 3 MATCHES", 1, 3 },
	{ "Spin", "+1", "SCORE 30 POINTS", 18, 30 },
	{ "Star", "+200", "MAKE 5 DUNKS", 2, 5 },
}

Demo.Match = {
	Home = 9,
	Away = 22,
	Left = 234, -- seconds
	Shot = 17, -- seconds of the shot clock, nil: there is none
	-- lamps that fill up while the team plays well together, and what they say when all are on. nil: no lamps
	Sparks = { Goal = 3, Now = 2, Full = "HOT BALL!" } :: { Goal: number, Now: number, Full: string }?,
	Stamina = 3, -- in how many parts the stamina bar is cut
	Aura = 0.72,
	-- The buttons. Ball: with the ball, Free: without. The big two in the middle have Big.
	-- A row without Free is only there with the ball. Key and Pad are what the player sees, your code reads the input.
	Actions = {
		{ Id = "Jump", Ball = "DUNK (NEAR THE HOOP)", Free = "JUMP", Key = "SPACE", Pad = "A", Icon = "Dunk" },
		{ Id = "Burst", Ball = "DRIBBLE", Free = "SLIDE", Key = "Q", Pad = "RB", Icon = "Ankle" },
		{ Id = "Pass", Ball = "PASS", Free = "CALL FOR THE BALL", Key = "E", Pad = "B", Icon = "Swap" },
		{ Id = "Shoot", Ball = "SHOOT (HOLD)", Free = "STEAL", Key = "LMB", Pad = "X", Icon = "Hoop" },
		{ Id = "Emote", Ball = "EMOTE WHEEL", Free = "EMOTE WHEEL", Key = "X", Pad = "UP", Icon = "Face" },
		{ Id = "Style", Ball = "STEP\nBACK", Free = "STEP\nBACK", Key = "F", Pad = "Y", Icon = "Star", Big = 1 },
		{ Id = "Aura", Ball = "AURA", Free = "AURA", Key = "G", Pad = "LB", Icon = "Aura", Big = 2 },
	} :: { Action },
}
export type Action = {
	Id: string,
	Ball: string,
	Free: string,
	Key: string,
	Pad: string,
	Icon: string,
	Big: number?,
}

-- Ways to play. Size is how many places each team has.
Demo.Modes = {
	{ Id = "Duel", Name = "DUEL", Tag = "1V1", Size = 1, Icon = "Ankle", Color = "FF4F79", Text = "ONLY YOU TWO." },
	{
		Id = "Duo",
		Name = "DUO",
		Tag = "2V2",
		Size = 2,
		Icon = "Swap",
		Color = "35BDF2",
		Text = "ONE FRIEND, ONE HOOP.",
	},
	{ Id = "Trio", Name = "TRIO", Tag = "3V3", Size = 3, Icon = "People", Color = "A45CFF", Text = "STREET RULES." },
	{
		Id = "Full",
		Name = "FULL COURT",
		Tag = "5V5",
		Size = 5,
		Icon = "Hoop",
		Color = "FFB52E",
		Text = "THE BIG GAME.",
	},
}
Demo.Vote = { "Duel", "Trio", "Full" } -- the three to pick from after a match

-- After a match. Your server fills this in and calls Live.result
export type Line = {
	Name: string,
	Side: string,
	Points: number,
	Assists: number,
	Rebounds: number,
	Steals: number,
	Blocks: number,
	You: boolean?,
}
Demo.Result = {
	Home = 21,
	Away = 17,
	Mvp = "PLAYER7",
	MvpId = 0, -- the UserId, for the face
	Why = "9 POINTS AND 3 STEALS",
	Gain = {
		{ "Star", "+120", "STARS", "FFD34D" },
		{ "Spin", "+1", "SPIN", "FF7FC4" },
		{ "Medal", "+80", "XP", "35F2C2" },
	},
	Seconds = 10,
	Players = {
		{ Name = "PLAYER7", Side = "Home", Points = 9, Assists = 2, Rebounds = 3, Steals = 3, Blocks = 1, You = true },
		{ Name = "RIVER", Side = "Home", Points = 6, Assists = 1, Rebounds = 0, Steals = 1, Blocks = 0 },
		{ Name = "MOSS", Side = "Home", Points = 4, Assists = 0, Rebounds = 6, Steals = 0, Blocks = 4 },
		{ Name = "BOLTY", Side = "Home", Points = 2, Assists = 5, Rebounds = 1, Steals = 0, Blocks = 0 },
		{ Name = "NOVA", Side = "Home", Points = 0, Assists = 3, Rebounds = 2, Steals = 2, Blocks = 1 },
		{ Name = "KITE", Side = "Away", Points = 8, Assists = 1, Rebounds = 1, Steals = 2, Blocks = 0 },
		{ Name = "PIXEL", Side = "Away", Points = 5, Assists = 2, Rebounds = 4, Steals = 0, Blocks = 1 },
		{ Name = "COCOA", Side = "Away", Points = 4, Assists = 4, Rebounds = 0, Steals = 1, Blocks = 0 },
		{ Name = "ECHO", Side = "Away", Points = 0, Assists = 1, Rebounds = 5, Steals = 0, Blocks = 2 },
		{ Name = "TOAST", Side = "Away", Points = 0, Assists = 0, Rebounds = 2, Steals = 1, Blocks = 0 },
	} :: { Line },
}

return Demo
