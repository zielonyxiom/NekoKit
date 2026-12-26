--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Images: where each picture is. Upload the PNG files of images/ once and write their ids here.
-- Icons, frames and patterns are white, grey and black, so ImageColor3 can give them any color.
local Images = {}

Images.Sheets = {
	Icons1 = "",
	Icons2 = "",
	Plates = "",
	Shapes = "",
	Wide = "",
	Banner = "",
	Dots = "",
	Net = "",
	Checks = "",
	Rays = "",
	Aura1 = "",
	Aura2 = "",
	Mvp = "",
	Balls = "",
	Moves1 = "",
	Moves2 = "",
	Goods1 = "",
	Goods2 = "",
	Faces = "",
	Hero = "",
}

-- 6 in a row, 170 pixels each, 36 on a sheet
local ICONS1 = [[
Aura Bag Play Gift Star Trophy
Cross Search Lock Unlock Gear Crown
Skip Clock Shield Left Right Plus
Question Check Bolt Heart People Refresh
Mouse Medal Sound Spark Film Bell
Phone Flake Store Figure Emote Title
]]
local ICONS2 = [[
Hi Sort Info Mail Burst Gem
Coin Podium Cards Arrow Flame Whistle
Target Swords Pin FlatVolleyball FlatSoccer FlatBasketball
FlatTennis FlatFootball FlatBaseball
]]
-- Frames to stretch. Tile to SlantDark, Window, Odds and SlantLine have light around them, 24 of their 256 pixels.
local PLATES = [[
Tile Glow Slant SlantDark
Window Card Line Row
Pill PillLine Tab Key
Odds Shade Edge SlantLine
]]
local SHAPES = [[
Spikes Shine Soft Dot
Ring Badge Splash Aim
Click Four X Zap
Chevron Loader Nova Chip
]]
-- 2 in a row, 512 x 128 pixels each
local WIDE = "Home Away Score Sticker Stroke Streak"
-- 4 in a row, 256 pixels each. The white ones can get any color.
local BALLS = [[
Volleyball Soccer Basketball Tennis
Football Baseball WhiteVolleyball WhiteSoccer
WhiteBasketball WhiteTennis WhiteFootball WhiteBaseball
]]
-- 3 in a row, 340 pixels each: a player in every move, without a ball
local MOVES1 = "Bump Set Dive Spike Block Kick Run Slide Header"
local MOVES2 = "Shoot Push Dribble Racket Serve Throw Bat Catch Reach"
local GOODS1 = "OneGem Gems Coins Present Skips Cup Emblem Chart Deck"
local GOODS2 = "Spins Royal EmoteFlex EmoteWave EmoteDance EmoteSit EmoteClap EmoteStand"

type Place = { Sheet: string, Offset: Vector2, Size: Vector2 }
local places: { [string]: Place } = {}

local function grid(list: string, sheet: string, row: number, wide: number, edge: number?, tall: number?)
	local i, e, high = 0, edge or 0, tall or wide
	for name in string.gmatch(list, "%S+") do
		places[name] = {
			Sheet = sheet,
			Offset = Vector2.new(i % row * wide + e, i // row * high + e),
			Size = Vector2.new(wide - e * 2, high - e * 2),
		}
		i += 1
	end
end
grid(ICONS1, "Icons1", 6, 170)
grid(ICONS2, "Icons2", 6, 170)
grid(PLATES, "Plates", 4, 256)
grid(SHAPES, "Shapes", 4, 256, 2)
grid(WIDE, "Wide", 2, 512, 1, 128)
grid(BALLS, "Balls", 4, 256)
grid(MOVES1, "Moves1", 3, 340)
grid(MOVES2, "Moves2", 3, 340)
grid(GOODS1, "Goods1", 3, 340)
grid(GOODS2, "Goods2", 3, 340)
grid("You Rival", "Faces", 2, 512)
local whole: { [string]: Vector2 } = { -- one picture that fills its file
	Banner = Vector2.new(1024, 64),
	Dots = Vector2.new(256, 256),
	Net = Vector2.new(512, 512),
	Checks = Vector2.new(256, 256),
	Rays = Vector2.new(1024, 1024),
	Aura1 = Vector2.new(768, 768),
	Aura2 = Vector2.new(768, 768),
	Mvp = Vector2.new(768, 512),
	Hero = Vector2.new(640, 1024),
}
for name, size in whole do
	places[name] = { Sheet = name, Offset = Vector2.zero, Size = size }
end

-- Is there a picture for this? Frames turn into plain ones when their sheet has no id yet.
function Images.has(name: string): boolean
	return (Images.Sheets :: any)[places[name].Sheet] ~= ""
end

-- Puts a picture on an ImageLabel or ImageButton
function Images.set(label: any, name: string)
	local at = places[name]
	label:SetAttribute("Picture", name)
	label.Image = (Images.Sheets :: any)[at.Sheet]
	-- A whole file needs no cut-out, and a repeating pattern comes out far too big with one
	label.ImageRectOffset = at.Offset
	label.ImageRectSize = if whole[at.Sheet] then Vector2.zero else at.Size
end

return Images
