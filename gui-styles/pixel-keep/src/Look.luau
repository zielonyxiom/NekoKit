--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Look: every color and the font of the style. Change it here and all screens follow.
-- Buttons, frames and slots need one color each. Kit makes the light edge, the shade and the foot from it.
local Look = {}

Look.Font = Font.new("rbxasset://fonts/families/PressStart2P.json", Enum.FontWeight.Regular)

Look.Ink = "120A1E" -- every outline and every line around letters

Look.Button = {
	Gold = "D8B03B",
	Red = "C93B43",
	Green = "4CB95C",
	Blue = "438FD6",
	Purple = "7E54D6",
	Grey = "5C5471", -- off, or another tab
	Brown = "7E5C4C", -- not possible yet
	Silver = "A8A8B9",
	Sand = "D6B975",
	Mint = "5CA865",
	-- the menu on the left
	Play = "D65143",
	Bag = "C18F3B",
	Pets = "D6863B",
	Guild = "3B9F6D",
	Locked = "3B3131",
	Shop = "C1328F",
	Event = "518AD6",
	Summon = "D6B03B",
}

-- colors to pick for a guild
Look.Paint = { "B92A32", "D66D22", "D6AC32", "4CA84C", "32A89F", "3B75D6", "7E4CD6", "D6549F", "C5C5CE", "3B324C" }

Look.Frame = { -- the golden frame: light, middle, dark, and what is inside
	Light = "FFDC82",
	Gold = "E6A532",
	Dark = "AA691E",
	Body = "2C2158",
	Shine = "3C2E78",
	Shade = "241C4A",
}
Look.Panel = { Body = "3A2E6C", Light = "6A5AB0", Shade = "2C2356", Dark = "241C4A" }
Look.You = { Body = "3A261E", Light = "6A4A30", Shade = "2C1D18", Dark = "241714" }
Look.Star = { Body = "1D1033", Light = "DE74FF", Shade = "1A0E2E", Dark = "160C28" }
Look.Well = { Body = "1A1336", Shade = "0D0820", Light = "3A2F6A" }

Look.Text = {
	White = "FFFFFF",
	Dim = "AAA0CD",
	Gold = "FFD246",
	Aqua = "8EEAFF",
	Mint = "8CFFE6",
	Green = "5ADC6E",
	Red = "FF4D5E",
	Blue = "50AAFF",
	Orange = "FF9628",
	Purple = "C460FF",
	Pink = "FF8CDC",
}

Look.Bar = { Health = "5ADC6E", Energy = "50AAFF", Dealt = "F04650", Level = "9664FF" }

-- how rare something is: the line around it
Look.Rare =
	{ Common = "C8CCD8", Rare = "56AAFF", Epic = "C460FF", Legend = "FFC42E", Mythic = "FF466E", Secret = "F4D8FF" }

return Look
