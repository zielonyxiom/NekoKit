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
	Textures = "",
	Diamonds = "",
	Marks = "",
	Hero = "",
}

-- 16 icons on each sheet, 4 in a row, 256 pixels each, in this order
local ICONS = [[
Cart Book Saddle Calendar Gift Fence Ticket Yarn Cash Cash2 Cash3 Cash6 CashBag CashBags CashChest Power
Power2 Power3 Power6 PowerBag PowerBags PowerChest Egg EggSpot EggGold EggCrack PetDuck PetHen PetCat PetBunny PetBear PetFox
PetFrog PetHog PetDeer PetPig PetPenguin PetDragon PetMouse Bolt Moon Paw PawDark ArrowRight ArrowDown Check Star Lens
Shrink Back Thumb Bell Friends Swoop Gear
]]
-- x, y, wide, high on the sheet Textures
local TEXTURES = {
	Waves = { 0, 0, 1024, 128 },
	Rays = { 0, 128, 512, 512 },
	Sunset = { 512, 128, 512, 256 },
	Streaks = { 512, 384, 512, 256 },
	Shine = { 0, 640, 512, 128 },
	Glow = { 512, 640, 256, 256 },
	Spark = { 768, 640, 256, 256 },
	Rainbow = { 0, 768, 256, 256 },
	Soft = { 256, 768, 128, 128 },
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
for name, r in TEXTURES do
	places[name] =
		{ Sheet = "Textures", Offset = Vector2.new(r[1] + 1, r[2] + 1), Size = Vector2.new(r[3] - 2, r[4] - 2) }
end

-- Puts a picture on an ImageLabel or ImageButton. Whole files (Hero, Diamonds, Marks) have no place on a sheet.
function Images.set(label: any, name: string)
	local at = places[name]
	label:SetAttribute("Picture", name)
	label.Image = Images.Sheets[if at then at.Sheet else name] or ""
	if at then
		label.ImageRectOffset, label.ImageRectSize = at.Offset, at.Size
	end
end

return Images
