--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Theme tokens. Every UI color, size and timing lives here; components never hardcode them.
	House style "Clean White": soft white surfaces, one accent, rounded corners, thick outlines on
	text so it reads on any background and on a phone. Replace per game in the game's DESIGN.md pass.
]]
return table.freeze({
	Color = table.freeze({
		Surface = Color3.fromRGB(250, 250, 252),
		SurfaceAlt = Color3.fromRGB(238, 240, 247),
		Ink = Color3.fromRGB(38, 40, 56),
		InkSoft = Color3.fromRGB(110, 114, 140),
		Accent = Color3.fromRGB(255, 122, 168), -- sakura pink
		Accent2 = Color3.fromRGB(122, 178, 255), -- sky blue
		Good = Color3.fromRGB(96, 214, 150),
		Warn = Color3.fromRGB(255, 196, 92),
		Stroke = Color3.fromRGB(38, 40, 56),
	}),
	Font = table.freeze({
		Display = Font.new("rbxasset://fonts/families/FredokaOne.json"),
		Body = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
	}),
	Corner = UDim.new(0, 14),
	Stroke = 2.5,
	Pad = 10,
	Tween = table.freeze({ Fast = 0.12, Normal = 0.22 }),
	DisplayOrder = table.freeze({ Hud = 10, Panel = 20, Popup = 40, Flash = 80 }),
})
