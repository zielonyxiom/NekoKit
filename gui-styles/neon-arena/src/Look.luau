--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Look: every color and the font of the style. Change it here and all screens follow.
-- The frames are black with a line of light, so one color is enough for a button, a window or a tile.
local Look = {}

local FONT = "rbxasset://fonts/families/Montserrat.json"
Look.Font = Font.new(FONT, Enum.FontWeight.ExtraBold)
Look.Thin = Font.new(FONT, Enum.FontWeight.SemiBold)
Look.Lean = Font.new(FONT, Enum.FontWeight.ExtraBold, Enum.FontStyle.Italic) -- titles and tabs
Look.Fat = Font.new(FONT, Enum.FontWeight.Heavy, Enum.FontStyle.Italic) -- the biggest words

Look.Ink = "07060D" -- the line around letters

Look.Neon = {
	Green = "4DFF1F",
	Lime = "B6FF2E",
	Magenta = "FF2BE6",
	Pink = "FF3D8B",
	Purple = "A02BFF",
	Violet = "6A3DFF",
	Blue = "2E9BFF",
	Cyan = "22D3FF",
	Orange = "FF8A1F",
	Gold = "FFC928",
	Red = "FF2440",
	White = "FFFFFF",
	Grey = "74748A",
}

-- icons of light run from the first color at the top to the second one
Look.Icon = {
	Green = { "C8FF1F", "3DFF2B" },
	Lime = { "E8FF4A", "8CFF1F" },
	Magenta = { "FF1FF4", "FF2496" },
	Pink = { "FF5AA8", "FF1F5A" },
	Purple = { "D24BFF", "7A1FFF" },
	Violet = { "9A6BFF", "5A2BFF" },
	Blue = { "4FC3FF", "1F7BFF" },
	Cyan = { "7CF4FF", "1FB4FF" },
	Orange = { "FFB81F", "FF6A00" },
	Gold = { "FFF04A", "FFA51F" },
	Red = { "FF4A5C", "FF0A2E" },
	Grey = { "B4B4C6", "7C7C92" },
}

-- full buttons run from the first color at the top to the second one at the bottom
Look.Button = {
	Green = { "1FB82E", "9BFF2B" },
	Purple = { "7414FF", "FF2BF4" },
	Blue = { "0A7BFF", "2BE4FF" },
	Orange = { "FF6A00", "FFC928" },
	Red = { "D8102E", "FF5A4A" },
	Gold = { "FF9A00", "FFE94A" },
	Grey = { "3A3A46", "7C7C8E" },
}

-- the title of each window runs from left to right
Look.Title = {
	Play = { "0A6BFF", "2BF0E4", "22B8FF" },
	Inventory = { "FF6A00", "FFE600", "FF8A1F" },
	Shop = { "6A14FF", "FF00F5", "B52BFF" },
	Career = { "FF6A00", "FFE600", "FF8A1F" },
	Clan = { "00D93A", "F2FF00", "2BFF4A" },
	Settings = { "6A14FF", "FF00F5", "FFFFFF" }, -- the third color is the line around the window
}

Look.Home = { "FFFFFF", "17131F" } -- plate and words of the team at home
Look.Away = { "0C0B11", "FFFFFF" }

Look.Text = {
	White = "FFFFFF",
	Dim = "A7A7B8",
	Gold = "FFD21F",
	Green = "7CFF3A",
	Red = "FF4052",
	Cyan = "38D8FF",
}

-- how rare something is, from often to almost never
Look.Rare = {
	Common = "5CF02A",
	Rare = "2E9BFF",
	Legendary = "FF2E3E",
	Godly = "FFDD1F",
	Secret = "9A3DFF",
}
Look.Order = { "Common", "Rare", "Legendary", "Godly", "Secret" }

return Look
