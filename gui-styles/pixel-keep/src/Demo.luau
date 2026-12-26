--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Demo: everything the example screens show. Put your own data here, or give Live the real numbers from your server.
local Demo = {}

export type Hero = {
	Name: string,
	Picture: string,
	Class: string, -- Fist fights in front, Aim shoots from behind, Plus heals
	Kind: string, -- Spark, Fire, Water or Leaf
	Rare: string,
	Stars: number,
	Level: number,
	Health: number,
	Attack: number,
	Power: number,
	Energy: number, -- how full the blue bar is, 0 to 1
	Speed: number,
	Move: { string }, -- name and what it does
	Special: { string },
	Passive: { string },
	Shiny: boolean?,
}

Demo.Heroes = {
	{
		Name = "CORAL BOXER",
		Picture = "CoralBoxer",
		Class = "Fist",
		Kind = "Spark",
		Rare = "Epic",
		Stars = 4,
		Level = 2,
		Health = 621,
		Attack = 63,
		Power = 616,
		Energy = 0.1,
		Speed = 0.72,
		Move = { "Coral Combo", "jumps in and lands three quick hits" },
		Special = { "SUNRISE PUNCH", "A golden uppercut that throws one enemy high into the air." },
		Passive = { "GOLDEN GLOVES", "20% chance on hit: ", "STUN", " (0.8s)." },
	},
	{
		Name = "MOSS KNIGHT",
		Picture = "MossKnight",
		Class = "Fist",
		Kind = "Leaf",
		Rare = "Epic",
		Stars = 4,
		Level = 2,
		Health = 704,
		Attack = 51,
		Power = 602,
		Energy = 0.4,
		Speed = 0.6,
		Move = { "Root Slash", "a wide swing that pushes the target back" },
		Special = { "OLD OAK", "Vines hold the whole front row for a moment." },
		Passive = { "THICK BARK", "15% chance when hit: ", "BLOCK", " (all damage)." },
	},
	{
		Name = "STAR WITCH",
		Picture = "StarWitch",
		Class = "Aim",
		Kind = "Water",
		Rare = "Epic",
		Stars = 4,
		Level = 2,
		Health = 489,
		Attack = 78,
		Power = 611,
		Energy = 0.78,
		Speed = 0.8,
		Move = { "Falling Star", "drops a small star on the target" },
		Special = { "COMET RAIN", "Seven comets fall on random enemies." },
		Passive = { "STARDUST", "Every fifth hit: ", "BURST", " (x2 damage)." },
	},
	{
		Name = "RIVET GUNNER",
		Picture = "RivetGunner",
		Class = "Aim",
		Kind = "Fire",
		Rare = "Rare",
		Stars = 3,
		Level = 2,
		Health = 425,
		Attack = 70,
		Power = 538,
		Energy = 0.5,
		Speed = 0.95,
		Move = { "Hot Rivet", "shoots a glowing rivet through two enemies" },
		Special = { "OVERHEAT", "Fires so fast that the barrel burns." },
		Passive = { "SPARE PARTS", "10% chance on hit: ", "BURN", " (3s)." },
	},
	{
		Name = "SNOW ARCHER",
		Picture = "SnowArcher",
		Class = "Aim",
		Kind = "Water",
		Rare = "Rare",
		Stars = 3,
		Level = 1,
		Health = 398,
		Attack = 66,
		Power = 497,
		Energy = 0,
		Speed = 0.7,
		Move = { "Ice Arrow", "a straight shot that never misses" },
		Special = { "WHITEOUT", "Snow covers the enemies and makes them slow." },
		Passive = { "COLD EYES", "12% chance on hit: ", "FREEZE", " (0.6s)." },
	},
	{
		Name = "INK NINJA",
		Picture = "InkNinja",
		Class = "Fist",
		Kind = "Fire",
		Rare = "Rare",
		Stars = 3,
		Level = 1,
		Health = 412,
		Attack = 74,
		Power = 509,
		Energy = 0,
		Speed = 1.05,
		Shiny = true,
		Move = { "Ink Step", "disappears and cuts from behind" },
		Special = { "THOUSAND LINES", "Paints a cut through everyone in a row." },
		Passive = { "SMOKE", "18% chance when hit: ", "DODGE", " (no damage)." },
	},
	{
		Name = "BONE PIRATE",
		Picture = "BonePirate",
		Class = "Fist",
		Kind = "Leaf",
		Rare = "Rare",
		Stars = 3,
		Level = 1,
		Health = 455,
		Attack = 60,
		Power = 488,
		Energy = 0,
		Speed = 0.75,
		Move = { "Rusty Cut", "swings the old sabre twice" },
		Special = { "ALL ABOARD", "A ghost ship sails through the enemies." },
		Passive = { "TREASURE NOSE", "After every wave: ", "+5 GEMS", "." },
	},
	{
		Name = "TANUKI CHEF",
		Picture = "TanukiChef",
		Class = "Fist",
		Kind = "Leaf",
		Rare = "Rare",
		Stars = 3,
		Level = 1,
		Health = 520,
		Attack = 48,
		Power = 471,
		Energy = 0,
		Speed = 0.65,
		Move = { "Pan Slam", "hits so hard that the pan rings" },
		Special = { "FULL BELLY", "Cooks soup that heals the whole team." },
		Passive = { "SECOND HELPING", "Below half health: ", "HEAL", " (5%)." },
	},
	{
		Name = "BLOOM HEALER",
		Picture = "BloomHealer",
		Class = "Plus",
		Kind = "Spark",
		Rare = "Rare",
		Stars = 3,
		Level = 1,
		Health = 380,
		Attack = 35,
		Power = 452,
		Energy = 0,
		Speed = 0.8,
		Move = { "Petal Touch", "heals the weakest hero a little" },
		Special = { "SPRING DAY", "Flowers grow and heal everyone." },
		Passive = { "GREEN THUMB", "Every heal: ", "SHIELD", " (2s)." },
	},
} :: { Hero }

