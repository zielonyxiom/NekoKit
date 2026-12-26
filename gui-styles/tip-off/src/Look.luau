--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Look: every color and the font of the style. Change it here and all screens follow.
-- A button needs one color. Kit makes its bright rim and its shade from it.
local Look = {}

Look.Font = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
Look.Thin = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Medium)

Look.Ink = "0A0D26" -- the line around letters

-- the two teams, also used for good and bad
Look.Home = "35F2C2"
Look.Away = "FF4F79"

Look.Button = {
	Green = "3FD37A",
	Red = "F0405F",
	Gold = "FFC63D",
	Blue = "3E8BFF",
	Purple = "9A5CFF",
	Mint = "2CDDB2",
	Grey = "6E7AB4", -- off, or another tab
	Dark = "2A3576",
	Lucky = "FFFFFF", -- the one with many colors, see Look.Lucky
}
Look.Lucky = { "FF4F9A", "9A5CFF", "35C8F2", "FFC63D" }

Look.Panel = { Top = "2B377C", Low = "151B45" } -- the metal of windows
Look.Well = { Top = "0B0F2C", Low = "141A42" } -- holes in the metal: text, lists, pictures
Look.Tile = { Top = "26317A", Low = "161C4A" } -- things in a list
Look.Back = { Top = "24328C", Low = "0B0F2C" } -- behind the big screens

Look.Hex = { -- the round row of buttons in the lobby
	Styles = "FFC63D",
	Auras = "FF5FC0",
	Locker = "3E8BFF",
	Play = "35F28A",
	Shop = "FF4F62",
	Stats = "35C8F2",
	Codes = "A56BFF",
}

Look.Text = {
	White = "FFFFFF",
	Cream = "FFF4DC",
	Dim = "A9B4E8",
	Gold = "FFD34D",
	Mint = "35F2C2",
	Red = "FF6B8B",
}

-- how rare something is
Look.Rare = {
	Free = "A9B4E8",
	Rare = "35BDF2",
	Epic = "A45CFF",
	Legendary = "FFB52E",
	Mythic = "FF4066",
}

return Look
