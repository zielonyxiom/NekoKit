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
	Goal = "Hatch the egg",
	Power = "1k",
	Cash = "$0",
	Level = "32",
	Night = "in 4m 44s",
	Tool = "Yarn",

	Passes = {
		{
			Card = "Lime",
			Title = "2x Cash",
			Text = "Gives you 2x Cash\ngain!",
			Picture = "Cash",
			Times = { "C6FF4A", "22E615" },
			TimesLine = "0F4A0B",
			Price = 149,
		},
		{
			Card = "Cyan",
			Title = "2x Hatch Speed",
			Text = "Eggs on plot hatch\n2x faster!",
			Picture = "EggCrack",
			Times = { "FFF04A", "FFB012" },
			TimesLine = "5A3300",
			Price = 199,
		},
	},
	-- four small cards, then two wide ones
	Packs = {
		{ "+100k", 79 },
		{ "+1m", 249 },
		{ "+10m", 699 },
		{ "+50m", 1499 },
		{ "+500m", 1999 },
		{ "+1b", 2999 },
	},
	PowerPictures = { "Power2", "Power3", "Power6", "PowerBag", "PowerChest", "PowerBags" },
	CashPictures = { "Cash2", "Cash3", "Cash6", "CashBag", "CashChest", "CashBags" },

	Worlds = {
		{
			Name = "Peaceful Lake",
			Banner = "Lake",
			Egg = "Egg",
			Pets = {
				{ Picture = "PetDuck", Name = "Duck", Rarity = "Common", Rate = "$12" },
				{ Picture = "PetHen", Name = "Hen", Rarity = "Common", Rate = "$18" },
				{ Picture = "PetFrog", Name = "Frog", Rarity = "Uncommon", Rate = "$45" },
				{ Picture = "PetMouse", Name = "Mouse", Rarity = "Uncommon", Rate = "$60", Found = false },
				{ Picture = "PetPig", Name = "Pig", Rarity = "Rare", Rate = "$140", Found = false },
				{ Picture = "PetPenguin", Name = "Penguin", Rarity = "Epic", Rate = "$420", Found = false },
				{ Picture = "PetCat", Name = "Cat", Rarity = "Legendary", Rate = "$1.2k", Found = false },
				{ Picture = "PetDragon", Name = "Dragon", Rarity = "Mythic", Rate = "$9k", Found = false },
			},
		},
		{
			Name = "Garden Party",
			Banner = "Garden",
			Egg = "EggSpot",
			Pets = {
				{ Picture = "PetMouse", Name = "Mouse", Rarity = "Common", Rate = "$60", Found = false },
				{ Picture = "PetCat", Name = "Cat", Rarity = "Uncommon", Rate = "$90", Found = false },
				{ Picture = "PetPig", Name = "Pig", Rarity = "Rare", Rate = "$210", Found = false },
				{ Picture = "PetHen", Name = "Hen", Rarity = "Uncommon", Rate = "$95", Found = false },
				{ Picture = "PetBunny", Name = "Bunny", Rarity = "Epic", Rate = "$640", Found = false },
				{ Picture = "PetHog", Name = "Hedgehog", Rarity = "Epic", Rate = "$700", Found = false },
				{ Picture = "PetFrog", Name = "Frog", Rarity = "Legendary", Rate = "$2k", Found = false },
				{ Picture = "PetPenguin", Name = "Penguin", Rarity = "Secret", Rate = "$50k", Found = false },
			},
		},
		{
			Name = "Magical Forest",
			Banner = "Forest",
			Egg = "EggGold",
			Pets = {
				{ Picture = "PetFox", Name = "Fox", Rarity = "Common", Rate = "$150", Found = false },
				{ Picture = "PetHog", Name = "Hedgehog", Rarity = "Uncommon", Rate = "$230", Found = false },
				{ Picture = "PetBunny", Name = "Bunny", Rarity = "Uncommon", Rate = "$260", Found = false },
				{ Picture = "PetDeer", Name = "Deer", Rarity = "Rare", Rate = "$600", Found = false },
				{ Picture = "PetBear", Name = "Bear", Rarity = "Epic", Rate = "$1.5k", Found = false },
				{ Picture = "PetFox", Name = "Gold Fox", Rarity = "Legendary", Rate = "$4k", Found = false },
				{ Picture = "PetDeer", Name = "Star Deer", Rarity = "Secret", Rate = "$90k", Found = false },
				{ Picture = "PetDragon", Name = "Dragon", Rarity = "Mythic", Rate = "$22k", Found = false },
			},
		},
	},

	Bag = {
		{
			Picture = "PetDuck",
			Name = "Duck",
			Rarity = "Common",
			Rate = "$12",
			Count = "x3",
			Kind = "Pets",
			Value = 60,
		},
		{ Picture = "PetHen", Name = "Hen", Rarity = "Common", Rate = "$18", Count = "x1", Kind = "Pets", Value = 90 },
		{
			Picture = "PetFrog",
			Name = "Frog",
			Rarity = "Uncommon",
			Rate = "$45",
			Count = "x2",
			Kind = "Pets",
			Value = 250,
		},
		{ Picture = "PetPig", Name = "Pig", Rarity = "Rare", Rate = "$140", Count = "x1", Kind = "Pets", Value = 900 },
		{
			Picture = "PetCat",
			Name = "Cat",
			Rarity = "Legendary",
			Rate = "$1.2k",
			Count = "x1",
			Kind = "Pets",
			Value = 7500,
		},
		{ Picture = "Egg", Name = "Egg", Rarity = "Common", Count = "x2", Kind = "Eggs", Value = 25 },
		{ Picture = "EggSpot", Name = "Hen Egg", Rarity = "Uncommon", Count = "x1", Kind = "Eggs", Value = 120 },
	},

	Growing = { { "EggSpot", "Hen Egg" }, { "Egg", "Duck Egg" } },
}