Demo.All = 108 -- how many heroes there are
Demo.Team = { "RivetGunner", "StarWitch", "MossKnight", "CoralBoxer" } -- back left, back right, front right, front left

Demo.Player = { Level = 1, Xp = 21, Need = 100, Gems = 3516, Rubies = 0, Boost = 0 }
Demo.Wave = { Now = 3, Best = 2, Boss = 5 } -- a boss comes every fifth wave
Demo.Enemies = { { "Bandit", 550 }, { "Shroom", 480 }, { "Wisp", 420 } } :: { { any } }

Demo.Menu = {
	{ "PLAY", "Swords", "Play" },
	{ "HEROES", "Heroes", "Purple" },
	{ "BAG", "Bag", "Bag" },
	{ "PETS", "Egg", "Pets" },
	{ "GUILD", "Guild", "Guild" },
	{ "TRADE", "Lock", "Locked" },
	{ "SHOP", "Shop", "Shop" },
}

Demo.Boss = {
	Name = "GOLDEN TOAD EMPEROR",
	Power = "RECOMMENDED POWER 2,301",
	Loot = "LOOT: 500 GEMS + 30% TREASURE CHANCE",
	Wait = 30, -- seconds until he leaves
	Treasures = {
		{ "Beads", "Legend", "JADE BEADS", "+8% HP" },
		{ "Sandals", "Legend", "LILY SANDALS", "+6% SPEED" },
		{ "Belt", "Legend", "ROYAL BELT", "+7% DEFENSE" },
		{ "Glove", "Mythic", "PALM OF LIGHT", "+12% ATK" },
		{ "Halo", "Mythic", "SUN HALO", "+10% CRIT" },
		{ "Robe", "Mythic", "POND ROBE", "+14% HP" },
		{ "Cape", "Secret", "NIGHT CAPE", "+20% DODGE" },
		{ "Cloud", "Secret", "CLOUD THRONE", "+25% ENERGY" },
		{ "Horn", "Secret", "THE LAST HORN", "+40% SPECIAL" },
	},
}

-- icon, name, what it does, the answers a click goes through
Demo.Settings = {
	Game = {
		{ "Fast", "BATTLE SPEED", "2X IS FREE - 3X NEEDS THE 3X SPEED PASS", { "1x", "2x", "3x" } },
		{
			"Bolt",
			"ENDLESS: RESET AT WAVE",
			"TURN IT ON AND TYPE A WAVE: CLEAR IT AND ENDLESS STARTS AGAIN\nAT WAVE 1",
			{ "OFF", "ON" },
		},
		{ "Crit", "SCREEN SHAKE", "BIG HITS SHAKE THE SCREEN", { "ON", "OFF" } },
		{ "Sword", "DAMAGE NUMBERS", "NUMBERS POP OUT OF EVERY HIT", { "ON", "OFF" } },
		{ "Burst", "EFFECTS", "OFF: NO ABILITY EFFECTS, JUST THE FIGHTING", { "ON", "OFF" } },
		{
			"SparkWhite",
			"FLASHING LIGHTS",
			"OFF: NO SCREEN FLASHES - SUMMONS, SPECIALS, HATCHING, AWAKENING",
			{ "ON", "OFF" },
		},
		{ "Players", "FRIEND INVITES", "OFF: NOBODY CAN ASK YOU TO JOIN A TEAM", { "ON", "OFF" } },
	},
	Audio = {
		{ "Note", "MUSIC", "THE SONG OF THE VILLAGE AND OF EVERY BOSS", { "ON", "OFF" } },
		{ "Swords", "SOUNDS", "HITS, CLICKS AND SPECIALS", { "ON", "OFF" } },
		{ "Heroes", "VOICES", "HEROES SHOUT THE NAME OF THEIR SPECIAL", { "ON", "OFF" } },
	},
	Help = {
		{ "Fist", "FIGHTERS", "STAND IN FRONT AND TAKE THE HITS" },
		{ "Aim", "SHOOTERS", "STAND BEHIND AND HIT FROM FAR AWAY" },
		{ "Plus", "HEALERS", "KEEP THE TEAM ALIVE, PUT ONE IN EVERY TEAM" },
		{ "Fire", "TYPES", "FIRE BEATS LEAF, LEAF BEATS WATER, WATER BEATS FIRE" },
	},
} :: { [string]: { { any } } }

