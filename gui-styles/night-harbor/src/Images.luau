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
	Deco = "",
	Light = "",
	Fish = "",
	Rocks = "",
	Dots = "",
}

-- 16 icons on each sheet, 4 in a row, 256 pixels each, in this order
local ICONS = [[
Coin Coins PotionGreen PotionPurple FlaskPurple FlaskGreen Clover Candy Ornament OrnamentGold OrnamentX Star StarSmall Holly BellBow Present
Gift Wheel Basket Moon Cloud Bolt Spark SparkThin BoltGold Ship Chest Clock ArrowRight ArrowDown Eye FishHook
Check Cross Backpack Rod RodCurve Horns Crown Trident Snowball Skull Wings Shell Lights Globe Lantern Cocoa
Boat Penguin Owl Cookie Cub Snowman Soldier Deer Sleigh Ginger IceRod StoneGold StoneGrey StoneRed
]]
-- x, y, wide, high
local DECO = {
	Crest = { 0, 0, 1024, 140 },
	CornerL = { 0, 140, 256, 256 },
	CornerR = { 256, 140, 256, 256 },
	Poinsettia = { 512, 140, 256, 256 },
	Sign = { 768, 140, 256, 150 },
	Medal = { 768, 292, 256, 64 },
	Curtain = { 0, 400, 160, 384 },
	Branch = { 416, 400, 384, 160 },
	Garland = { 416, 562, 512, 110 },
	Stage = { 416, 674, 384, 128 },
}
local LIGHT = {
	Rays = { 0, 0, 512, 512 },
	Shine = { 512, 0, 512, 256 },
	Glow = { 512, 256, 256, 256 },
	Beam = { 768, 256, 256, 384 },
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
for sheet, list in { Deco = DECO, Light = LIGHT } :: { [string]: { [string]: { number } } } do
	for name, r in list do
		places[name] =
			{ Sheet = sheet, Offset = Vector2.new(r[1] + 2, r[2] + 2), Size = Vector2.new(r[3] - 4, r[4] - 4) }
	end
end

-- Puts a picture on an ImageLabel or ImageButton, mirror turns left and right around. Whole files (Fish, Rocks, Dots) have no place on a sheet.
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
