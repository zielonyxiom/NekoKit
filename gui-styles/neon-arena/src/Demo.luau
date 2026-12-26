--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Demo: everything the screens show, as an example. Put the numbers, names and prices of your own game here.
-- Example = false: nothing plays alone, and buttons without a function of yours say that they are not open yet.
local Demo = {}

Demo.Example = true
Demo.Sport = "Volleyball" -- one of Demo.Sports. Live.sport("Soccer") changes it while the game runs.
Demo.Choose = true -- can players change the sport in the window Play? false hides the row

export type Move = { Id: string, Name: string, Key: string, Pose: string, Ball: { number }?, Wait: number }
export type Sport = {
	Name: string,
	Ball: string, -- the picture of its ball, "Flat" .. Ball is the icon
	Free: { Move }, -- the three moves without the ball, or on the ground
	Mine: { Move }, -- the three moves with the ball, or in the air
	Tasks: { { any } }, -- picture, how many you get, words, done, all
	Styles: { string }, -- names for Demo.Styles, in the same order
	Stats: { { string } },
	Calls: { string }, -- big words after a point
	Win: string, -- words in the settings and on cards
}

-- Pose is a picture of Images. Ball is where the ball lies on the card: x, y, size, from 0 to 1.
local function move(id: string, key: string, pose: string, ball: { number }?, wait: number?): Move
	return { Id = id, Name = string.upper(id), Key = key, Pose = pose, Ball = ball, Wait = wait or 1.5 }
end
local function tasks(what: string, need: number): { { any } }
	return {
		{ "Coins", 200, "Play 3 matches", 1, 3 },
		{ "OneGem", 2, "Win 1 match", 0, 1 },
		{ "Spins", 1, what, 2, need },
	}
end

