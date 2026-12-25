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

local W = Enum.FontWeight
local MONT = "rbxasset://fonts/families/Montserrat.json"

Look.Font = {
	Hand = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", W.Bold), -- nearly everything
	Bold = Font.new(MONT, W.Bold), -- names under icons, prices in Robux
	Black = Font.new(MONT, W.Heavy), -- names of offers, the next event
}

Look.Ink = "000000"

Look.Button = {
	Orange = { Fill = { "FFC400", "FF8A00" } },
	Green = { Fill = { "ACF200", "2CD600" } },
	Cyan = { Fill = { "00F0FF", "0090FF" } },
	Lime = { Fill = { "A8F000", "5CD800" }, Shine = true },
	Purple = { Fill = { "B45CFF", "8A24E0" } },
	Red = { Fill = { "FF0A0A", "A80000" }, Thick = 3 },
	Dim = { Fill = { "5A8000", "0E6A00" } },
	-- tabs of the index
	All = { Fill = { "1EA8FF", "1490FF" }, Round = 3 },
	Main = { Fill = { "8CE800", "20CC10" }, Round = 3 },
	Night = { Fill = { "B45CFF", "8A2CF0" }, Round = 3 },
	Event = { Fill = { "FFA800", "FF4A00" }, Round = 3 },
}

Look.Banner = {
	Sky = { Fill = { "00F4FF", "0084FF" } },
	Leaf = { Fill = { "00DC28", "7CE85A" } },
	Luck = { Fill = { "0C2A08", "020602" }, Edge = { "5CF020", "28C81E" }, Clear = { 0.12, 0.05 } },
	Paper = { Fill = { "E8E0DC", "C8BEBA" } },
}

-- the hexagons: Done is bought, Group opens a tree of its own, Buy is next, Hidden comes later
Look.Hex = {
	Done = { Fill = { "8CC8FF", "3494FA" }, Edge = "FFFFFF", Clear = 0, Over = 3 },
	Group = { Fill = { "FFB400", "FF8600" }, Edge = "FFFFFF", Clear = 0, Over = 4 },
	Buy = { Fill = { "2E2E2E", "1E1E1E" }, Edge = "080808", Clear = 0.08, Over = 2 },
	Hidden = { Fill = { "303030", "222222" }, Edge = "2A2A2A", Clear = 0.3, Over = 1 },
}

Look.Text = {
	Gold = { "FFDC1E", "FFB010" },
	Red = { "FF3A2A", "FF1A10" },
	Pink = { "FF2AD8", "E000B0" },
	Lime = { "7CF03A", "3CD41E" },
	Rainbow = { "FF5A3C", "FFC83C", "5CF05A", "3CC8FF", "B45CFF" },
}

return Look
