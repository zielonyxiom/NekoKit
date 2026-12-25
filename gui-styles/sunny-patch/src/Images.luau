--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Images: where each picture is. Upload the PNG files of images/ once and write their ids here.
local Images = {}

Images.Sheets = {
	Icons1 = "",
	Icons2 = "",
	Icons3 = "",
	Icons4 = "",
	Light = "",
}

-- 16 icons on each sheet, 4 in a row, 256 pixels each, in this order
local ICONS = [[
Carrot Corn Pumpkin Melon Grapes Custard Strawberry Banana Apple Eggplant Beet Cactus Dragonfruit Pile Basket Plot
Dog Frog Bee Pets Unicorn Squid Dragon Serpent Abyss Gnome Knight Gnomes Player Robot Well HatWell
Sprinkler SprinklerGold Can CanBlue Dollar Clover CloverPink CloverBlue Clovers Crown Rebirth RingGreen RingGold Up Book Clans
Sun MoonDay Jack Hood Gift Clock Alarm Egg Heart Question Roll CloverBig CloverIce
]]
-- x, y, wide, high
local LIGHT = {
	Rays = { 0, 0, 512, 512 },
	Hex = { 512, 0, 512, 512 },
	HexLine = { 0, 512, 512, 512 },
	Glow = { 512, 512, 256, 256 },
	Shell = { 512, 768, 512, 256 },
}

type Place = { Sheet: string, Offset: Vector2, Size: Vector2 }
local places: { [string]: Place } = {}
local i = 0
for name in string.gmatch(ICONS, "%S+") do
	places[name] = {
		Sheet = "Icons" .. (i // 16 + 1),
		Offset = Vector2.new(i % 4 * 256 + 2, i % 16 // 4 * 256 + 2),
		Size = Vector2.new(252, 252),
	}
	i += 1
end
for sheet, list in { Light = LIGHT } :: { [string]: { [string]: { number } } } do
	for name, r in list do
		places[name] =
			{ Sheet = sheet, Offset = Vector2.new(r[1] + 2, r[2] + 2), Size = Vector2.new(r[3] - 4, r[4] - 4) }
	end
end

-- Puts a picture on an ImageLabel or ImageButton, mirror turns left and right around.
function Images.set(label: any, name: string, mirror: boolean?)
	local at = places[name]
	label:SetAttribute("Picture", name)
	label.Image = Images.Sheets[if at then at.Sheet else name] or ""
	if at then
		label.ImageRectOffset, label.ImageRectSize = at.Offset, at.Size
		if mirror then -- a negative width turns the picture around
			label.ImageRectOffset += Vector2.new(at.Size.X, 0)
			label.ImageRectSize = Vector2.new(-at.Size.X, at.Size.Y)
		end
	end
end

return Images