Demo.Order = { "Volleyball", "Soccer", "Basketball", "Tennis", "Football", "Baseball" }
Demo.Sports = {
	Volleyball = {
		Name = "Volleyball",
		Ball = "Volleyball",
		Free = {
			move("Bump", "M1", "Bump", { 0.82, 0.24, 0.36 }),
			move("Set", "Q", "Set", { 0.5, 0.1, 0.36 }),
			move("Dive", "CTRL", "Dive", { 0.9, 0.2, 0.3 }, 4),
		},
		Mine = {
			move("Spike", "M1", "Spike", { 0.2, 0.1, 0.36 }),
			move("Jump Set", "Q", "Set", { 0.5, 0.06, 0.36 }),
			move("Block", "E", "Block", { 0.86, 0.1, 0.32 }, 3),
		},
		Tasks = tasks("Spike the ball 5 times", 5),
		Styles = { "Passer", "Setter", "Cannon Server", "Sky Blocker", "Phantom Hitter", "Net Monarch" },
		Stats = {
			{ "Spikes", "1,284" },
			{ "Blocks", "312" },
			{ "Perfect sets", "540" },
			{ "Aces", "97" },
			{ "Longest rally", "31" },
			{ "Best spike", "118 km/h" },
		},
		Calls = { "SPIKE!", "ACE!", "BLOCKED!" },
		Win = "over the net",
	},
	Soccer = {
		Name = "Soccer",
		Ball = "Soccer",
		Free = {
			move("Tackle", "M1", "Slide", { 0.86, 0.66, 0.3 }, 3),
			move("Press", "Q", "Run"),
			move("Header", "E", "Header", { 0.82, 0.12, 0.34 }, 2),
		},
		Mine = {
			move("Shoot", "M1", "Kick", { 0.86, 0.6, 0.34 }),
			move("Pass", "Q", "Run", { 0.86, 0.72, 0.32 }),
			move("Skill", "E", "Dribble", { 0.2, 0.76, 0.32 }, 4),
		},
		Tasks = tasks("Score 3 goals", 3),
		Styles = { "Runner", "Playmaker", "Free Kicker", "Iron Keeper", "Phantom Winger", "Golden Boot" },
		Stats = {
			{ "Goals", "486" },
			{ "Assists", "233" },
			{ "Saves", "121" },
			{ "Tackles", "702" },
			{ "Hat tricks", "19" },
			{ "Longest goal", "41 m" },
		},
		Calls = { "GOAL!", "TOP CORNER!", "SAVED!" },
		Win = "into the net",
	},
	Basketball = {
		Name = "Basketball",
		Ball = "Basketball",
		Free = {
			move("Steal", "M1", "Reach", { 0.86, 0.62, 0.32 }, 2),
			move("Rebound", "Q", "Catch", { 0.5, 0.06, 0.34 }),
			move("Block", "E", "Block", { 0.86, 0.1, 0.32 }, 3),
		},
		Mine = {
			move("Shoot", "M1", "Shoot", { 0.36, 0.08, 0.36 }),
			move("Pass", "Q", "Push", { 0.88, 0.36, 0.34 }),
			move("Dribble", "E", "Dribble", { 0.16, 0.74, 0.34 }),
		},
		Tasks = tasks("Make 5 threes", 5),
		Styles = { "Guard", "Floor General", "Deep Shooter", "Rim Keeper", "Phantom Dribbler", "Dunk Monarch" },
		Stats = {
			{ "Points", "9,310" },
			{ "Assists", "1,042" },
			{ "Rebounds", "877" },
			{ "Threes", "645" },
			{ "Dunks", "268" },
			{ "Longest shot", "24 m" },
		},
		Calls = { "THREE!", "SLAM!", "BLOCKED!" },
		Win = "through the hoop",
	},
	Tennis = {
		Name = "Tennis",
		Ball = "Tennis",
		Free = {
			move("Swing", "M1", "Racket", { 0.12, 0.28, 0.26 }),
			move("Lob", "Q", "Reach", { 0.84, 0.14, 0.26 }),
			move("Sprint", "SHIFT", "Run", nil, 4),
		},
		Mine = {
			move("Serve", "M1", "Serve", { 0.62, 0.08, 0.24 }),
			move("Smash", "Q", "Serve", { 0.18, 0.1, 0.24 }, 2),
			move("Drop", "E", "Racket", { 0.86, 0.66, 0.24 }, 3),
		},
		Tasks = tasks("Serve 5 aces", 5),
		Styles = { "Rallier", "Net Rusher", "Big Server", "Baseliner", "Phantom Slicer", "Court Monarch" },
		Stats = {
			{ "Aces", "388" },
			{ "Smashes", "512" },
			{ "Winners", "1,930" },
			{ "Sets won", "264" },
			{ "Longest rally", "46" },
			{ "Best serve", "214 km/h" },
		},
		Calls = { "ACE!", "SMASH!", "OUT!" },
		Win = "over the net",
	},
	Football = {
		Name = "Football",
		Ball = "Football",
		Free = {
			move("Tackle", "M1", "Dive", { 0.9, 0.24, 0.32 }, 3),
			move("Catch", "Q", "Catch", { 0.5, 0.06, 0.4 }),
			move("Push", "E", "Push", nil, 2),
		},
		Mine = {
			move("Throw", "M1", "Throw", { 0.12, 0.1, 0.38 }),
			move("Juke", "Q", "Run", { 0.62, 0.62, 0.34 }, 2),
			move("Dive", "CTRL", "Dive", { 0.92, 0.24, 0.34 }, 4),
		},
		Tasks = tasks("Run into the end zone 2 times", 2),
		Styles = { "Runner", "Field General", "Deep Passer", "Iron Line", "Phantom Receiver", "End Zone King" },
		Stats = {
			{ "Touchdowns", "174" },
			{ "Yards", "12,480" },
			{ "Catches", "605" },
			{ "Tackles", "493" },
			{ "Steals", "58" },
			{ "Longest throw", "62 yd" },
		},
		Calls = { "TOUCHDOWN!", "PICKED OFF!", "SACK!" },
		Win = "into the end zone",
	},
	Baseball = {
		Name = "Baseball",
		Ball = "Baseball",
		Free = {
			move("Catch", "M1", "Catch", { 0.5, 0.06, 0.32 }),
			move("Throw", "Q", "Throw", { 0.12, 0.1, 0.3 }),
			move("Dive", "CTRL", "Dive", { 0.9, 0.2, 0.28 }, 4),
		},
		Mine = {
			move("Swing", "M1", "Bat", { 0.86, 0.34, 0.3 }),
			move("Steal", "Q", "Run", nil, 3),
			move("Slide", "CTRL", "Slide", nil, 4),
		},
		Tasks = tasks("Hit 2 home runs", 2),
		Styles = { "Rookie Bat", "Shortstop", "Fast Pitcher", "Wall Catcher", "Phantom Runner", "Homerun King" },
		Stats = {
			{ "Home runs", "92" },
			{ "Hits", "1,117" },
			{ "Strikeouts", "406" },
			{ "Stolen bases", "143" },
			{ "Catches", "688" },
			{ "Longest hit", "139 m" },
		},
		Calls = { "HOME RUN!", "STRIKE OUT!", "SAFE!" },
		Win = "out of the park",
	},
} :: { [string]: Sport }

