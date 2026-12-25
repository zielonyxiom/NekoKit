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
	Coins = 771,
	Ornaments = 2600,
	Place = "Lantern Bay",
	Clock = "03:23 AM",
	Toast = "You can now afford the Clover Rod! [2x]",
	Weather = { { "Moon", "Night" }, { "Cloud", "Cloudy" }, { "Bolt", "Storm" }, { "Spark", "Shiny" } },

	Quest = {
		Title = "Catch Fish & Upgrade Rod!",
		{ Text = "Catch 2 fish", Have = 1, Need = 2 },
		{ Text = "Sell your fish" },
		{ Text = "Purchase a", Item = "Clover Rod" },
	},
	Slots = {
		{ "Starter\nRod", "Rod" },
		{ "Rods", "RodCurve", "Rods" },
		{ "Items", "Backpack", "Items" },
	},

	Streak = 1,
	-- picture, amount, color
	Days = {
		{ "Coin", "250", "Common" },
		{ "PotionGreen", "x1", "Lime" },
		{ "PotionPurple", "x1", "Rare" },
		{ "Coins", "2,000", "Epic" },
		{ "FlaskPurple", "x2", "Legendary" },
		{ "Coins", "4,000", "Mythic" },
		{ "Boat", "x1", "Secret" },
	},

	-- name, rarity, picture, price in ornaments
	Pass = {
		{ "Luck II Potion", "Rare", "FlaskGreen", 2000 },
		{ "Jingle Bell Bait", "Epic", "BellBow", 4000 },
		{ "Present Lantern", "Epic", "Present", 9000 },
		{ "Snow Globe Float", "Legendary", "Globe", 14000 },
		{ "Holiday Sleigh", "Mythic", "Sleigh", 25000 },
	},
	Skip = 449,

	Luck = { From = "x1", To = "x2", Price = 99 },
	LuckText = "Receive 280% from your base of 140% to obtain Epic fish. Your fish drops will be from: Common -> Epic",

	Ends = "15D 5H 50M 49S",
	Bundle = {
		Left = "6967 LEFT",
		All = "/ 10,000",
		Price = 1499,
		{ "Fishing Pet", "Penguin" },
		{ "Rod Skin", "IceRod" },
		{ "Boat", "Sleigh" },
		{ "Lantern", "Lantern" },
	},
	Spins = { Price = 79, "Lights", "Deer", "Cocoa" },
	Crate = {
		{ "Imp", "Horns", "FF7A9A" },
		{ "Royal", "Crown", "FFE27A" },
		{ "Tidal", "Trident", "7CE8FF" },
		{ "Blizzard", "Snowball", "D8F2FF" },
		{ "Toxic", "Skull", "B8FF5C" },
		{ "Seraph", "Wings", "FFE8C8" },
		{ "Coral", "Shell", "C8A8FF" },
	},
	-- chance, name, picture, color, what it does
	Egg = {
		{ "51%", "Snowy Owl", "Owl", "Rare", "BoltGold" },
		{ "20%", "Happy Cookie", "Cookie", "Epic", "Clover" },
		{ "15%", "Polar Cub", "Cub", "Epic", "BoltGold" },
		{ "8%", "Snowman", "Snowman", "Legendary", "FishHook" },
		{ "5%", "Toy Soldier", "Soldier", "Mythic", "FishHook" },
		{ "1%", "Ginger Sleigh", "Ginger", "Secret", "FishHook" },
	},
	EggPrices = { 109, 327, 545 },
	EggHelp = { { "Clover", "Luck Boost" }, { "BoltGold", "Increase Reel Speed" }, { "FishHook", "Fishes with you!" } },
	Coinpacks = {
		{ "1,000", "Coin", 25, "Rare" },
		{ "5,000", "Coins", 99, "Epic" },
		{ "15,000", "Chest", 249, "Legendary" },
	},

	Stones = {
		{
			Name = "Super Enchant Stone",
			Text = "Supercharge your Fishing Rod!",
			Picture = "StoneGold",
			Kind = "Super",
			Price = 49,
			{ "Spectral I - 20%", "8CF0C8" },
			{ "Doomed I - 20%", "FF3A5C" },
			{ "Mighty I - 20%", "FFB070" },
			{ "Shape Hunter II - 20%", "8C7CF0" },
			{ "Lucky Leaf II - 20%", "A8F05C" },
		},
		{
			Name = "Enchant Stone",
			Text = "Apply a random buff to your Fishing Rod!",
			Picture = "StoneGrey",
			Kind = "Stone",
			Price = 29,
			{ "Moonlit I - 7.5%", "5C7CF0" },
			{ "Gleaming I - 7.5%", "B8ECFF" },
			{ "Storm Rider I - 7.5%", "3CE0C8" },
			{ "Spectral I - 5%", "FF9CE0" },
			{ "Scholar I - 7.5%", "38C88C" },
			{ "Shape Hunter I - 10%", "8C7CF0" },
			{ "Doomed I - 5%", "FF3A5C" },
			{ "Giant Hunter I - 7.5%", "7A98F0" },
			{ "Winder I - 7.5%", "8CF8D0" },
			{ "Treasure I - 7.5%", "FFC84C" },
		},
	},
	IndexStone = { "Runic Enchant Stone", "StoneRed" },
	Index = {
		{ "Secret Hunter II", "FFFFFF", "+500% Secret chance" },
		{ "Gleaming II", "B8ECFF", "+20% Shiny fish chance" },
		{ "Scholar II", "38C88C", "x2 XP from all fish catches" },
		{ "Shark Hunter II", "FF8A2A", "Shark chances up by +275%" },
		{ "Doomed II", "FF3A5C", "+60% luck, -20% reel speed" },
		{ "Mighty II", "FFB070", "Reel in 35% faster" },
		{ "Lucky Leaf III", "A8F05C", "+80% luck" },
		{ "Treasure II", "FFC84C", "Fish sell for 40% more" },
	},
}
