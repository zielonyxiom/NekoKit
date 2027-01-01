--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Theme: every color of the template in one place, as hex. World, zones, rarities, HUD, buttons, text.
-- Two colors = a gradient from top to bottom, more = all steps. Color3.fromHex(Theme.World.Grass)
-- The windows, cards and fonts are the ready style Jelly Pop:  gamekit gui jelly-pop <game>
local Theme = {}

-- Measured average of the painted textures. Set the light first, then compare these beside your reference
Theme.World = {
	Grass = "63E901", -- bright, a bit yellow. Patches: 59DF00 to 6DF203
	GrassWarm = "73E804",
	Dirt = "967B4E", -- cliffs are light brown, never grey mud
	Rock = "87A7AF",
	RockDark = "7798A2",
	WoodLight = "C79723",
	WoodDark = "674D0A",
	WoodRed = "B91B20", -- roofs and stalls
	Board = "22283A", -- dark face of a sign, white text on it
	Water = "1FB9EC",
	WaterShallow = "D6F8FF", -- a clear band along the shore
	Foam = "FFFFFF",
}

-- One water color per zone makes twelve places out of one lake. Neighbours differ in hue, not only in light
Theme.Zones = {
	{ Mood = "pond", Water = "1FB9EC", Rock = "87A7AF" },
	{ Mood = "farm", Water = "4CCB72", Rock = "87A7AF" },
	{ Mood = "city", Water = "2A6BE8", Rock = "9FB0CC" },
	{ Mood = "beach", Water = "6FF0E2", Rock = "D9CCB8" },
	{ Mood = "mushrooms", Water = "8B63E6", Rock = "7C92C4" },
	{ Mood = "snow", Water = "96DCFA", Rock = "A9BEDC" },
	{ Mood = "desert", Water = "0FAE96", Rock = "DDA468" },
	{ Mood = "candy", Water = "FF66BE", Rock = "8A5236" },
	{ Mood = "swamp", Water = "5E8A2E", Rock = "7A6A84" },
	{ Mood = "volcano", Water = "FF5A0A", Rock = "76666E" },
	{ Mood = "crystal", Water = "2B3FB8", Rock = "5268B8" },
	{ Mood = "moon", Water = "1E1D52", Rock = "B9B2DC" },
}

-- Edge of a tile, its dark inside, and the lighter pair for the written name
Theme.Rarity = {
	Common = { Edge = { "C6DAFF", "93A7D0" }, Fill = { "373C47", "242932" }, Name = { "FFFFFF", "FFFFFF" } },
	Uncommon = { Edge = { "4FDF36", "A8FF2C" }, Fill = { "29400C", "14320C" }, Name = { "7CF04A", "B4FF3C" } },
	Rare = { Edge = { "00E8FF", "1E8FFF" }, Fill = { "04424A", "07213C" }, Name = { "3CF0FF", "46AEFF" } },
	Epic = { Edge = { "F51FFF", "8E1FFF" }, Fill = { "430848", "250638" }, Name = { "FF9BFF", "D66BFF" } },
	Legendary = { Edge = { "FFDF23", "FF9F00" }, Fill = { "463908", "392603" }, Name = { "FFDF23", "FF9F00" } },
	Giant = { Edge = { "FF8A4C", "FF1F5A" }, Fill = { "57101F", "33060F" }, Name = { "FFA05C", "FF3568" } },
	Mythic = { Edge = { "FF0000", "5C0C10" }, Fill = { "300404", "4A0000" }, Name = { "FF8A7A", "FF3B3B" } },
	Secret = {
		Edge = { "16F0A0", "1FA8FF", "B52BFF", "FF2030", "FF8A1E", "C8E81E", "10F0C8" },
		Fill = { "05463A", "0B2B4A", "350B4A", "4A1208", "2E3A08" },
		Name = { "16F0A0", "1FA8FF", "B52BFF", "FF2030", "FF8A1E", "C8E81E", "10F0C8" },
	},
}

-- HUD button and the head of the window it opens share the same colors, so people always know where they are
Theme.Hud = {
	Shop = { "FF5A4E", "FF9330", "FFDC3A", "6ADF3C", "2FD6B4", "3E9BFF", "9A56FF", "FF56C4" },
	Index = { "4F86A6", "22A5D6", "10C2FF" },
	Creatures = { "E07A10", "FFA800" },
	Tools = { "C8204A", "FF3A2E" },
	Rewards = { "0FA874", "16DC5C" },
}

-- Fill, the dark line in a tone of the same color, and the light rim inside it
Theme.Button = {
	Buy = { Fill = { "E2FE24", "B4F523", "58DD23" }, Line = "1D430E", Rim = "AEF22F" },
	TooPoor = { Fill = { "E8524A", "EE2323", "FF0808" }, Line = "280000", Rim = "FF7F7F" },
	Off = { Fill = { "8194A7", "6C7F91", "465567" }, Line = "16243A", Rim = "62788C" },
	Close = { Fill = { "FF6B55", "F0503F", "D92A20" }, Line = "2A0300", Rim = "FF9A8A" },
}

Theme.Window = { Body = { "28343B", "24292F", "191C22" }, Rim = "3A3D44", Row = { "576B81", "46566A", "303B48" } }

Theme.Text = {
	White = { "FFFFFF", "FFFFFF" },
	Money = { "D4FF2E", "4CF06A" },
	Gold = { "FF9200", "FFC60A" },
	Power = { "7AF6FF", "2FC8FF" }, -- the stat you train
	Warning = { "FF8080", "D92F35" },
	Line = "000000", -- black outline, about 5% of the letter size
}

-- The guide arrow of the tutorial: red, in a black shell with the same distance on every side
Theme.Guide = { Arrow = "FF2A1E", Shell = "0A0A0A" }

return Theme