Demo.Player = {
	Name = "Player",
	UserId = 0, -- 0 shows the picture of the example
	Level = 7,
	Part = 0.45, -- of the next level
	Coins = 12400,
	Gems = 860,
	Rewards = 2, -- level rewards that wait
	Number = 12,
	Points = 1240, -- in ranked matches
}

-- ---------------------------------------------------------------- the match

Demo.Match = {
	Home = 12,
	Away = 9,
	Left = 165, -- seconds
	Homes = "HOME",
	Aways = "AWAY",
	Goal = 15, -- points that end the match in the example
	Power = 0.35, -- how full the ability is
	PowerKey = "F",
}
Demo.Mvp = { Line = "Home team wins 15-11!", Name = "Player", Coins = 250, Exp = 120, Stat = "9 points, 4 assists" }

-- the buttons at the bottom of the lobby: name of the window, words, icon, color. "" is the sign between groups
Demo.Menu = {
	{ "Play", "Play", "Play", "Green" },
	{ "" },
	{ "Abilities", "Abilities", "Aura", "Magenta" },
	{ "Styles", "Styles", "Figure", "Magenta" },
	{ "" },
	{ "Inventory", "Inventory", "Ball", "Orange" }, -- "Ball" is the icon of the sport
	{ "Shop", "Shop", "Store", "Orange" },
	{ "Career", "Career", "Trophy", "Orange" },
	{ "Clan", "Clan", "Shield", "Orange" },
	{ "" },
	{ "Settings", "Settings", "Gear", "Cyan" },
}
Demo.TaskTitle = "Beginner Tasks"
Demo.News = { Name = "Night Shift Bundle", Picture = "Deck", Ends = 6 * 86400 + 5 * 3600, Section = "Limited" }
Demo.Season = { Name = "Season 1", Picture = "Present" }

Demo.Modes = (
	{
		{
			Id = "Quick",
			Name = "Quick Match",
			Text = "Jump in. Bots fill the empty places.",
			Icon = "Bolt",
			Color = "Green",
		},
		{
			Id = "Ranked",
			Name = "Ranked",
			Text = "Win points and climb. From level 10.",
			Icon = "Podium",
			Color = "Red",
			Level = 10,
		},
		{
			Id = "Private",
			Name = "Private",
			Text = "Your own court for you and your friends.",
			Icon = "People",
			Color = "Cyan",
		},
	} :: any
) :: { { Id: string, Name: string, Text: string, Icon: string, Color: string, Level: number? } }

-- ---------------------------------------------------------------- spins

