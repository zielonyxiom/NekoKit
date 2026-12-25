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

local W, Italic = Enum.FontWeight, Enum.FontStyle.Italic
local MONT = "rbxasset://fonts/families/Montserrat.json"

Look.Font = {
	Title = Font.new(MONT, W.Bold), -- nearly everything
	Heavy = Font.new(MONT, W.ExtraBold), -- prices, big numbers
	Small = Font.new(MONT, W.SemiBold, Italic), -- the small print
	Party = Font.new("rbxasset://fonts/families/FredokaOne.json", W.Regular), -- titles of the event
	Plain = Font.new("rbxasset://fonts/families/Arimo.json", W.Bold), -- cards of the event
}

Look.Ink = "14161A"
Look.Glass = { Body = "0E0F11", Strip = "2A2E31" }

-- fill, foot below it, line around it, rim inside it, ink around its letters
Look.Button = {
	Green = {
		Fill = { "B4EC5E", "7FDB58", "4CC65C" },
		Foot = "2E8C42",
		Line = "24572C",
		Rim = "D6FF8E",
		Ink = "2C5A2E",
		Round = 7,
	},
	Grey = {
		Fill = { "9AA0A6", "7C8288", "63696F" },
		Foot = "3F4449",
		Line = "24272A",
		Rim = "C4C9CE",
		Ink = "2F3337",
		Round = 7,
	},
	Robux = {
		Fill = { "4CE070", "2FEE52", "2FEE52" },
		Foot = "1C9A3C",
		Line = "14572A",
		Rim = "6FF08C",
		Ink = "0C0F0D",
		Round = 8,
	},
	Gift = {
		Fill = { "F7DC86", "E5AF3A", "CF8E1C" },
		Foot = "7E5210",
		Line = "4A2F08",
		Rim = "FFF3C4",
		Ink = "4A2F08",
		Round = 5,
	},
	-- the event
	Gold = {
		Fill = { "FFF08A", "FFC93C", "FB9A1E" },
		Foot = "B4560C",
		Line = "7A3408",
		Rim = "FFF6D8",
		Fade = { 0, 0, 0 },
		Edge = 3.5,
		Ink = "8A3E10",
		Round = 7,
		Shine = true,
	},
	More = {
		Fill = { "6FE4FF", "35B8E8" },
		Foot = "1A7FB0",
		Line = "0B3C58",
		Rim = "C2F6FF",
		Ink = "0E2A3A",
		Round = 5,
	},
	Crate = {
		Fill = { "1FE07E", "14B8D8" },
		Foot = "0A6FB0",
		Line = "062E3A",
		Rim = "7DFFC8",
		Ink = "0A3440",
		Round = 6,
	},
	Enchant = {
		Fill = { "8A2BFF", "C23BF0" },
		Foot = "5A1AA0",
		Line = "240A4A",
		Rim = "C98CFF",
		Ink = "2A0C50",
		Round = 6,
	},
	Coins = {
		Fill = { "FFDD5E", "F7B032" },
		Foot = "A86A10",
		Line = "4A2C06",
		Rim = "FFF1B4",
		Ink = "5A3608",
		Round = 6,
	},
}

-- edge and inside of a card, the light rays and the soft shape behind its picture
Look.Rarity = {
	Common = {
		Edge = { "FFFFFF", "FFFFFF" },
		Fill = { "FBF6F3", "BDB9B8", "3E3B3C" },
		Ray = "3A3636",
		Clear = 0.82,
		Pill = "4A4646",
		PillClear = 0.62,
	},
	Lime = {
		Edge = { "C8FF5C", "B4F848" },
		Fill = { "7FA136", "66802E", "33382C" },
		Ray = "C8F060",
		Clear = 0.76,
		Pill = "A8D048",
		PillClear = 0.72,
	},
	Rare = {
		Edge = { "62ACFF", "4E98F4" },
		Fill = { "466FAE", "34578E", "2B3038" },
		Ray = "5EA4FF",
		Clear = 0.72,
		Pill = "4C8CE0",
		PillClear = 0.66,
	},
	Epic = {
		Edge = { "BC80FF", "A468F0" },
		Fill = { "7048A4", "573A84", "332F3E" },
		Ray = "B078F4",
		Clear = 0.72,
		Pill = "9860DC",
		PillClear = 0.64,
	},
	Legendary = {
		Edge = { "FFE47A", "FFB52A" },
		Fill = { "94691E", "7C581C", "3C342A" },
		Ray = "FFC452",
		Clear = 0.72,
		Pill = "D09A34",
		PillClear = 0.62,
	},
	Mythic = {
		Edge = { "FF2222", "7A0404" },
		Fill = { "A01A1C", "841A1E", "3C3034" },
		Ray = "FF3030",
		Clear = 0.70,
		Pill = "D02424",
		PillClear = 0.6,
	},
	Secret = {
		Edge = { "1CFF98", "10C8C4", "0A92FF" },
		Fill = { "1F9A58", "1A7C62", "1D4E56" },
		Ray = "1CF4E4",
		Clear = 0.48,
		Pill = "20B4A8",
		PillClear = 0.45,
	},
}

Look.Banner = {
	Luck = { Fill = { "7BF78A", "D9FFD0", "F2FFE8" }, Edge = { "14DE3C", "22F04A" } },
	Bundle = { Fill = { "4E0710", "7E0F1E", "660B16" }, Edge = { "F0A824", "FFD23C", "FFEA6A" } },
	Show = { Fill = { "0B1B4C", "0C2A66", "081440" }, Edge = { "E8921C", "FFC23A", "FFE062" } },
	Crate = { Fill = { "5A2FC4", "7A44E4", "6A38D0" }, Edge = { "B98CFF", "D8B8FF" } },
	Items = { Fill = { "3A2A14", "5A4018", "3A2A14" }, Edge = { "FFC23A", "FFE27A" } },
	Super = {
		Fill = { "E9A93C", "8FD878", "58D8D0", "7A8CF0", "C864D8", "E88A4C", "E6B83A" },
		Turn = 0,
		Edge = { "FFE27A", "FFC23A" },
		Thick = 3,
	},
	Stone = { Fill = { "43168C", "8A3CC8", "C24AE0", "9A28C0" }, Turn = 0, Edge = { "8A4CE0", "6A2CC0" }, Thick = 2 },
}

-- the event window
Look.Event = {
	Frame = { "FFEFA0", "F6BE48", "D98A1C" },
	Rust = "6A2C08",
	Head = { "4A0716", "640B20" },
	Body = { "84122C", "720E26" },
	Dark = "3E0614",
	Well = "4A0818",
	Card = { "D8223E", "B4183A", "8A1230" },
	Green = { "2E8A4A", "2A7A3E", "275A20" },
}

Look.Text = {
	Streak = { "FFC27A", "FF8A3C" },
	Gold = { "FFF0A0", "FFB83C" },
	Coin = { "FFE66A", "FFC02A" },
	Boost = { "D8FF3C", "7CE01C" },
	Ice = { "D2F6FF", "8FD6F2" },
	Super = { "8FD6F2", "D8F6FF", "FFFFFF" },
	Stone = { "B46CFF", "E4C8FF" },
	Index = { "FFFFFF", "F08CFF", "D41CF4" },
	Rods = { "4CD8FF", "2AA8F0" },
	Items = { "FFE9A8", "F6C25A" },
	Red = { "FF5A78", "FF2850" },
}

return Look
