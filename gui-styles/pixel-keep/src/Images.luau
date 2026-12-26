--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Images: where each picture is. Upload the PNG files of images/ once and write their ids here.
-- One pixel of the art is several pixels on the sheet, and Pixelated keeps every edge sharp.
local Images = {}

Images.Sheets = {
	Boss = "",
	Heroes = "",
	Icons1 = "",
	Icons2 = "",
	Village = "",
}

-- 4 in a row, 256 pixels each
local HEROES = [[
CoralBoxer MossKnight StarWitch RivetGunner
SnowArcher InkNinja BonePirate TanukiChef
BloomHealer Bandit Shroom Wisp
Boom1 Boom2 Boom3 Slash
]]
-- 8 in a row, 128 pixels each, 64 on a sheet
local ICONS = [[
Swords Sword Ranks Rewards Winter GemBlue GemPink Gear
Heroes Players Bag Egg Guild Lock Shop Orb
Fast Bolt Crit Burst Star Spark SparkWhite Heart
Drop Water Shield Fist Aim Plus Leaf Fire
Cross Check Clock Dot Token Ore Swap Note
Help Beads Sandals Belt Glove Halo Robe Cape
Cloud Horn Emberling Pebble Bubble Moonbat Sprout EggLeaf
EggFire EggMoon
]]
-- the signs of the guilds are white, so ImageColor3 paints them
Images.Emblems = [[
Spider Storm Wings Skull Wheel Moon Sun Glass
Crown Wolf Demon Bull Phoenix Prism Blades Paw
Tree Anchor Eye Cat Dragon Bolt2 Shell
]]

type Place = { Sheet: string, Offset: Vector2, Size: Vector2 }
local places: { [string]: Place } = {
	Boss = { Sheet = "Boss", Offset = Vector2.new(0, 0), Size = Vector2.new(880, 720) },
	Village = { Sheet = "Village", Offset = Vector2.new(0, 0), Size = Vector2.new(1024, 576) },
}

local function grid(list: string, sheet: string, row: number, cell: number, art: number)
	local i, edge = 0, (cell - art) / 2
	for name in string.gmatch(list, "%S+") do
		places[name] = {
			Sheet = sheet,
			Offset = Vector2.new(i % row * cell + edge, i // row * cell + edge),
			Size = Vector2.new(art, art),
		}
		i += 1
	end
end
grid(HEROES, "Heroes", 4, 256, 216)
grid(ICONS, "Icons1", 8, 128, 108)
grid(Images.Emblems, "Icons2", 8, 128, 108)

-- Puts a picture on an ImageLabel or ImageButton, mirror turns left and right around.
function Images.set(label: any, name: string, mirror: boolean?)
	local at = places[name]
	label:SetAttribute("Picture", name)
	label.Image = Images.Sheets[at.Sheet]
	label.ResampleMode = Enum.ResamplerMode.Pixelated
	label.ImageRectOffset, label.ImageRectSize = at.Offset, at.Size
	if mirror then -- a negative width turns the picture around
		label.ImageRectOffset += Vector2.new(at.Size.X, 0)
		label.ImageRectSize = Vector2.new(-at.Size.X, at.Size.Y)
	end
end

return Images