export type Power = { Name: string, Rare: string, Text: string, Has: boolean? }
Demo.Abilities = {
	{ Name = "Afterburner", Rare = "Common", Text = "You run faster for 6 seconds.", Has = true },
	{ Name = "Spring Step", Rare = "Common", Text = "Your next jump is much higher.", Has = true },
	{ Name = "Quick Hands", Rare = "Common", Text = "Your moves are ready again sooner." },
	{ Name = "Iron Wall", Rare = "Rare", Text = "Your next block can't be broken." },
	{ Name = "Curveball", Rare = "Rare", Text = "Your next ball bends in the air." },
	{ Name = "Ghost Step", Rare = "Legendary", Text = "A short dash that leaves a copy of you behind." },
	{ Name = "Thunder Arm", Rare = "Legendary", Text = "Your next hit is as fast as lightning." },
	{ Name = "Second Sun", Rare = "Godly", Text = "The ball burns, and nobody can touch it for a moment." },
	{ Name = "Zero Hour", Rare = "Secret", Text = "Everything slows down, only you don't." },
} :: { Power }
-- the names come from the sport
Demo.Styles = {
	{ Name = "1", Rare = "Common", Text = "Good at everything, best at nothing.", Has = true },
	{ Name = "2", Rare = "Common", Text = "Your passes are 15% more exact." },
	{ Name = "3", Rare = "Rare", Text = "Your hardest hit is 20% faster." },
	{ Name = "4", Rare = "Rare", Text = "You reach 15% higher and further." },
	{ Name = "5", Rare = "Legendary", Text = "You turn on the spot without losing speed." },
	{ Name = "6", Rare = "Godly", Text = "All of it, and every third hit burns." },
} :: { Power }
Demo.Using = { Abilities = "Afterburner", Styles = "1" }
-- The chances in percent. They are shown to the player and used by the example, so both are always the same.
-- Every list has to be 100 together. Locked is what players see before SecretLevel, Open is after it.
Demo.Odds = {
	Normal = { Common = 62, Rare = 30, Legendary = 7.5, Godly = 0.5 } :: { [string]: number },
	Lucky = { Rare = 70, Legendary = 27, Godly = 3 } :: { [string]: number }?, -- nil: no lucky spins at all
	Secret = 0.1, -- from SecretLevel on, taken from Common. Only for abilities
	SecretLevel = 15,
}
Demo.Spins = { Abilities = 3, Styles = 1, Lucky = 1 }
Demo.Pity = { Goal = 50, Lucky = 100, Abilities = 12, Styles = 4, AbilitiesLucky = 30, StylesLucky = 0 }
Demo.PityText = { "Legendary or better after %d spins", "Godly after %d spins" }
Demo.Luck = "" -- like "2X LUCK, 6D 2H" while an event runs. Change the odds too

-- ---------------------------------------------------------------- things to own

-- Look: a ball has its colors ("" is the real ball), a card has two colors and an icon, an effect an icon and a color,
-- an emote and the rest a picture, a title its words, a bubble its color
export type Thing = {
	Id: string,
	Group: string,
	Name: string,
	Rare: string,
	Text: string,
	Look: { string },
	Has: boolean?,
	Price: number?,
}
local function thing(
	group: string,
	name: string,
	rare: string,
	text: string,
	look: { string },
	price: number?,
	has: boolean?
): Thing
	local id = string.gsub(name, " ", "")
	return { Id = id, Group = group, Name = name, Rare = rare, Text = text, Look = look, Price = price, Has = has }