Demo.Items = {
	{
		"Token",
		"CREST TOKEN",
		1,
		"Epic",
		"Rolls a crest for a hero (1 a roll).",
		"DEFEATED ENEMIES (A SMALL CHANCE\nEACH)",
		"OPEN CRESTS",
		"Materials",
	},
	{
		"Ore",
		"ORE",
		4,
		"Common",
		"Makes gear stronger at the smith.",
		"THE MINE, FROM WAVE 10",
		"GO TO GEAR",
		"Materials",
	},
	{ "EggLeaf", "LEAF EGG", 2, "Rare", "A small friend waits in here.", "EVERY FIFTH WAVE", "HATCH", "Eggs" },
	{
		"Heart",
		"BIG HEART",
		3,
		"Rare",
		"Heals the whole team in a fight.",
		"THE SHOP AND DAILY REWARDS",
		"USE",
		"Consumables",
	},
	{ "Orb", "SUMMON ORB", 1, "Legend", "Calls one new hero.", "BOSSES AND EVENTS", "SUMMON", "Heroes" },
} :: { { any } }
Demo.Bag = { "All", "Eggs", "Heroes", "Consumables", "Materials", "Kitchen" }

Demo.Pets = { Room = 100 }
-- picture, name, price, what can come out with its chance in percent
Demo.Eggs = {
	{ "EggLeaf", "LEAF EGG", 500, "Green", { { "Sprout", 70 }, { "Pebble", 30 } } },
	{ "EggFire", "FIRE EGG", 900, "Red", { { "Emberling", 60 }, { "Pebble", 40 } } },
	{ "EggMoon", "MOON EGG", 1500, "Purple", { { "Bubble", 75 }, { "Moonbat", 25 } } },
} :: { { any } }

Demo.Guild = { Price = 3000 }
Demo.Guilds = {
	{ "NIGHT OWLS", "Glass", "3A2416", "FFFFFF", "LV 10 - 500K+ PWR" },
	{ "LAST LANTERN", "Wings", "320919", "5C5471", "LV 10 - 750K+ PWR" },
	{ "MIRROR LAKE", "Prism", "130C22", "F04650", "LV 10 - 100K+ PWR" },
	{ "THE GOLDEN SPOON", "Crown", "100A20", "FFD246", "LV 10 - 600K+ PWR" },
	{ "SOFT PAWS", "Wolf", "14206A", "FFFFFF", "LV 10 - ANY POWER" },
	{ "TIDE RUNNERS", "Anchor", "0E3A44", "8EEAFF", "LV 5 - ANY POWER" },
	{ "OLD FOREST", "Tree", "12341E", "5ADC6E", "LV 20 - 1M+ PWR" },
} :: { { any } }

-- guild, name, level, power, hero, VIP level
Demo.Players = {
	{ "", "YOU", 1, "2,151", "CoralBoxer", 0 },
	{ "NIGHT OWLS", "PLAYER2", 72, "216.8K", "InkNinja", 0 },
	{ "SOFT PAWS", "PLAYER3", 68, "88.9K", "TanukiChef", 0 },
	{ "MIRROR LAKE", "PLAYER4", 71, "338.1K", "SnowArcher", 0 },
	{ "GOLDEN SPOON", "PLAYER5", 203, "727.3K", "BonePirate", 9 },
	{ "", "PLAYER6", 12, "9,410", "BloomHealer", 0 },
	{ "OLD FOREST", "PLAYER7", 44, "61.2K", "MossKnight", 0 },
} :: { { any } }

return Demo
