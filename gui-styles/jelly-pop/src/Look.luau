--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Look: every color, gradient and font of the style. Change it here and all screens follow.
-- A gradient is a list of hex colors, top to bottom unless something else is said.
local Look = {}

local Heavy, Italic = Enum.FontWeight.Heavy, Enum.FontStyle.Italic
local SOURCE = "rbxasset://fonts/families/SourceSansPro.json"
-- Barlow and Work Sans are free fonts of the Creator Store, these ids are the same for everyone
local BARLOW, WORK = "rbxassetid://12187372847", "rbxassetid://12187373327"

Look.Font = {
	Title = Font.new(SOURCE, Heavy), -- windows, buttons, rows
	TitleItalic = Font.new(SOURCE, Heavy, Italic), -- headings, timers
	Card = Font.new(BARLOW, Heavy), -- shop cards, prices, counters
	Wide = Font.new(WORK, Heavy), -- goals, totals
	WideItalic = Font.new(WORK, Enum.FontWeight.ExtraBold, Italic), -- money and power on the HUD
}

Look.Ink = "000000"

-- fill, line around it, rim inside it
Look.Button = {
	Green = { Fill = { "E2FE24", "B4F523", "58DD23" }, Line = "1D430E", Rim = "AEF22F" },
	GreenOff = { Fill = { "7F8F1E", "66851C", "3C7C1A" }, Line = "1D430E", Rim = "6C8E26" },
	Grey = { Fill = { "8194A7", "6C7F91", "465567" }, Line = "16243A", Rim = "62788C" },
	Red = { Fill = { "E8524A", "EE2323", "FF0808" }, Line = "280000", Rim = "FF7F7F" },
	Close = { Fill = { "FF6B55", "F0503F", "D92A20" }, Line = "2A0300", Rim = "FF9A8A" },
	CloseWarm = { Fill = { "FC9A4A", "F0813D", "E03008" }, Line = "2A1500", Rim = "F0906A" },
}

Look.Card = {
	Lime = {
		Fill = { "BADE1C", "DBF716", "B9D818" },
		Side = "8DB94A",
		Rim = "C9F54A",
		Line = "17400E",
		Foot = "36AB1C",
		Glow = "7CC400",
	},
	Cyan = {
		Fill = { "1CAED4", "00E4DC", "1CBCD2" },
		Side = "3C8FC0",
		Rim = "4FE8FF",
		Line = "002B64",
		Foot = "0F6FCB",
		Glow = "00A5E0",
	},
	Aqua = {
		Fill = { "00A9D8", "2BF2DC", "04A8DC" },
		Side = "00A0D8",
		Rim = "0AD2FF",
		Line = "003A6B",
		Foot = "0474C8",
		Glow = "00B7FF",
	},
	Mint = {
		Fill = { "3FE3DC", "74F8E8", "3FE3DC" },
		Side = "2CD2D8",
		Rim = "12F0F0",
		Line = "00514F",
		Foot = "18B7C0",
		Glow = "00E0D0",
	},
	Fire = {
		Fill = { "D8330F", "F26C00", "D6340E" },
		Side = "BB2212",
		Rim = "FF5148",
		Line = "2A0202",
		Foot = "860303",
		Glow = "D01800",
	},
}

Look.Head = {
	Blue = {
		Fill = { "0BE1FF", "14C4FF", "2384FF" },
		Shine = "5E9BFF",
		Glow = "1FB9D8",
		Foot = "1C4FAE",
		Line = "0A2A66",
		Tile = "Diamonds",
	},
	Magenta = {
		Fill = { "EA82F2", "DD44E8", "D828E0" },
		Ends = { "F02CC0", "E03AE0", "D030F0", "C000F4" },
		Shine = "E77CF0",
		Foot = "6E2A8C",
		Line = "2B0A5E",
		Tile = "Waves",
	},
	Purple = { Fill = { "8E2FBE", "B747DC", "DC58F6" }, Side = true, Foot = "29145E", Line = "14082E", Tile = "Shine" },
	Orange = { Fill = { "C0392F", "FF8B18", "F53A2A" }, Side = true, Foot = "301207", Line = "14060A", Tile = "Marks" },
}

Look.Body = {
	Slate = { Fill = { "28343B", "24292F", "191C22" }, Rim = "3A3D44" },
	Violet = { Fill = { "3E3A5A", "36334F", "2E2B45" }, Rim = "4A466B" },
}
Look.Row = { Fill = { "576B81", "46566A", "303B48" }, Rim = "8191A2" }

-- sunken boxes: line around, edge that fades to the bottom, inside
Look.Well = { Line = "0A141E", Edge = { "50565A", "34383D", "1B2027" }, Fill = { "14191D", "0E1114" } }

-- edge of a tile (runs along the frame) and its dark inside
Look.Rarity = {
	Common = { Edge = { "C6DAFF", "93A7D0" }, Fill = { "373C47", "242932" }, Order = 1 },
	Uncommon = { Edge = { "4FDF36", "A8FF2C" }, Fill = { "29400C", "14320C" }, Order = 2 },
	Rare = { Edge = { "00E8FF", "1E8FFF" }, Fill = { "04424A", "07213C" }, Order = 3 },
	Epic = { Edge = { "F51FFF", "8E1FFF" }, Fill = { "430848", "250638" }, Order = 4 },
	Legendary = { Edge = { "FFDF23", "FF9F00" }, Fill = { "463908", "392603" }, Order = 5 },
	Mythic = { Edge = { "FF0000", "5C0C10" }, Fill = { "300404", "4A0000" }, Order = 6 },
	Secret = {
		Edge = { "16F0A0", "1FA8FF", "B52BFF", "FF2030", "FF8A1E", "C8E81E", "10F0C8" },
		Fill = { "05463A", "0B2B4A", "350B4A", "4A1208", "2E3A08" },
		Order = 7,
	},
}

Look.Text = {
	White = { "FFFFFF", "FFFFFF" },
	Gold = { "FF9200", "FFC60A" },
	Sun = { "FFE11A", "FFAE12" },
	Ice = { "FFFFFF", "BFE3FF" },
	Sky = { "7AF6FF", "2FC8FF" },
	Rose = { "FF8080", "D92F35" },
	Lime = { "D4FF2E", "4CF06A" },
	Pink = { "FFC1F5", "FF4DE8" },
	Coral = { "FFD9D4", "FF7A76" },
	Silver = { "FFFFFF", "C3CBEA" },
	Blood = { "FF4A48", "C4141C" },
	Cloud = { "FFFFFF", "D5E4F2" },
	Rainbow = { "9B2BFF", "FF3030", "FF9A1E", "FFE01E", "38F04A", "2BC8FF", "9A7BFF" },
}

-- world headers of the collection book
Look.Banner = {
	Lake = { Fill = { "8AFBFA", "88F3FD", "3AD1F7" }, Edge = "65D6FF", Text = { "E6FDFF", "8FDDF8" }, Line = "2B7FA3" },
	Garden = {
		Fill = { "FFD27E", "FFBE84", "FF7A3C" },
		Edge = "FFB444",
		Text = { "FFE6D2", "FFC79A" },
		Line = "9A5B34",
	},
	Forest = {
		Fill = { "B4FFD2", "93F5BE", "47D292" },
		Edge = "45D59B",
		Text = { "E2FFEC", "A9EFC6" },
		Line = "3C8463",
	},
}

return Look