end
Demo.Things = {
	thing("Balls", "Classic", "Common", "The ball that started it all.", {}, nil, true),
	thing("Balls", "Bubblegum", "Common", "Sweet, pink and very bouncy.", { "FF7AC8" }, 80, true),
	thing("Balls", "Ocean", "Rare", "Cool like deep water.", { "2BE4FF", "1B4BFF" }, 180),
	thing("Balls", "Toxic", "Rare", "Better don't lick it.", { "E8FF2B", "1FD13A" }, 180, true),
	thing("Balls", "Lava", "Legendary", "Still hot from the volcano.", { "FFE02B", "FF2B12" }, 420),
	thing("Balls", "Midnight", "Legendary", "You see it when it's too late.", { "7A5CFF", "1A1433" }, 420),
	thing("Balls", "Royal", "Godly", "Only for the very best.", { "FFF6A8", "FF9A00" }, 900),
	thing(
		"Balls",
		"Prism",
		"Secret",
		"It has every color at once.",
		{ "FF3D6E", "FFDD1F", "38F0A0", "38B6FF", "C03DFF" }
	),
	thing("Cards", "Rookie", "Common", "Your first card.", { "3A3A46", "7C7C8E", "Star" }, nil, true),
	thing("Cards", "Neon Lights", "Rare", "The city never sleeps.", { "FF2BE6", "2B5CFF", "Bolt" }, 150, true),
	thing("Cards", "Sunrise", "Rare", "Up before all the others.", { "FF5A2B", "FFD21F", "Flame" }, 150),
	thing("Cards", "Deep Freeze", "Legendary", "Cold nerves in the last minute.", { "2BE4FF", "FFFFFF", "Flake" }, 380),
	thing("Cards", "Crown Guard", "Godly", "The others make room.", { "2A0A5E", "FFC928", "Crown" }, 800),
	thing("Score FX", "Confetti", "Common", "A little party for every point.", { "Burst", "FF2BE6" }, nil, true),
	thing("Score FX", "Firestorm", "Rare", "The floor burns behind the ball.", { "Flame", "FF7A1F" }, 220),
	thing("Score FX", "Blizzard", "Rare", "Snow from nowhere.", { "Flake", "38D8FF" }, 220),
	thing("Score FX", "Lightning", "Legendary", "One flash and it's over.", { "Bolt", "FFDD1F" }, 460),
	thing("Emotes", "Flex", "Common", "Show what you have.", { "EmoteFlex" }, nil, true),
	thing("Emotes", "Wave", "Common", "Say hello or goodbye.", { "EmoteWave" }, 60, true),
	thing("Emotes", "Dance", "Rare", "Three steps to the left.", { "EmoteDance" }, 160),
	thing("Emotes", "Time Out", "Rare", "Sit down, you earned it.", { "EmoteSit" }, 160),
	thing("Emotes", "Applause", "Rare", "For them, or for you.", { "EmoteClap" }, 160),
	thing("Emotes", "Handstand", "Legendary", "Upside down is the right way up.", { "EmoteStand" }, 400),
	thing("Titles", "Newcomer", "Common", "Everybody starts here.", { "NEWCOMER" }, nil, true),
	thing("Titles", "Clutch", "Rare", "For the last point of the match.", { "CLUTCH" }, 120),
	thing("Titles", "Unstoppable", "Legendary", "They tried.", { "UNSTOPPABLE" }, 350),
	thing("Bubbles", "Lime", "Common", "Fresh words.", { "B6FF2E" }, 50, true),
	thing("Bubbles", "Magenta", "Rare", "Loud words.", { "FF2BE6" }, 110),
	thing("Misc", "Lucky Box", "Rare", "A present for the season.", { "Present" }, nil, true),
	thing("Misc", "Name Crown", "Godly", "A small crown over your name.", { "Royal" }, 950),
} :: { Thing }
Demo.Groups = {
	{ "Balls", "Ball" },
	{ "Cards", "Cards" },
	{ "Score FX", "Burst" },
	{ "Emotes", "Emote" },
	{ "Titles", "Title" },
	{ "Bubbles", "Hi" },
	{ "Misc", "Gift" },
}
Demo.Wear =
	{ Balls = "Classic", Cards = "Rookie", ["Score FX"] = "Confetti", Emotes = "Flex", Titles = "Newcomer" } :: {
		[string]: string,
	}

-- ---------------------------------------------------------------- shop

