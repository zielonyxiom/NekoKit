--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Images: where each picture is. Upload the PNG files of images/ once and write their ids here.
-- Icons, plates and patterns are white and grey, so ImageColor3 can give them any color.
local Images = {}

Images.Sheets = {
	Icons1 = "",
	Icons2 = "",
	Powers = "",
	Plates = "",
	Shapes = "",
	Wheel = "",
	Balls = "",
	Dots = "",
	Stripes = "",
	Rays = "",
	Goods1 = "",
	Goods2 = "",
	Goods3 = "",
	Emotes = "",
	You = "",
	Splash = "",
	Feature = "",
	Title1 = "",
	Title2 = "",
	Street = "",
}

-- 6 in a row, 170 pixels each, 36 on a sheet
local ICONS = [[
Ball Aura Bag Play Cart Stats
Gift Star Spin Trophy Laurel Cross
Search Lock Unlock Gear Face Goal
Card Tag Jersey Boombox Crown Skip
Clock Shield Dunk Ankle Hand Hoop
Left Right Plus Question Mark Check
]]
local MORE = [[
Monitor Phone Pad Bolt Heart People
Refresh Swap Film Comet Arrow Spark
Mouse Bell Medal Sound
]]
-- 4 in a row, 256 pixels each: the signs of the styles and auras
local POWERS = [[
Rookie Sniper Racer Wall
Sky Hook Ghost Coach
Blaze Frost Thunder Bloom
Tide Stardust Eclipse Sunrise
]]
-- frames to stretch. Metal has a bright rim, Plate only an outline, Line is the outline alone, Fill has none
local PLATES = [[
BigMetal BigPlate BigLine BigFill
MidMetal MidPlate MidLine MidFill
LowMetal LowPlate LowLine LowFill
BigEdge MidEdge Glow Shade
]]
local SHAPES = [[
Hex HexGlow Dot Ring
Soft Shine Tail Badge
Loader Banner Half Speed
Paint
]]
-- 3 in a row, 340 pixels each
local GOODS1 = "BallClassic BallMelon BallMoon BallSushi BallGalaxy BallLava BallPuffer BallGold HoopShot"
local GOODS2 =
	"JerseyMint JerseyCoral JerseyNight JerseyGold JerseyCream JerseySky TrailRainbow TrailBlossom TrailPopcorn"
local GOODS3 = "Vip Twin Stars Wheel8 Portrait"
local EMOTES = "EmoteSpin EmoteFlex EmoteWave EmoteDance EmoteSit EmotePoint EmoteClap EmoteStand"

type Place = { Sheet: string, Offset: Vector2, Size: Vector2 }
local places: { [string]: Place } = {}

local function grid(list: string, sheet: string, row: number, cell: number, edge: number?)
	local i, e = 0, edge or 0
	for name in string.gmatch(list, "%S+") do
		places[name] = {
			Sheet = sheet,
			Offset = Vector2.new(i % row * cell + e, i // row * cell + e),
			Size = Vector2.new(cell - e * 2, cell - e * 2),
		}
		i += 1
	end
end
grid(ICONS, "Icons1", 6, 170)
grid(MORE, "Icons2", 6, 170)
grid(POWERS, "Powers", 4, 256)
grid(PLATES, "Plates", 4, 256, 8)
grid(SHAPES, "Shapes", 4, 256, 8)
grid(GOODS1, "Goods1", 3, 340)
grid(GOODS2, "Goods2", 3, 340)
grid(GOODS3, "Goods3", 3, 340)
grid(EMOTES, "Emotes", 3, 340)
local whole: { [string]: Vector2 } = { -- one picture that fills its file
	You = Vector2.new(640, 1024),
	Splash = Vector2.new(1024, 1024),
	Feature = Vector2.new(1024, 1024),
	Title1 = Vector2.new(912, 1024),
	Title2 = Vector2.new(912, 1024),
	Street = Vector2.new(1024, 575),
	Rays = Vector2.new(1024, 1024),
	Wheel = Vector2.new(512, 512),
	Balls = Vector2.new(512, 512),
	Dots = Vector2.new(256, 256),
	Stripes = Vector2.new(256, 256),
}
for name, size in whole do
	places[name] = { Sheet = name, Offset = Vector2.zero, Size = size }
end

-- "Night Owl" is the picture NightOwl
local function find(name: string): Place
	return places[(string.gsub(name, " ", ""))]
end

-- Is there a picture for this? Plates turn into plain frames when their sheet has no id yet.
function Images.has(name: string): boolean
	return (Images.Sheets :: any)[find(name).Sheet] ~= ""
end

-- Puts a picture on an ImageLabel or ImageButton
function Images.set(label: any, name: string)
	local at = find(name)
	label:SetAttribute("Picture", name)
	label.Image = (Images.Sheets :: any)[at.Sheet]
	-- A whole file needs no cut-out, and a repeating pattern comes out far too big with one
	label.ImageRectOffset = at.Offset
	label.ImageRectSize = if whole[at.Sheet] then Vector2.zero else at.Size
end

return Images
