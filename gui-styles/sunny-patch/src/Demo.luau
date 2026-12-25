--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Demo: what the screens show in the example. Replace it with the data of your game.
return {
	Money = 452782,
	Pumpkins = 0,
	Event = { Name = "Pumpkin Night", Left = 506 }, -- seconds
	Day = { Left = 134, Long = 185, Night = 60 },
	Friends = 0,
	Upgrades = 9, -- how many can be bought
	Deal = { "Weekly\nDeal", "Plot", "110" },
	Slots = { "Banana", "Beet" },

	-- the shop
	Star = {
		Name = "KING-GNOME",
		Left = "ONLY 1,041/2,000 LEFT!",
		Text = "Does 140% your best gnome!",
		Picture = "Knight",
		Price = "1,099",
	},
	Eggs = {
		{ "Unicorn", "50%", { "FFF03C", "F0A81E" } },
		{ "Squid", "30%", { "FF8A1E", "B43CF0" } },
		{ "Dragon", "15%", { "FFC41E", "3CC8A0", "8A3CF0" } },
		{ "Serpent", "4%", { "FF8A1E", "FFF03C" } },
		{ "Abyss", "1%", { "C83CF0", "FF1E3C" } },
	},
	EggPrices = { { "1 EGG", "49" }, { "5 EGGS", "189" }, { "10 EGGS", "249" } },
	Pack = {
		Name = "RAIN PACK",
		Left = "ONLY 3,176/3,999 LEFT!",
		Text = "Waters all plants by itself!",
		Picture = "Sprinkler",
		Price = "499",
	},
	Luck = { From = "1x", To = "2x", Text = "lasts for 15 minutes", Price = "49" },
	Vip = { { "Dollar", "1.5X CASH" }, { "Clover", "+150% LUCK" }, { "Crown", "CHAT TAG" }, Price = "180" },
	Passes = {
		{ "Auto Roll", "Rolls Gnomes while AFK", "170", "Robot", "RingGold" },
		{ "Lucky Rolls", "Insane luck when rolling gnomes", "70", "CloverIce" },
		{ "Auto Sell", "Sell fruit when you collect it", "80", "Pile", "RingGreen" },
	},
	Boosts = {
		{ "2x Luck", "30 minutes of luck", "39", "Clovers" },
		{ "2x Cash", "30 minutes of double cash", "49", "Dollar" },
		{ "2x Growth", "30 minutes of fast plants", "29", "CanBlue" },
	},

	-- the upgrade trees. Column, row (half a hexagon each), what it is. A Group opens the tree of its name.
	Tree = {
		Main = {
			{ 0, 0, "Done", "Garden", "Plot" },
			{ 0, 2, "Done", "Grow Speed", "Can" },
			{ 1, -1, "Done", "+2 Rolls", "Well" },
			{ 2, -2, "Done", "+3 Rolls", "Well" },
			{ 3, -3, "Done", "+4 Rolls", "Well" },
			{ 3, -5, "Done", "+5 Rolls", "Well" },
			{ 4, -4, "Buy", "+6 Rolls", "Well", 649000 },
			{ 5, -3, "Buy", "Rebirth 4\nRequired", "Rebirth" },
			{ 1, -3, "Done", "Luck I", "Clover" },
			{ 0, -4, "Done", "Luck II", "Clover" },
			{ 0, -6, "Done", "Luck III", "Clovers" },
			{ 1, -7, "Done", "Super Luck I", "CloverPink" },
			{ 2, -8, "Done", "Super Luck II", "CloverPink" },
			{ 3, -9, "Buy", "Super Luck III", "CloverPink", 198500 },
			{ 4, -8, "Hidden", "Super Luck IV", "CloverPink", 400000 },
			{ 2, 0, "Done", "Roll Speed I", "HatWell" },
			{ 3, 1, "Done", "Roll Speed II", "HatWell" },
			{ 4, 2, "Done", "Roll Speed III", "HatWell" },
			{ 5, 1, "Done", "Roll Speed IV", "HatWell" },
			{ 6, 2, "Done", "Roll Speed V", "HatWell" },
			{ 7, 3, "Done", "Roll Speed VI", "HatWell" },
			{ 8, 4, "Done", "Roll Speed VII", "HatWell" },
			{ 7, 5, "Buy", "Roll Speed VIII", "HatWell", 125000 },
			{ 6, 6, "Hidden", "Roll Speed IX", "HatWell", 300000 },
			{ -1, -1, "Buy", "Expansion 1", "Plot", 30000 },
			{ -2, -2, "Hidden", "Expansion 2", "Plot", 90000 },
			{ -1, -7, "Group", "Gnomes", "Gnomes" },
			{ -1, 3, "Group", "Player", "Player" },
			{ 1, 3, "Group", "Plants", "Pile" },
		},
		Gnomes = {
			{ 0, 0, "Done", "+1 Gnome", "Gnome" },
			{ 1, -1, "Buy", "+2 Gnomes", "Gnomes", 45000 },
			{ 2, -2, "Hidden", "+3 Gnomes", "Gnomes", 120000 },
			{ -1, -1, "Buy", "Fast Hands", "Knight", 80000 },
		},
		Player = {
			{ 0, 0, "Done", "Speed I", "Player" },
			{ 0, -2, "Done", "Speed II", "Player" },
			{ 1, -3, "Buy", "Speed III", "Player", 60000 },
			{ -1, 1, "Buy", "Backpack", "Basket", 25000 },
			{ -2, 2, "Hidden", "Backpack II", "Basket", 75000 },
		},
		Plants = {
			{ 0, 0, "Done", "Fresh Seeds", "Carrot" },
			{ 1, 1, "Done", "Big Fruit", "Pumpkin" },
			{ 2, 0, "Buy", "Giant Fruit", "Melon", 110000 },
			{ 0, -2, "Buy", "Golden Fruit", "Banana", 90000 },
			{ 1, -3, "Hidden", "Frozen Fruit", "Grapes", 200000 },
		},
	},

	Rebirth = {
		From = 1,
		Need = 5000000,
		Rewards = {
			{ "CloverPink", "Luck Multi", "x1.3" },
			{ "Gnome", "Max Gnome", "+1" },
			{ "Dollar", "+10,000 $", "" },
		},
		Items = { { "Knight", "Giant Knight Gnome" }, { "Gnomes", "Giant Triple Gnome" } },
		Warning = "[WARNING]: You will lose all $$$ and Plants you have when\nrebirthing",
	},

	-- picture, weight (nothing: not found yet), which tab
	Fruits = {
		{ "Carrot", "0.96 kg", "Main" },
		{ "Corn", "2.99 kg", "Main" },
		{ "Beet", nil, "Night" },
		{ "Pumpkin", "5.52 kg", "Event" },
		{ "Melon", "4.9 kg", "Main" },
		{ "Grapes", "3.77 kg", "Main" },
		{ "Custard", "4.29 kg", "Night" },
		{ "Eggplant", nil, "Night" },
		{ "Dragonfruit", nil, "Event" },
		{ "Cactus", nil, "Night" },
		{ "Strawberry", nil, "Main" },
		{ "Pile", nil, "Event" },
		{ "Apple", "1.2 kg", "Main" },
		{ "Banana", "0.7 kg", "Main" },
		{ "Clovers", nil, "Event" },
	},
	Gnomes = {
		{ "Gnome", "Level 4", "Main" },
		{ "Gnomes", "Level 1", "Main" },
		{ "Knight", nil, "Event" },
	},
	Pets = {
		{ "Dog", "2x", "Main" },
		{ "Frog", "1x", "Main" },
		{ "Bee", "3x", "Night" },
		{ "Unicorn", nil, "Event" },
		{ "Squid", nil, "Night" },
		{ "Dragon", nil, "Event" },
		{ "Serpent", nil, "Event" },
		{ "Abyss", nil, "Night" },
	},
	-- name, color of its letters, color it gives to the fruits
	Shades = {
		{ "Normal", { "FFFFFF", "FFFFFF" }, "FFFFFF" },
		{ "Golden", { "FFC41E", "FF9A1E" }, "FFD23C" },
		{ "Diamond", { "5CB4FF", "7A9CF0" }, "8CD0FF" },
		{ "Shiny", { "FFFFFF", "C0B4F0" }, "E8E0FF" },
		{ "Frozen", { "5CE0FF", "3CA8F0" }, "5CC8FF" },
		{ "Charged", { "3CE8FF", "5CF0E0" }, "3CF0F0" },
		{ "Cursed", { "B45CFF", "8A3CE0" }, "A03CF0" },
		{ "Toxic", { "3CF05A", "1EB43C" }, "5CF03C" },
		{ "NIGHT", { "E0C8FF", "A88CF0" }, "7A5CD0" },
		{ "Solar", { "FFF03C", "FF9A1E" }, "FFA01E" },
		{ "Aurora", { "3CF0C8", "8AA8FF", "F08CF0" }, "8CF0D0" },
		{ "Disco", { "FF5CC8", "B45CFF", "5CC8FF" }, "FF7AD8" },
		{ "Rave", { "FFFFFF", "FFC87A" }, "FFB48C" },
		{ "Fiesta", { "FF7A3C", "FF3C5C" }, "FF7A5C" },
	},
	Found = 14,
	All = 59,
	Steps = { { 25, "+1%" }, { 50, "+3%" }, { 75, "+5%" }, { 100, "+10%" } },

	Season = "Season ends in 5d 3h",
	-- name, earned, money, souls
	Clans = {
		{ "[LEAF] Leaf Legends", "600.79q$ earned", "500t$", "1,000 Souls" },
		{ "[DIRT] Dirt Diggers", "9.31q$ earned", "250t$", "750 Souls" },
		{ "[SUN] Sunrise Crew", "2.67q$ earned", "100t$", "600 Souls" },
		{ "[BUZZ] Busy Bees", "2.2q$ earned", "25t$", "400 Souls" },
		{ "[ROOT] Deep Roots", "1.94q$ earned", "25t$", "400 Souls" },
		{ "[RAIN] Rain Dance", "1.1q$ earned", "10t$", "250 Souls" },
	},
	Members = {
		{ "Farmer Finn", "1.2t$ earned", "Leader", "340 Souls" },
		{ "Rosie Rake", "840b$ earned", "Helper", "210 Souls" },
		{ "Mr. Mulch", "96b$ earned", "Member", "58 Souls" },
	},

	Items = {
		{ "Basic Sprinkler", "1.25x", "Crop Growth", "Speed (2min)", "Rare", 1, 40000, "Sprinkler" },
		{ "Golden Sprinkler", "1.75x", "Crop Growth", "Speed (3min)", "Rare", 3, 125000, "SprinklerGold" },
		{ "Basic Watering Can", "10s", "Reduces growth", "of one plant", "Rare", 1, 15000, "CanBlue" },
		{ "Green Watering Can", "30s", "Reduces growth", "of one plant", "Epic", 2, 60000, "Can" },
	},
	Restock = { Left = 164, Price = 39 },
}