-- Money: "R" is Robux, "G" is gems, "C" is coins. What is inside: a picture of Images or the Id of a thing, and words.
Demo.Tabs = {
	{ "Bundles", "Cyan" },
	{ "Limited", "Pink" },
	{ "Passes", "Green" },
	{ "Gems", "Magenta" },
	{ "Coins", "Orange" },
	{ "Codes", "Violet" },
}
Demo.Bundles = {
	{
		Id = "BundleValue",
		Name = "Value Bundle",
		Left = "2/2 LEFT",
		Color = "Cyan",
		Money = "G",
		Price = 1200,
		Has = { { "Spins", "x15" }, { "Coins", "x5,000" }, { "Lava", "Ball" }, { "Dance", "Emote" } },
	},
	{
		Id = "BundleStarter",
		Name = "Starter Bundle",
		Left = "1/1 LEFT",
		Color = "Purple",
		Money = "R",
		Price = 99,
		Has = { { "Spins", "x5" }, { "Gems", "x100" }, { "Clutch", "Title" } },
	},
}
Demo.Limited = {
	{
		Id = "BundleNight",
		Name = "Night Shift Bundle",
		Color = "Pink",
		Money = "R",
		Price = 399,
		Ends = 6 * 86400 + 5 * 3600,
		Has = {
			{ "Midnight", "Ball" },
			{ "NeonLights", "Card" },
			{ "Lightning", "Score FX" },
			{ "Unstoppable", "Title" },
		},
	},
	{
		Id = "BundleRoyal",
		Name = "Royal Bundle",
		Color = "Gold",
		Money = "G",
		Price = 1600,
		Ends = 2 * 86400 + 9 * 3600,
		Has = { { "Royal", "Ball" }, { "CrownGuard", "Card" }, { "NameCrown", "Crown" } },
	},
}
Demo.Passes = {
	{
		Id = "PassVip",
		Name = "VIP",
		Picture = "Royal",
		Text = "+25% coins after every match and a gold name in the chat.",
		Price = 349,
	},
	{
		Id = "PassEmotes",
		Name = "2X EMOTE SLOTS",
		Picture = "EmoteDance",
		Text = "Eight emotes on your wheel instead of four.",
		Price = 149,
	},
	{
		Id = "PassSkip",
		Name = "SKIP THE SHOW",
		Picture = "Skips",
		Text = "Every spin shows its result at once.",
		Price = 99,
	},
}
Demo.Gems = { { 80, 49 }, { 200, 99 }, { 550, 249 }, { 1200, 499 } } -- gems, Robux
Demo.Coins = { { 1000, 60 }, { 5000, 260 }, { 12000, 560 }, { 30000, 1200 } } -- coins, gems
Demo.CodeText = "New codes come with every update. Follow the game and you see them first."

-- ---------------------------------------------------------------- career, clan, settings

Demo.Record = { { "Matches", "1,206" }, { "Wins", "702" }, { "Best player", "188" }, { "Win streak", "11" } }
Demo.Ranks = { -- name, points, color
	{ "Bronze", 0, "D98A4A" },
	{ "Silver", 500, "C9D2E8" },
	{ "Gold", 1000, "FFC928" },
	{ "Platinum", 1600, "38E8D0" },
	{ "Diamond", 2300, "38B6FF" },
	{ "Champion", 3200, "FF3DE0" },
}
Demo.ClanLevel = 30 -- the level that opens clans of your own
Demo.Clan = "" -- the tag of the clan the player is in
Demo.Clans = { -- name, tag, members, door, points, icon, colors
	{ "Night Falcons", "NFLC", 24, "FULL", 3204000, "Star", { "3A0CA3", "FF2BE6" } },
	{ "Court Kings", "KNGS", 22, "OPEN", 2518000, "Crown", { "7A3A00", "FFC928" } },
	{ "Static Shock", "ZAP", 24, "FULL", 2230000, "Bolt", { "0A2A6E", "22D3FF" } },
	{ "Ember Club", "EMBR", 19, "OPEN", 1986000, "Flame", { "6E0A0A", "FF8A1F" } },
	{ "Paper Planes", "FLY", 23, "INVITE ONLY", 1902000, "Arrow", { "0E4A3A", "4DFF9A" } },
	{ "Cold Open", "ICE", 24, "FULL", 1870000, "Flake", { "123A6E", "D8F6FF" } },
	{ "Second Wind", "WIND", 17, "OPEN", 1715000, "Refresh", { "2A2A3A", "B6FF2E" } },
	{ "Bench Mob", "BNCH", 21, "OPEN", 1502000, "People", { "4A124A", "FF7AC8" } },
}
Demo.ClanInfo = {
	{ "Shield", "Clan rewards", "Balls, cards and emotes that only clans can win." },
	{ "Trophy", "Climb the season", "The best clans get a title at the end." },
}

-- Id, words, on or off. A row with one entry is a heading, a number from 0 to 1 makes a slider.
Demo.Settings = {
	{ "Gameplay" },
	{ "AutoQueue", "Auto requeue", false },
	{ "Hints", "Show key hints", true },
	{ "Shake", "Camera shake", true },
	{ "Haptics", "Haptics", true },
	{ "Sound" },
	{ "Music", "Music", 0.6 },
	{ "Effects", "Effects", 0.8 },
	{ "Crowd", "Crowd", true },
	{ "Picture" },
	{ "Fast", "Fast mode", false },
	{ "Bubbles", "Chat bubbles", true },
	{ "Trails", "Ball trails", true },
} :: { { any } }

return Demo
