--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Screens: every screen of the style, built from Kit and filled from Demo. Each function gives back one ScreenGui.
-- The design is 1861 wide and 1048 high. Live makes it fit, and Kit.side keeps things at their edge.
local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Screens = {}

type Box = Kit.Box
local new, box, flat, say, title, picture = Kit.new, Kit.box, Kit.flat, Kit.say, Kit.title, Kit.picture
local hex = Color3.fromHex
local T = Look.Text
local WIDE, HIGH = 1861, 1048

-- size: how wide and high the screen has to be, and how high on a phone, where everything is bigger
local function screen(name: string, order: number, size: Box): (any, any)
	local g = new("ScreenGui", {
		Name = name,
		DisplayOrder = order,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	g:SetAttribute("Wide", size[1])
	g:SetAttribute("High", size[2])
	g:SetAttribute("Tall", size[3])
	local root = box(g, { 0, 0, 0, 0 }, { Name = "Root", Size = UDim2.fromScale(1, 1) })
	new("UIScale", { Name = "Fit" }, root)
	return g, root
end

-- A window in the middle with a dark screen behind it
-- The face of a real player instead of the drawn one
local function bust(label: any, id: number?)
	if id and id > 0 then
		label.Image = `rbxthumb://type=AvatarBust&id={id}&w=420&h=420`
		label.ImageRectOffset, label.ImageRectSize = Vector2.zero, Vector2.zero
	end
end

local function window(name: string, wide: number, high: number, size: Box): (any, any)
	local g, root = screen(name, 20, size)
	g:SetAttribute("Window", true)
	g.Enabled = false
	new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = hex(Look.Ink),
		BackgroundTransparency = 0.42,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, root)
	local w = box(root, { 0, 0, wide, high }, {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 2,
	})
	new("UIScale", { Name = "Pop" }, w)
	return g, w
end

-- A screen that covers everything
local function cover(name: string, order: number, size: Box?): (any, any)
	local g, root = screen(name, order, size or { WIDE, HIGH, 860 })
	g:SetAttribute("Cover", true)
	g.Enabled = false
	return g, root
end

-- Blue depth with balls and dots, behind the spins
local function back(root: any): any
	local b = flat(root, { 0, 0, 0, 0 }, "FFFFFF", 0, nil, { Name = "Back", Size = UDim2.fromScale(1, 1), ZIndex = 0 })
	b.ClipsDescendants = true
	Kit.fade(b, hex(Look.Back.Top), hex(Look.Back.Low))
	local balls = Kit.pattern(b, "Balls", 760, 0.93, { Size = UDim2.new(1, 1520, 1, 1520) })
	balls:SetAttribute("Drift", 760)
	Kit.vanish(Kit.pattern(b, "Dots", 74, 0.86), 1, 0, 62)
	return b
end

-- Fills the screen and keeps its shape. Live sets the size, wide is how much wider than high it is.
local function whole(parent: any, name: string, shape: number): any
	local f = box(parent, { 0, 0, HIGH * shape, HIGH }, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 0,
	})
	f:SetAttribute("Whole", shape)
	return f
end

-- The name of the game as a logo: two words that lean, with the ball behind them
function Screens.logo(parent: any, x: number, y: number, size: number): any
	local l = box(parent, { x, y, size * 4, size * 3 }, {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = -7,
		ZIndex = 6,
	})
	for i, c in { T.Mint, T.Gold, Look.Away } do -- the light behind the ball
		picture(l, "Tail", { size * (1.1 + i * 0.12), size * (-0.42 + i * 0.52), size * 3.6, size * 1.5 }, {
			ImageColor3 = hex(c),
			ZIndex = 1,
		})
	end
	local ball = picture(l, "BallClassic", { size * 1.05, size * 1.35, size * 2.5, size * 2.5 }, {
		Name = "Ball",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 2,
	})
	ball:SetAttribute("Spin", 30)
	local a = title(l, Demo.Title[1], size * 1.95, size * 0.72, size * 1.5, T.Mint)
	local b = title(l, Demo.Title[2], size * 2.5, size * 2.02, size * 1.5, T.Gold)
	a.Name, b.Name = "First", "Second"
	for _, t in { a, b } do
		t.UIStroke.Thickness, t.ZIndex = size * 0.1 / (t:GetAttribute("Giant") or 1), 7
	end
	return l
end

-- ---------------------------------------------------------------- before the game

function Screens.Loading(): any
	local g, root = cover("Loading", 90)
	back(root)
	local mid = Kit.side(root, "Mid", 0.5, 0.5)
	Screens.logo(mid, 930, 380, 170)
	local low = Kit.side(root, "Low", 0.5, 1)
	local tip = Kit.panel(low, "Tip", { 520, 768, 820, 116 }, nil, "Mid")
	say(tip, "PRO TIP", 410, 32, 30, T.Gold)
	say(tip, Demo.Tips[1], 410, 74, 30, T.Cream).Name = "Text"
	local bar = Kit.bar(low, "Bar", { 490, 926, 880, 44 }, Look.Home, 0.62)
	local full = bar.Full
	full.ClipsDescendants = true
	Kit.pattern(full, "Stripes", 90, 0.75, { ZIndex = 2 })
	say(bar, "OPENING THE COURTS...", 24, 21, 26, nil, "Left").Name = "Doing"
	local ball = picture(bar, "BallClassic", { 0, 22, 92, 92 }, {
		Name = "Ball",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.62, 0, 0.5, 0),
		ZIndex = 6,
	})
	ball:SetAttribute("Spin", 260)
	return g
end

-- Between the lobby and the court
function Screens.Join(): any
	local g, root = cover("Join", 80)
	local b = flat(root, { 0, 0, 0, 0 }, "FFFFFF", 0, nil, { Name = "Back", Size = UDim2.fromScale(1, 1), ZIndex = 0 })
	Kit.fade(b, hex("1B2C86"), hex("080B22"))
	local mid = Kit.side(root, "Mid", 0.5, 0.5, 1)
	for i, c in { Look.Home, Look.Away } do
		picture(mid, "Rays", { 930, 524, 2500, 2500 }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = hex(c),
			ImageTransparency = 0.25 + i * 0.12,
			Rotation = i * 6,
			ZIndex = 1,
		}):SetAttribute("Spin", if i == 1 then 9 else -7)
	end
	picture(mid, "Soft", { 330, -76, 1200, 1200 }, { ImageColor3 = hex("5C7BFF"), ImageTransparency = 0.2, ZIndex = 1 })
	Kit.pattern(root, "Dots", 60, 0.9, { ZIndex = 1 })
	for i, at in { { 300, 210, 90 }, { 1580, 260, 120 }, { 1460, 760, 70 }, { 390, 800, 110 }, { 1250, 110, 60 } } do
		picture(mid, "Shine", { at[1], at[2], at[3], at[3] }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = hex(if i % 2 == 0 then T.Gold else "FFFFFF"),
			ZIndex = 2,
		}):SetAttribute("Twinkle", i)
	end
	picture(mid, "Splash", { 960, 510, 1060, 1060 }, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }):SetAttribute(
		"Bob",
		1
	)
	local low = Kit.side(root, "Low", 0.5, 1, 6)
	local shade = flat(low, { -500, 640, 2861, 408 }, Look.Ink, 0, nil, { Name = "Shade" })
	Kit.vanish(shade, 1, 0.12)
	say(low, "JOINING THE MATCH...", 930, 880, 76).Name = "Doing"
	picture(low, "Loader", { 930, 970, 74, 74 }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(T.Gold),
		ZIndex = 6,
	}):SetAttribute("Spin", 300)
	return g
end

function Screens.Title(): any
	local g, root = cover("Title", 70)
	flat(root, { 0, 0, 0, 0 }, "000000", 0, nil, { Name = "Black", Size = UDim2.fromScale(1, 1), ZIndex = 0 })
	local view = whole(root, "View", 1824 / 1024)
	for i = 1, 2 do
		picture(view, "Title" .. i, { 0, 0, 0, 0 }, {
			Position = UDim2.fromScale((i - 1) / 2, 0),
			Size = UDim2.fromScale(0.5, 1),
			ZIndex = 1,
		})
	end
	local petals = box(root, { 0, 0, 0, 0 }, { Name = "Petals", Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	petals:SetAttribute("Petals", 14)
	for _, y in { 0, 1 } do
		flat(root, { 0, 0, 0, 0 }, "05071A", 0, nil, {
			Name = if y == 0 then "Above" else "Below",
			AnchorPoint = Vector2.new(0, y),
			Position = UDim2.fromScale(0, y),
			Size = UDim2.new(1, 0, 0, 84),
			ZIndex = 3,
		})
	end
	Screens.logo(Kit.side(root, "Corner", 0, 0, 4), 270, 290, 118)
	local low = Kit.side(root, "Low", 0.5, 1, 4)
	local words = say(low, "CLICK ANYWHERE TO START", 930, 905, 60)
	words:SetAttribute("Blink", true)
	new("TextButton", {
		Name = "Start",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
	}, root):SetAttribute("Do", "Start")
	return g
end

-- ---------------------------------------------------------------- lobby

-- The six-sided buttons at the bottom
local function round(parent: any, name: string, x: number, y: number, size: number, icon: string, words: string): any
	local color = (Look.Hex :: any)[name]
	local h = Kit.hit(parent, name, { x - size / 2, y - size / 2, size, size })
	h:SetAttribute("Press", true)
	picture(h, "HexGlow", { -size * 0.12, -size * 0.12, size * 1.24, size * 1.24 }, {
		Name = "Light",
		ImageColor3 = hex(color),
		ImageTransparency = 0.55,
		ZIndex = 1,
	})
	picture(h, "Hex", { 0, 0, size, size }, { Name = "Body", ImageColor3 = hex(color), ZIndex = 2 })
	local face = box(h, { 0, 0, size, size }, { Name = "Face", ZIndex = 4 })
	local z = size * 0.47
	picture(face, icon, { size / 2 - z / 2, size * 0.42 - z / 2, z, z }, { Name = "Picture" })
	say(face, words, size / 2, size * 0.82, size * 0.2)
	return h
end

local function plate(parent: any, name: string, b: Box, color: string, icon: string): any
	local m = Kit.metal(parent, name, b, color, "Mid", 0.85)
	local w = Kit.well(m, "Well", { 74, 11, b[3] - 90, b[4] - 22 }, color)
	w.ZIndex = 3
	picture(m, icon, { 10, b[4] / 2 - 29, 58, 58 }, { Name = "Icon", ZIndex = 5 })
	return m
end

function Screens.Lobby(): any
	local g, root = screen("Lobby", 10, { WIDE, HIGH, 860 })
	local top = Kit.side(root, "Top", 0.5, 0)
	local shade = flat(top, { -600, 0, 3061, 150 }, Look.Ink, 0, nil, { Name = "Shade", ZIndex = 0 })
	Kit.vanish(shade, 0.35, 1)
	local p = Demo.Player
	local level = plate(top, "Level", { 604, 12, 300, 76 }, Look.Button.Gold, "Star")
	level.Icon.ImageColor3 = hex(T.Gold)
	say(level.Well, "LEVEL " .. p.Level, 16, 18, 27, nil, "Left").Name = "Now"
	Kit.bar(level.Well, "Bar", { 14, 34, 180, 12 }, T.Gold, p.Part)
	local money = plate(top, "Money", { 930, 12, 300, 76 }, Look.Button.Mint, "Star")
	money.Icon.ImageColor3 = hex("FFE98A")
	say(money.Well, Kit.comma(p.Stars), 190, 26, 36, nil, "Right").Name = "Now"
	Kit.button(top, "Invite", { 1262, 20, 236, 60 }, "Blue", "INVITE FRIENDS", 27):SetAttribute("Do", "Invite")
	local news = picture(
		top,
		"Banner",
		{ 797, 82, 266, 134 },
		{ Name = "News", ImageColor3 = hex("1B2358"), ZIndex = 1 }
	)
	say(news, "NEXT MATCH IN", 133, 42, 23, T.Dim).Name = "What"
	say(news, "0:20", 133, 75, 38, T.Gold).Name = "When"

	local right = Kit.side(root, "Right", 1, 0.5)
	for i, o in Demo.Offers do
		local y = 172 + (i - 1) * 226
		local h = Kit.hit(right, "Offer" .. i, { 1626, y, 214, 204 })
		h:SetAttribute("Press", true)
		h:SetAttribute("Good", o[3])
		local color = ({ "9A5CFF", "FF4F9A", "FFC63D" })[i]
		picture(h, "Rays", { 107, 92, 250, 250 }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = hex(color),
			ZIndex = 1,
		}):SetAttribute("Spin", 24)
		picture(h, "Soft", { -10, -26, 234, 234 }, { ImageColor3 = hex(color), ZIndex = 1 })
		local face = box(h, { 0, 0, 214, 204 }, { Name = "Face", ZIndex = 4 })
		picture(face, o[1], { 22, 0, 170, 170 }, { Name = "Picture" }):SetAttribute("Bob", i)
		title(face, o[2], 107, 178, 40, T.Gold).UIStroke.Thickness = 4
	end

	local low = Kit.side(root, "Low", 0.5, 1)
	round(low, "Styles", 512, 945, 142, "Ball", "STYLES"):SetAttribute("Open", "Styles")
	round(low, "Auras", 648, 945, 142, "Aura", "AURAS"):SetAttribute("Open", "Auras")
	round(low, "Locker", 784, 945, 142, "Bag", "LOCKER"):SetAttribute("Open", "Locker")
	local play = round(low, "Play", 930, 908, 188, "Play", "PLAY")
	play:SetAttribute("Do", "Play")
	play.Light:SetAttribute("Breathe", true)
	round(low, "Shop", 1076, 945, 142, "Cart", "SHOP"):SetAttribute("Open", "Shop")
	round(low, "Stats", 1212, 945, 142, "Stats", "STATS"):SetAttribute("Open", "Stats")
	round(low, "Codes", 1348, 945, 142, "Gift", "CODES"):SetAttribute("Open", "Codes")
	Kit.dot(low.Styles, 116, 24)
	Kit.dot(low.Auras, 116, 24)
	Kit.button(low, "Watch", { 870, 1000, 120, 38 }, "Green", "WATCH", 22):SetAttribute("Do", "Watch")
	return g
end

-- ---------------------------------------------------------------- styles and auras

local function powers(kind: string): { Demo.Power }
	return if kind == "Styles" then Demo.Styles else Demo.Auras
end

-- One line of the chances at the right
local function odds(parent: any, i: number, rare: string, part: number)
	local color = (Look.Rare :: any)[rare]
	local m = Kit.metal(parent, rare, { 1500, 172 + (i - 1) * 98, 342, 82 }, color, "Mid", 0.85)
	m:SetAttribute("Appear", true)
	m.AnchorPoint = Vector2.new(0.5, 0.5)
	m.Position += UDim2.fromOffset(171, 41)
	say(m, string.upper(rare), 26, 41, 38, nil, "Left")
	say(m, part .. "%", 316, 41, 42, nil, "Right").Name = "Part"
end

local function spins(kind: string): any
	local g, root = cover(kind, 30, { WIDE, HIGH, 940 })
	local using = (Demo.Using :: any)[kind]
	local list = powers(kind)
	local now = list[1]
	for _, p in list do
		now = if p.Name == using then p else now
	end
	back(root)
	local mid = Kit.side(root, "Mid", 0.5, 0.5)
	local light = picture(mid, "Rays", { 930, 560, 1150, 1150 }, {
		Name = "Light",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(now.Color),
		ImageTransparency = 0.45,
		ZIndex = 1,
	})
	light:SetAttribute("Spin", 10)
	picture(mid, "Soft", { 930, 560, 980, 980 }, {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(now.Color),
		ImageTransparency = 0.25,
		ZIndex = 1,
	})
	local sparks = box(mid, { 660, 230, 540, 560 }, { Name = "Sparks", ZIndex = 5 })
	for i, at in
		{ { 40, 120, 60 }, { 490, 80, 80 }, { 520, 400, 54 }, { 20, 430, 74 }, { 440, 250, 40 }, { 90, 280, 42 } }
	do
		picture(sparks, "Shine", { at[1], at[2], at[3], at[3] }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = hex(now.Color),
		}):SetAttribute("Twinkle", i)
	end
	picture(mid, "You", { 930, 520, 390, 624 }, { Name = "You", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 })

	local top = Kit.side(root, "Top", 0.5, 0, 6)
	title(top, string.upper(now.Name), 930, 82, 104, now.Color).Name = "Title"
	say(top, string.upper(now.Rare), 930, 24, 28, (Look.Rare :: any)[now.Rare]).Name = "Rare"
	say(top, now.Text, 930, 140, 38, T.Cream, "Center", 700).Name = "Text"

	-- everything there is, with a scroll bar for small screens
	local left = Kit.side(root, "Left", 0, 0)
	local rows = Kit.scroll(left, "List", { 24, 104, 356, 700 }, math.ceil(#list / 2) * 174, 8)
	rows:SetAttribute("Down", 244) -- it ends this far above the lower edge, Live takes care of that
	for i, p in list do
		local t = Kit.appear(
			Kit.tile(
				rows,
				p.Name,
				{ (i - 1) % 2 * 170 + 4, math.floor((i - 1) / 2) * 174 + 4, 160, 162 },
				p.Color,
				p.Name,
				string.upper(p.Name)
			)
		)
		t:SetAttribute("Power", p.Name)
		local lock = box(t, { 0, 0, 160, 162 }, { Name = "Locked", Visible = not p.Has, ZIndex = 7 })
		Kit.plate(lock, "Mid", "Fill", Look.Ink, 0.9, { ImageTransparency = 0.45 })
		picture(lock, "Lock", { 112, 6, 42, 42 }, { ZIndex = 3 })
		local on = box(t, { 0, 0, 160, 162 }, { Name = "Using", Visible = p.Name == using, ZIndex = 8 })
		Kit.plate(on, "Mid", "Line", T.Mint, 0.9, { ZIndex = 1 })
		picture(on, "Check", { 114, 6, 42, 42 }, { ImageColor3 = hex(T.Mint), ZIndex = 3 })
	end
	local corner = Kit.side(root, "Corner", 0, 1)
	local other = if kind == "Styles" then "Auras" else "Styles"
	local go = Kit.button(corner, "Other", { 40, 824, 300, 74 }, "Lucky", "SEE " .. string.upper(other), 34)
	go:SetAttribute("Open", other)
	Kit.button(corner, "Back", { 40, 922, 200, 74 }, "Red", "BACK", 36):SetAttribute("Close", true)

	local low = Kit.side(root, "Low", 0.5, 1, 7)
	local lucky = Demo.Odds.Lucky ~= nil
	say(low, `{(Demo.Spins :: any)[kind]} SPINS`, 930, 1016, 36).Name = "Spins"
	Kit.button(low, "Spin", { 762, 912, 336, 82 }, "Gold", "SPIN", 48):SetAttribute("Do", "Spin")
	if lucky then
		say(low, `{Demo.Spins.Lucky} LUCKY SPIN`, 930, 800, 34, T.Gold).Name = "LuckySpins"
		Kit.button(low, "Lucky", { 750, 820, 360, 84 }, "Lucky", "LUCKY SPIN", 46):SetAttribute("Do", "Lucky")
	end
	Kit.button(low, "Ten", { 520, 918, 220, 70 }, "Blue", "SPIN X10", 36):SetAttribute("Do", "Ten")
	local skip = Kit.button(low, "Skip", { 1120, 918, 220, 70 }, "Dark", "SKIP: OFF", 32)
	skip:SetAttribute("Do", "Skip")
	-- a locked one can be bought, one you have can be put on. Live shows the right one.
	local buy = box(low, { 520, 818, 820, 76 }, { Name = "Buy", Visible = false, ZIndex = 3 })
	Kit.price(buy, "Stars", { 0, 4, 210, 70 }, "S", now.Stars or 0, 36):SetAttribute("Do", "BuyPower")
	Kit.price(buy, "Robux", { 610, 4, 210, 70 }, "R", now.Robux or 0, 36):SetAttribute("Do", "BuyPower")
	Kit.button(low, "Equip", { 520, 822, 210, 70 }, "Green", "EQUIP", 36):SetAttribute("Do", "Equip")
	low.Equip.Visible = false

	local right = Kit.side(root, "Right", 1, 0)
	say(right, "THESE ARE THE REAL CHANCES OF ONE SPIN.", 1842, 40, 24, T.Gold, "Right", nil, true)
	if lucky then
		Kit.tab(right, "Odds", "Normal", { 1500, 72, 166, 62 }, "NORMAL", 28, true)
		Kit.tab(right, "Odds", "Lucky", { 1676, 72, 166, 62 }, "LUCKY", 28, false, "Purple")
	end
	local many, normal = 0, Demo.Odds.Normal :: any
	for _, rare in Demo.Odds.Order do
		if normal[rare] > 0 then
			many += 1
			odds(right, many, rare, normal[rare])
		end
	end
	local pity = Kit.panel(right, "Pity", { 1500, 186 + many * 98, 342, 118 }, nil, "Mid", 0.9)
	local done = (Demo.Pity :: any)[kind]
	say(pity, `PICK ONE AT {Demo.Pity.Goal} SPINS`, 24, 32, 29, T.Cream, "Left")
	Kit.bar(pity, "Bar", { 24, 62, 294, 30 }, T.Gold, done / Demo.Pity.Goal)
	say(pity.Bar, `{done}/{Demo.Pity.Goal}`, 147, 15, 24).Name = "Now"
	local under = Kit.side(root, "Under", 1, 1)
	local money = plate(under, "Money", { 1530, 824, 312, 72 }, Look.Button.Purple, "Star")
	money.Icon.ImageColor3 = hex("FFE98A")
	say(money.Well, Kit.comma(Demo.Player.Stars), 200, 24, 36, nil, "Right").Name = "Now"
	Kit.button(under, "Get", { 1530, 912, 312, 94 }, "Green", "GET SPINS", 50):SetAttribute("Open", "Earn")

	-- what a spin gave, over everything
	local won = box(root, { 0, 0, 0, 0 }, { Name = "Won", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 })
	flat(won, { 0, 0, 0, 0 }, Look.Ink, 0.25, nil, { Name = "Dim", Size = UDim2.fromScale(1, 1) })
	local card = Kit.side(won, "Card", 0.5, 0.5, 3)
	picture(card, "Rays", { 930, 470, 1500, 1500 }, { Name = "Light", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 1 }):SetAttribute(
		"Spin",
		30
	)
	picture(card, "Soft", { 930, 470, 900, 900 }, { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 1 })
	box(card, { 0, 0, WIDE, HIGH }, { Name = "Tiles", ZIndex = 3 })
	title(card, "", 930, 740, 100, T.Gold).Name = "Title"
	say(card, "", 930, 818, 40).Name = "Rare"
	say(card, "CLICK TO GO ON", 930, 900, 32, T.Dim).Name = "Next"
	new(
		"TextButton",
		{ Name = "Done", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9 },
		won
	):SetAttribute("Do", "Done")
	return g
end

function Screens.Styles(): any
	return spins("Styles")
end

function Screens.Auras(): any
	return spins("Auras")
end

-- How to get more spins
function Screens.Earn(): any
	local g, w = window("Earn", 860, 640, { 1300, 900, 700 })
	g.DisplayOrder = 40
	Kit.panel(w, "Body", { 0, 0, 860, 640 })
	title(w, "GET SPINS", 44, 62, 84, T.Gold, "Left")
	say(w, "SPINS ARE FOR PLAYING, NOT FOR ROBUX.", 46, 124, 28, T.Dim, "Left", nil, true)
	Kit.close(w, 824, 34, 104)
	for i, e in Demo.Earn do
		local row = Kit.appear(Kit.panel(w, "Way" .. i, { 40, 160 + (i - 1) * 112, 780, 100 }, Look.Tile, "Mid", 0.9))
		picture(row, e[1], { 22, 16, 68, 68 }, { ImageColor3 = hex(T.Gold) })
		say(row, e[2], 112, 49, 38, nil, "Left")
		say(row, e[3], 752, 49, 42, T.Mint, "Right")
	end
	return g
end

-- ---------------------------------------------------------------- locker

function Screens.good(id: string): Demo.Good
	for _, v in Demo.Goods do
		if v.Id == id then
			return v
		end
	end
	return Demo.Goods[1]
end
local good = Screens.good

-- A thing you own, in the list of the locker
function Screens.owned(parent: any, v: Demo.Good): any
	local t = Kit.appear(Kit.tile(parent, v.Id, { 0, 0, 134, 144 }, v.Rare, v.Picture, v.Name))
	t:SetAttribute("Own", v.Id)
	local on = box(t, { 0, 0, 134, 144 }, { Name = "Using", Visible = false, ZIndex = 8 })
	Kit.plate(on, "Mid", "Line", T.Mint, 0.9, { ZIndex = 1 })
	picture(on, "Check", { 92, 6, 36, 36 }, { ImageColor3 = hex(T.Mint), ZIndex = 3 })
	return t
end

-- What lies on one quarter of the wheel. slot counts 1 to 4 on the first page, 5 to 8 on the second.
function Screens.quarter(wheel: any, i: number, id: string)
	local s = wheel["Slot" .. i]
	local old = s:FindFirstChild("Emote")
	if old then
		old:Destroy()
	end
	local at = ({ { 1, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 } })[i]
	local x, y = 260 + at[1] * 142, 260 + at[2] * 132
	local e = box(wheel, { x - 90, y - 90, 180, 180 }, { Name = "Emote", ZIndex = 4 })
	if id ~= "" then
		local v = good(id)
		picture(e, v.Picture, { 18, -8, 146, 146 }, { Name = "Picture" })
		say(e, v.Name, 90, 146, 26)
	else
		picture(e, "Plus", { 62, 44, 56, 56 }, { ImageTransparency = 0.5 })
		say(e, "EMPTY", 90, 126, 26, T.Dim)
	end
	e.Parent = s
	e.Position = UDim2.fromOffset(x - 90 - s:GetAttribute("X"), y - 90 - s:GetAttribute("Y"))
end

function Screens.Locker(): any
	local g, root = cover("Locker", 30)
	local view = whole(root, "View", 1024 / 575)
	picture(view, "Street", { 0, 0, 0, 0 }, { Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	flat(view, { 0, 0, 0, 0 }, Look.Ink, 0.62, nil, { Name = "Shade", Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	local mid = Kit.side(root, "Mid", 0.5, 0.5)
	picture(
		mid,
		"Soft",
		{ 480, 960, 560, 130 },
		{ AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = hex("000000"), ZIndex = 1 }
	)
	picture(mid, "You", { 480, 540, 560, 896 }, { Name = "You", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })

	local wheel = box(mid, { 720, 300, 520, 520 }, { Name = "Wheel", ZIndex = 5 })
	for i = 1, 4 do
		local at = ({ { 1, 0 }, { 1, 1 }, { 0, 1 }, { 0, 0 } })[i]
		local s = Kit.hit(wheel, "Slot" .. i, { at[1] * 266, at[2] * 266, 254, 254 })
		s:SetAttribute("X", at[1] * 266)
		s:SetAttribute("Y", at[2] * 266)
		s:SetAttribute("Press", true)
		s:SetAttribute("Slot", i)
		picture(s, "Wheel", { 0, 0, 254, 254 }, {
			Name = "Part",
			ImageColor3 = hex("10163F"),
			ImageTransparency = 0.12,
			Rotation = (i - 1) * 90,
			ZIndex = 1,
		})
		Screens.quarter(wheel, i, Demo.Wheel[i])
	end
	local hub = picture(wheel, "Ring", { 178, 178, 164, 164 }, { Name = "Hub", ImageColor3 = hex(T.Mint), ZIndex = 4 })
	say(hub, "1/2", 82, 64, 46).Name = "Page"
	say(hub, "EMOTES", 82, 106, 24, T.Dim)
	Kit.button(mid, "Turn", { 858, 842, 244, 66 }, "Blue", "NEXT PAGE", 32, "Refresh"):SetAttribute("Do", "Turn")

	local left = Kit.side(root, "Left", 0, 0.5)
	local pass = Kit.hit(left, "Pass", { 30, 372, 200, 296 })
	pass:SetAttribute("Press", true)
	pass:SetAttribute("Good", "Wheel8")
	local face = box(pass, { 0, 0, 200, 296 }, { Name = "Face", ZIndex = 4 })
	say(face, "GAME PASS", 100, 18, 34, T.Gold)
	picture(face, "Wheel8", { 0, 34, 200, 200 }, { Name = "Picture" })
	say(face, "8 SLOTS", 100, 222, 34)
	Kit.price(face, "Price", { 28, 246, 144, 50 }, "R", good("Wheel8").Robux or 0, 30):SetAttribute("Good", "Wheel8")
	local corner = Kit.side(root, "Corner", 0, 1)
	Kit.button(corner, "Back", { 40, 922, 200, 74 }, "Red", "BACK", 36):SetAttribute("Close", true)

	local right = Kit.side(root, "Right", 1, 0.5)
	local p = Kit.panel(right, "Panel", { 1366, 118, 472, 812 })
	title(p, "LOCKER", 34, 58, 78, T.Mint, "Left")
	Kit.field(p, "Search", { 26, 104, 420, 60 }, "SEARCH", 30, "Search")
	local list = Kit.scroll(p, "List", { 26, 178, 432, 604 }, 604, 8)
	new("UIGridLayout", {
		CellSize = UDim2.fromOffset(134, 144),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	say(p, "NOTHING HERE YET. LOOK INTO THE SHOP!", 236, 420, 28, T.Dim).Name = "None"
	for i, t in Demo.Locker do
		Kit.tab(right, "Group", t[1], { 1268, 150 + (i - 1) * 100, 86, 86 }, nil, nil, i == 1, "Gold", t[2])
	end
	for _, v in Demo.Goods do
		if v.Has and v.Kind == "Emotes" then
			Screens.owned(list, v)
		end
	end
	return g
end

-- ---------------------------------------------------------------- team and position

function Screens.Teams(): any
	local g, root = cover("Teams", 30, { WIDE, HIGH, 930 })
	local t = Demo.Teams
	for i, side in { "Home", "Away" } do
		local color = (Look :: any)[side]
		local half = flat(root, { 0, 0, 0, 0 }, "FFFFFF", 0, nil, {
			Name = side,
			Position = UDim2.fromScale((i - 1) / 2, 0),
			Size = UDim2.fromScale(0.5, 1),
			ZIndex = 0,
		})
		local far, near =
			Kit.tone(color, 0.3):Lerp(hex("1C2C86"), 0.45), Kit.tone(color, 0.72):Lerp(hex("2A3FA8"), 0.25)
		Kit.fade(half, if i == 1 then far else near, if i == 1 then near else far, 0)
		Kit.pattern(half, "Dots", 60, 0.95)
	end
	-- the lines of the court
	local mid = Kit.side(root, "Lines", 0.5, 0.5, 1)
	local cream = "FFF4DC"
	local function line(b: Box)
		flat(mid, b, cream, 0.12, nil, { Name = "Line" })
	end
	local function ring(x: number, y: number, r: number, fill: string?)
		local c = flat(
			mid,
			{ x - r, y - r, r * 2, r * 2 },
			fill or cream,
			if fill then 0.45 else 1,
			r,
			{ Name = "Ring" }
		)
		Kit.outline(c, cream, 6, 0.12)
	end
	line({ 927, -200, 7, 1448 })
	ring(930, 524, 138, Look.Button.Gold)
	for _, right in { false, true } do
		local function x(n: number): number
			return if right then WIDE - n else n
		end
		local paint =
			flat(mid, { if right then WIDE - 250 else 0, 380, 250, 288 }, if right then Look.Away else Look.Home, 0.6)
		Kit.outline(paint, cream, 6, 0.12)
		ring(x(250), 524, 96)
		ring(x(70), 524, 440)
		flat(mid, { x(66) - 3, 464, 6, 120 }, cream, 0, nil, { Name = "Board" })
		ring(x(100), 524, 24, "FF7A2E")
	end

	local spots = Kit.side(root, "Spots", 0.5, 0.5, 4)
	for i, side in { "Home", "Away" } do
		local color = (Look :: any)[side]
		for n, p in t.Places do
			local role, along, down = p[1] :: string, p[2] :: number, p[3] :: number
			local far = 60 + along * 840
			local id = side .. n
			local name = t.Taken[id]
			local h = Kit.hit(spots, id, { (if i == 1 then far else WIDE - far) - 90, down * 860 + 94 - 100, 180, 200 })
			h:SetAttribute("Press", true)
			h:SetAttribute("Spot", id)
			picture(
				h,
				"Badge",
				{ 24, 0, 132, 132 },
				{ Name = "Body", ImageColor3 = hex(if name then color else "26317A"), ZIndex = 1 }
			)
			local face = box(h, { 0, 0, 180, 200 }, { Name = "Face", ZIndex = 3 })
			picture(
				face,
				if name then "People" else "Plus",
				{ 50, 26, 80, 80 },
				{ Name = "Picture", ImageTransparency = if name then 0 else 0.3 }
			)
			local tag = Kit.metal(face, "Tag", { 8, 122, 164, 48 }, if name then color else Look.Button.Grey, "Low")
			say(tag, name or role, 82, 23, 28).Name = "Who"
			say(face, if name then role else "FREE", 90, 184, 22, T.Cream).Name = "Role"
		end
	end
	local top = Kit.side(root, "Top", 0.5, 0, 6)
	for i, side in { "Home", "Away" } do
		local m = Kit.metal(top, side, { if i == 1 then 452 else 1068, 20, 340, 82 }, (Look :: any)[side], "Mid")
		say(m, (t :: any)[side], 170, 40, 50)
	end
	local clock = picture(
		top,
		"Banner",
		{ 800, -14, 262, 186 },
		{ Name = "Clock", ImageColor3 = hex("1B2358"), ZIndex = 1 }
	)
	say(clock, "STARTS IN", 131, 62, 26, T.Dim)
	say(clock, "0:20", 131, 106, 54, T.Gold).Name = "Now"
	Kit.button(Kit.side(root, "Corner", 1, 0, 6), "Leave", { 1586, 26, 250, 66 }, "Red", "RETURN TO LOBBY", 28)
		:SetAttribute("Close", true)
	local low = Kit.side(root, "Low", 0.5, 1, 6)
	Kit.button(low, "Any", { 780, 936, 300, 78 }, "Gold", "ANY PLACE", 40, "Swap"):SetAttribute("Do", "Any")
	return g
end

-- ---------------------------------------------------------------- windows

-- A name in a colored frame: the style or the aura you use
local function badge(parent: any, name: string, x: number, y: number, p: Demo.Power): any
	local t = Kit.tile(parent, name, { x, y, 126, 146 }, p.Color, p.Name, string.upper(p.Name))
	t:SetAttribute("Open", name)
	return t
end

function Screens.power(kind: string, name: string): Demo.Power
	for _, p in powers(kind) do
		if p.Name == name then
			return p
		end
	end
	return powers(kind)[1]
end

function Screens.Stats(): any
	local g, w = window("Stats", 1300, 760, { 1500, 940, 800 })
	Kit.panel(w, "Body", { 0, 0, 1300, 760 })
	title(w, "PLAYER STATS", 44, 60, 74, "8FD8FF", "Left")
	Kit.tab(w, "Page", "Numbers", { 740, 26, 220, 70 }, "STATS", 34, true)
	Kit.tab(w, "Page", "Power", { 972, 26, 220, 70 }, "STYLES", 34, false)
	Kit.close(w, 1262, 36, 108)
	local p = Demo.Player
	local you = Kit.panel(w, "You", { 36, 122, 470, 602 }, Look.Tile, "Mid")
	local frame = Kit.well(you, "Portrait", { 24, 24, 160, 160 }, T.Gold, "Mid", 0.8)
	bust(picture(frame, "Portrait", { 6, 6, 148, 148 }, { Name = "Picture" }), p.UserId)
	say(you, p.Name, 204, 74, 48, nil, "Left").Name = "Called"
	say(you, p.Tag, 204, 122, 30, T.Dim, "Left", nil, true).Name = "Tag"
	say(you, "OVR", 100, 222, 30, T.Dim)
	picture(you, "Laurel", { 20, 236, 160, 160 }, { ImageColor3 = hex(T.Gold) })
	say(you, tostring(p.OVR), 100, 312, 62).Name = "OVR"
	say(you, "STYLE", 249, 222, 30, T.Dim)
	say(you, "AURA", 385, 222, 30, T.Dim)
	badge(you, "Styles", 186, 246, Screens.power("Styles", Demo.Using.Styles))
	badge(you, "Auras", 322, 246, Screens.power("Auras", Demo.Using.Auras))
	local time = Kit.well(you, "Time", { 24, 428, 422, 68 })
	picture(time, "Clock", { 12, 9, 50, 50 })
	say(time, "PLAYTIME", 78, 33, 30, T.Dim, "Left")
	say(time, p.Playtime, 402, 33, 36, nil, "Right").Name = "Now"
	local next = Kit.well(you, "Next", { 24, 510, 422, 68 })
	say(next, `LEVEL {p.Level}`, 20, 22, 26, nil, "Left")
	say(next, `{math.round(p.Part * 100)}%`, 402, 22, 26, T.Gold, "Right")
	Kit.bar(next, "Bar", { 18, 42, 386, 14 }, T.Gold, p.Part)

	local page = box(w, { 524, 122, 740, 602 }, { Name = "PageNumbers", ZIndex = 3 })
	for i, s in Demo.Stats do
		local x, y = (i - 1) % 2 * 374, math.floor((i - 1) / 2) * 121.6
		local t = Kit.appear(Kit.panel(page, "Stat" .. i, { x, y, 362, 112 }, Look.Tile, "Mid", 0.9))
		picture(t, s[1], { 16, 16, 80, 80 }, { Name = "Picture", ImageColor3 = hex(s[4]) })
		say(t, s[2], 112, 34, 28, T.Dim, "Left")
		say(t, s[3], 112, 74, 48, nil, "Left").Name = "Now"
	end
	local other = box(w, { 524, 122, 740, 602 }, { Name = "PagePower", Visible = false, ZIndex = 3 })
	for i, s in Demo.Styles do
		local t = Kit.appear(
			Kit.tile(other, s.Name, { (i - 1) % 4 * 186, math.floor((i - 1) / 4) * 304, 178, 292 }, s.Color, nil)
		)
		picture(
			t.Face,
			s.Name,
			{ 24, 20, 130, 130 },
			{ Name = "Picture", ImageTransparency = if s.Has then 0 else 0.6 }
		)
		say(t.Face, string.upper(s.Name), 89, 176, 36)
		say(t.Face, string.upper(s.Rare), 89, 212, 24, (Look.Rare :: any)[s.Rare])
		say(
			t.Face,
			if not s.Has then "LOCKED" elseif s.Played then `{s.Played} MATCHES` else "YOURS",
			89,
			254,
			26,
			if s.Has then T.Cream else T.Dim
		)
		t:SetAttribute("Open", "Styles")
	end
	return g
end

function Screens.Codes(): any
	local g, w = window("Codes", 1040, 700, { 1400, 940, 760 })
	Kit.panel(w, "Body", { 0, 0, 1040, 700 })
	title(w, "CODES", 48, 72, 110, "C9A6FF", "Left")
	Kit.close(w, 1000, 42, 124)
	local m = Kit.well(w, "Middle", { 44, 154, 952, 330 }, "C9D2F4", "Big", 0.8)
	local a = say(m, `TRY THE CODE <font color="#{T.Gold}">{Demo.Codes.Hint}</font>!`, 476, 62, 54)
	local b = say(m, `<font color="#{T.Gold}">LIKE</font> THE GAME AND JOIN THE GROUP FOR MORE`, 476, 124, 42)
	a.RichText, b.RichText = true, true
	local f = Kit.field(m, "Enter", { 116, 180, 720, 108 }, "ENTER A CODE...", 58)
	f.Input.ClearTextOnFocus = true
	Kit.button(w, "Redeem", { 330, 530, 380, 116 }, "Green", "REDEEM", 62):SetAttribute("Do", "Redeem")
	return g
end

-- ---------------------------------------------------------------- shop

-- Puts the button on a card or into the preview that fits: what it costs, or that you have it already
function Screens.cost(parent: any, b: Box, v: Demo.Good, size: number): any
	local hit
	if v.Has then
		hit = Kit.button(parent, "Cost", b, "Blue", "OWNED", size)
	elseif v.Robux then
		hit = Kit.price(parent, "Cost", b, "R", v.Robux, size)
	elseif v.Stars then
		hit = Kit.price(parent, "Cost", b, "S", v.Stars, size)
	else
		hit = Kit.button(parent, "Cost", b, "Grey", v.How or "SOON", size * 0.72)
	end
	return hit
end

-- One thing for sale
function Screens.offer(parent: any, v: Demo.Good, b: Box): any
	local color = (Look.Rare :: any)[v.Rare]
	local t = Kit.appear(Kit.tile(parent, v.Id, b, v.Rare))
	t:SetAttribute("Good", v.Id)
	local z = math.min(b[3] * 0.86, b[4] - 126)
	picture(t.Face, v.Picture, { (b[3] - z) / 2, 40, z, z }, { Name = "Picture" })
	local chip = Kit.metal(t.Face, "Rare", { 12, 10, #v.Rare * 12 + 30, 32 }, color, "Low", 0.7)
	say(chip, string.upper(v.Rare), (#v.Rare * 12 + 30) / 2, 15, 20)
	say(t.Face, v.Name, b[3] / 2, b[4] - 82, math.min(32, b[3] / #v.Name * 2.1))
	Screens.cost(t.Face, { 14, b[4] - 64, b[3] - 28, 52 }, v, 30):SetAttribute("Good", v.Id)
	return t
end

function Screens.Shop(): any
	local g, w = window("Shop", 1560, 900, { 1660, 990, 960 })
	Kit.panel(w, "Body", { 0, 0, 1560, 900 })
	title(w, "SHOP", 44, 68, 104, T.Gold, "Left")
	if Demo.Shop.Ends then
		local ends = Kit.well(w, "Ends", { 290, 38, 380, 62 })
		picture(ends, "Clock", { 10, 7, 48, 48 }, { ImageColor3 = hex(T.Gold) })
		say(ends, "NEW THINGS IN 6D 14H", 72, 30, 29, T.Cream, "Left").Name = "Now"
	end
	local money = plate(w, "Money", { 1120, 30, 330, 78 }, Look.Button.Mint, "Star")
	money.Icon.ImageColor3 = hex("FFE98A")
	say(money.Well, Kit.comma(Demo.Player.Stars), 218, 27, 38, nil, "Right").Name = "Now"
	Kit.close(w, 1520, 42, 124)

	local tabs = box(w, { 32, 134, 236, 640 }, { Name = "Tabs", ZIndex = 3 })
	for i, t in Demo.Shop.Tabs do
		local h = Kit.tab(tabs, "Shelf", t[1], { 0, (i - 1) * 98, 236, 88 }, nil, nil, i == 1)
		picture(h.Face, t[2], { 14, 16, 56, 56 }, { Name = "Picture" })
		say(h.Face, t[3], 82, 43, 35, nil, "Left")
	end
	say(
		w,
		"STARS COME FROM PLAYING.\nROBUX THINGS ARE ONLY FOR THE LOOK\nOR SAVE YOU TIME.",
		150,
		812,
		19,
		T.Dim,
		"Center",
		nil,
		true
	).LineHeight =
		1.05

	-- the first page: one big picture, four small ones
	local page = box(w, { 288, 134, 820, 738 }, { Name = "PageFeatured", ZIndex = 3 })
	local big = good(Demo.Shop.Big)
	local h = Kit.appear(Kit.hit(page, big.Id, { 0, 0, 820, 420 }))
	h:SetAttribute("Press", true)
	h:SetAttribute("Good", big.Id)
	Kit.fade(Kit.plate(h, "Big", "Plate", "FFFFFF", 0.9, { Name = "Body" }), hex("6A35D8"), hex("141A52"), 65)
	local clip = box(h, { 6, 6, 808, 408 }, { Name = "Scene", ClipsDescendants = true, ZIndex = 2 })
	picture(clip, "Rays", { 236, 220, 1000, 1000 }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(T.Mint),
		ImageTransparency = 0.45,
		ZIndex = 1,
	}):SetAttribute("Spin", 12)
	Kit.vanish(Kit.pattern(clip, "Dots", 64, 0.82), 1, 0, 0)
	Kit.pattern(clip, "Stripes", 640, 0.95)
	picture(clip, "Feature", { -52, -34, 580, 580 }, { Name = "Hero", ZIndex = 4 })
	Kit.plate(h, "Big", "Line", "B48CFF", 0.9, { ZIndex = 3 })
	local face = box(h, { 0, 0, 820, 420 }, { Name = "Face", ZIndex = 5 })
	local chip = Kit.metal(face, "Rare", { 520, 40, 190, 44 }, Look.Rare.Legendary, "Low", 0.9)
	say(chip, "LEGENDARY", 95, 21, 28)
	title(face, "NIGHT", 520, 132, 92, "8FF4E0", "Left")
	title(face, "COURT", 520, 216, 92, "8FF4E0", "Left")
	say(face, big.Text, 522, 268, 23, T.Cream, "Left", 280, true)
	Screens.cost(face, { 520, 326, 250, 72 }, big, 42):SetAttribute("Good", big.Id)
	for i, id in Demo.Shop.Next do
		Screens.offer(page, good(id), { (i - 1) * 207.5, 434, 197, 304 })
	end
	-- the other pages fill this list
	local list = Kit.scroll(w, "List", { 288, 134, 826, 738 }, 738, 8)
	list.Visible = false

	-- what is picked, big, with everything you can do
	local side = Kit.panel(w, "Side", { 1126, 134, 402, 738 }, Look.Tile, "Mid")
	local stage = Kit.well(side, "Stage", { 18, 18, 366, 322 }, "FFFFFF", "Mid")
	local room = box(stage, { 5, 5, 356, 312 }, { Name = "Room", ClipsDescendants = true, ZIndex = 2 })
	picture(room, "Rays", { 178, 156, 560, 560 }, {
		Name = "Light",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(Look.Rare.Legendary),
		ZIndex = 1,
	}):SetAttribute("Spin", 16)
	picture(room, "Soft", { 178, 156, 420, 420 }, {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex(Look.Rare.Legendary),
		ZIndex = 1,
	})
	picture(
		room,
		big.Picture,
		{ 178, 156, 280, 280 },
		{ Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }
	):SetAttribute("Bob", 2)
	say(side, big.Name, 201, 376, 46).Name = "Called"
	say(side, "LEGENDARY", 201, 418, 28, Look.Rare.Legendary).Name = "Rare"
	say(side, big.Text, 201, 442, 28, T.Cream, "Center", 350, true).Name = "Text"
	Kit.button(side, "Try", { 18, 540, 178, 66 }, "Blue", "TRY ON", 33):SetAttribute("Do", "Try")
	Kit.button(side, "Gift", { 206, 540, 178, 66 }, "Purple", "GIFT", 33, "Gift"):SetAttribute("Do", "Gift")
	Screens.cost(side, { 18, 620, 366, 98 }, big, 54):SetAttribute("Do", "Buy")
	return g
end

-- ---------------------------------------------------------------- match

-- The key or mouse button that does it
-- where the round buttons for thumbs are: x and y of the middle, how big, which color
Screens.Thumbs = {
	Shoot = { 1716, 890, 112, "35F28A" },
	Jump = { 1500, 950, 84, "3E8BFF" },
	Pass = { 1546, 770, 84, "FFC63D" },
	Burst = { 1726, 668, 80, "A56BFF" },
} :: { [string]: { any } }

-- The picture of a key, a mouse button or a gamepad button
function Screens.key(parent: any, k: string, right: number, y: number)
	local mouse = k == "LMB" or k == "RMB"
	local wide = if #k > 1 and not mouse then 76 else 42
	local m = Kit.metal(parent, "Key", { right - wide, y - 21, wide, 42 }, "8A97D8", "Low", 0.75)
	m.ZIndex = 7
	if mouse then
		picture(m, "Mouse", { 4, 3, 35, 35 }, { ZIndex = 5 })
		flat(m, { if k == "LMB" then 13 else 22, 8, 8, 11 }, T.Mint, 0, 3, { ZIndex = 6 })
	else
		say(m, k, wide / 2, 20, if wide > 50 then 21 else 27)
	end
end

function Screens.Match(): any
	local g, root = screen("Match", 10, { WIDE, HIGH, 860 })
	g.Enabled = false
	local t, m = Demo.Teams, Demo.Match
	local top = Kit.side(root, "Top", 0.5, 0)
	for i, side in { "Home", "Away" } do
		local x = if i == 1 then 566 else 1018
		local plate = Kit.metal(top, side, { x, 18, 276, 74 }, (Look :: any)[side], "Mid", 0.9)
		say(plate, (t :: any)[side], 138, 36, 44)
		local score = Kit.panel(top, side .. "Score", { if i == 1 then 848 else 934, 12, 80, 92 }, nil, "Low", 1.2)
		say(score, tostring((m :: any)[side]), 40, 45, 62).Name = "Now"
	end
	local clock = Kit.panel(top, "Clock", { 860, 108, 142, 48 }, nil, "Low")
	say(clock, "3:54", 71, 23, 36, T.Gold).Name = "Now"
	local shot = Kit.panel(top, "Shot", { 1010, 108, 66, 48 }, nil, "Low")
	say(shot, tostring(m.Shot or ""), 33, 23, 34, "FFFFFF").Name = "Now"
	shot.Visible = m.Shot ~= nil
	Kit.button(Kit.side(root, "Corner", 1, 0), "Leave", { 1622, 22, 218, 60 }, "Red", "LEAVE", 32)
		:SetAttribute("Do", "Leave")

	local left = Kit.side(root, "Left", 0, 0.5)
	local quests = box(left, { 22, 396, 384, 420 }, { Name = "Quests" })
	Kit.button(quests, "Fold", { 0, 0, 52, 46 }, "Dark", nil, nil, "Left"):SetAttribute("Do", "Fold")
	say(quests, "DAILY QUESTS", 66, 22, 30, nil, "Left")
	say(quests, "RESETS IN 9H", 384, 24, 22, T.Gold, "Right").Name = "Resets"
	for i, q in Demo.Quests do
		local n, goal = q[4] :: number, q[5] :: number
		local row = Kit.panel(quests, "Quest" .. i, { 0, 58 + (i - 1) * 94, 384, 86 }, Look.Tile, "Mid", 0.75)
		local gain = Kit.well(row, "Gain", { 9, 9, 68, 68 }, T.Gold)
		picture(gain, q[1] :: string, { 14, 4, 40, 40 }, { ImageColor3 = hex(T.Gold) })
		say(gain, q[2] :: string, 34, 53, 22)
		say(row, q[3] :: string, 92, 27, 28, nil, "Left")
		Kit.bar(row, "Bar", { 92, 52, 210, 16 }, Look.Home, n / goal)
		say(row, `{n}/{goal}`, 368, 60, 25, T.Dim, "Right").Name = "Now"
	end

	-- on a PC and with a gamepad: what every key does. Live changes the words with and without the ball
	local right = Kit.side(root, "Right", 1, 1)
	local keys = box(right, { 1440, 620, 400, 400 }, { Name = "Keys" })
	local low = Kit.side(root, "Low", 0.5, 1)
	local touch = Kit.side(root, "Touch", 1, 1)
	touch.Visible = false
	local rows = 0
	for _, a in m.Actions do
		if not a.Big then
			rows += 1
		end
	end
	local at = 0
	for _, a in m.Actions do
		if a.Big then -- the two moves
			local color = if a.Big == 1 then Look.Home else Look.Away
			local h = Kit.hit(low, "Move" .. a.Big, { if a.Big == 1 then 806 else 936, 892, 118, 126 })
			h:SetAttribute("Press", true)
			h:SetAttribute("Act", a.Id)
			local glow = Kit.plate(h, "Mid", "Fill", color, 0.9, { Name = "Ready", ZIndex = 0, Visible = false })
			glow.Position, glow.Size = UDim2.fromOffset(-9, -9), UDim2.new(1, 18, 1, 18)
			glow.ImageTransparency = 0.6
			glow:SetAttribute("Breathe", true)
			Kit.fade(Kit.plate(h, "Mid", "Plate", "FFFFFF", 0.9, { Name = "Body" }), hex("2B377C"), hex("12173F"))
			Kit.plate(h, "Mid", "Line", color, 0.9, { ZIndex = 3 })
			local face = box(h, { 0, 0, 118, 126 }, { Name = "Face", ZIndex = 4 })
			picture(face, a.Icon, { 17, 20, 84, 84 }, { ImageTransparency = 0.78 })
			local words = say(face, a.Ball, 59, 68, 32)
			words.Size, words.LineHeight = UDim2.fromOffset(118, 100), 0.86
			local wait = flat(h, { 5, 5, 108, 116 }, Look.Ink, 0.25, 10, { Name = "Wait", ZIndex = 6, Visible = false })
			say(wait, "4", 54, 58, 60, T.Gold).Name = "Now"
			Screens.key(h, a.Key, 80, 0)
		else
			local row = box(keys, { 0, 400 - (rows - at) * 58, 400, 58 }, { Name = a.Id })
			local shade = flat(row, { 60, 8, 296, 42 }, Look.Ink, 0, 6, { Name = "Shade", ZIndex = 1 })
			Kit.vanish(shade, 1, 0.35, 0)
			say(row, a.Ball, 346, 29, 27, nil, "Right")
			Screens.key(row, a.Key, 400, 29)
			at += 1
		end
		-- on a phone: a big round button for the thumb
		local spot = Screens.Thumbs[a.Id]
		if spot then
			local r = spot[3]
			local h = Kit.hit(touch, a.Id, { spot[1] - r, spot[2] - r, r * 2, r * 2 })
			h:SetAttribute("Press", true)
			h:SetAttribute("Act", a.Id)
			picture(h, "Hex", { 0, 0, r * 2, r * 2 }, { Name = "Body", ImageColor3 = hex(spot[4]), ZIndex = 1 })
			local face = box(h, { 0, 0, r * 2, r * 2 }, { Name = "Face", ZIndex = 3 })
			picture(face, a.Icon, { r * 0.55, r * 0.36, r * 0.9, r * 0.9 }, { Name = "Picture" })
			say(face, a.Ball, r, r * 1.5, r * 0.3)
			local wait = picture(h, "Hex", { 0, 0, r * 2, r * 2 }, {
				Name = "Wait",
				ImageColor3 = hex(Look.Ink),
				ImageTransparency = 0.3,
				ZIndex = 6,
				Visible = false,
			})
			say(wait, "4", r, r, r * 0.8, T.Gold).Name = "Now"
		end
	end

	-- stamina above, the aura below it
	local stamina = Kit.metal(low, "Energy", { 774, 796, 312, 32 }, "8A97D8", "Low", 0.7)
	Kit.bar(stamina, "Bar", { 9, 8, 294, 16 }, T.Mint, 0.66)
	stamina.Bar.ZIndex = 4
	for i = 1, m.Stamina - 1 do
		flat(stamina, { 9 + i / m.Stamina * 294 - 2, 7, 4, 18 }, Look.Ink, 0, nil, { Name = "Cut", ZIndex = 6 })
	end
	local power = Kit.metal(low, "Aura", { 744, 834, 372, 44 }, "8A97D8", "Low", 0.9)
	Kit.bar(power, "Bar", { 12, 11, 348, 22 }, T.Gold, m.Aura)
	power.Bar.ZIndex = 4
	local using = Screens.power("Auras", Demo.Using.Auras)
	say(power, string.upper(using.Name), 186, 21, 25).Name = "Now"
	picture(power, using.Name, { -36, -14, 72, 72 }, { Name = "Sign", ZIndex = 6 })
	if m.Sparks then
		local lamps = box(low, { 930, 730, 0, 0 }, { Name = "Sparks" })
		for i = 1, m.Sparks.Goal do
			local x = (i - (m.Sparks.Goal + 1) / 2) * 66
			local lamp = box(lamps, { x - 32, -32, 64, 64 }, { Name = "Spark" .. i })
			picture(
				lamp,
				"Spark",
				{ 6, 6, 52, 52 },
				{ Name = "Off", ImageColor3 = hex("3A4684"), ImageTransparency = 0.25 }
			)
			local on = box(lamp, { 0, 0, 64, 64 }, { Name = "On", Visible = i <= m.Sparks.Now, ZIndex = 7 })
			picture(on, "Soft", { -28, -28, 120, 120 }, { ImageColor3 = hex(T.Gold), ImageTransparency = 0.2 })
			picture(on, "Spark", { 0, 0, 64, 64 }, { Name = "Picture", ImageColor3 = hex("FFE27A"), ZIndex = 2 })
		end
		title(lamps, m.Sparks.Full, 0, -62, 54, T.Gold).Name = "Full"
		lamps.Full.Visible = false
	end

	-- the shot meter stands beside the player while the button is held
	local meter = Kit.well(low, "Meter", { 1086, 420, 46, 290 }, "FFFFFF", "Low", 0.8)
	meter.Visible = false
	local zone = box(meter, { 8, 8, 30, 274 }, { Name = "Zone", ZIndex = 3 })
	Kit.fade(flat(zone, { 0, 0, 30, 274 }, "FFFFFF", 0, 4, { Name = "Full" }), hex("FFE27A"), hex("FF7A4A"), 90)
	zone.Full.AnchorPoint, zone.Full.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
	zone.Full.Size = UDim2.fromScale(1, 0.5)
	flat(zone, { 0, 30, 30, 40 }, "35F28A", 0.1, 3, { Name = "Green", ZIndex = 2 })
	Kit.outline(zone.Green, "D8FFE6", 2)
	flat(zone, { -6, 100, 42, 6 }, "FFFFFF", 0, 3, { Name = "Line", ZIndex = 4 })

	-- the big words after a basket, Live lets them fly in
	local call = Kit.side(root, "Call", 0.5, 0.5, 9)
	call.Visible = false
	local band = Kit.metal(call, "Band", { 480, 300, 900, 130 }, Look.Home, "Mid", 1.2)
	title(band, "TIDES SCORED!", 450, 64, 100, "FFFFFF").Name = "Now"
	return g
end

-- After the match: who won, what everybody did, what you get, and what is played next
local COLUMNS =
	{ { "Points", "PTS" }, { "Assists", "AST" }, { "Rebounds", "REB" }, { "Steals", "STL" }, { "Blocks", "BLK" } }
function Screens.Result(): any
	local g, w = window("Result", 1560, 900, { 1700, 1010, 960 })
	local r, t = Demo.Result, Demo.Teams
	local won = if r.Home >= r.Away then "Home" else "Away"
	local mine = won
	for _, p in r.Players do
		mine = if p.You then p.Side else mine
	end
	Kit.panel(w, "Body", { 0, 0, 1560, 900 })
	title(w, if mine == won then "VICTORY!" else "NEXT TIME!", 48, 74, 104, (Look :: any)[won], "Left").Name = "Title"
	for i, side in { "Home", "Away" } do
		local plate = Kit.metal(w, side, { if i == 1 then 640 else 1094, 30, 276, 74 }, (Look :: any)[side], "Mid", 0.9)
		say(plate, (t :: any)[side], 138, 36, 44)
		local score = Kit.panel(w, side .. "Score", { if i == 1 then 922 else 1010, 22, 80, 92 }, nil, "Low", 1.2)
		say(score, tostring((r :: any)[side]), 40, 45, 60)
	end

	-- everybody, best first
	local list = table.clone(r.Players)
	table.sort(list, function(a: any, b: any)
		return a.Points > b.Points
	end)
	local room = box(w, { 36, 150, 970, 480 }, { Name = "Table", ZIndex = 3 })
	for i, side in { "Home", "Away" } do
		local half = box(room, { (i - 1) * 490, 0, 480, 480 }, { Name = side })
		for c, k in COLUMNS do
			say(half, k[2], 206 + c * 50, 18, 22, T.Dim)
		end
		local n = 0
		for _, p in list do
			if p.Side == side then
				local row = Kit.appear(
					Kit.panel(
						half,
						"Row",
						{ 0, 40 + n * 86, 480, 78 },
						if p.You then { Top = "3B4DB0", Low = "232C70" } else Look.Tile,
						"Mid",
						0.75
					)
				)
				flat(row, { 10, 14, 7, 48 }, (Look :: any)[side], 0, 3, { ZIndex = 4 })
				say(row, p.Name, 28, 38, math.min(32, 330 / #p.Name), if p.You then T.Gold else nil, "Left")
				for c, k in COLUMNS do
					local many = (p :: any)[k[1]]
					say(
						row,
						tostring(many),
						206 + c * 50,
						38,
						if c == 1 then 36 else 30,
						if many == 0 then T.Dim else nil
					)
				end
				n += 1
			end
		end
	end

	-- the best player
	local mvp = Kit.panel(w, "Mvp", { 1028, 150, 496, 268 }, Look.Tile, "Mid")
	mvp.ClipsDescendants = true
	picture(mvp, "Rays", { -130, -130, 520, 520 }, { ImageColor3 = hex(T.Gold), ImageTransparency = 0.55, ZIndex = 1 }):SetAttribute(
		"Spin",
		40
	)
	bust(picture(mvp, "Portrait", { 20, 26, 218, 218 }, { Name = "Picture", ZIndex = 3 }), (r :: any).MvpId)
	picture(mvp, "Crown", { 252, 24, 60, 60 }, { ImageColor3 = hex(T.Gold), ZIndex = 4 })
	title(mvp, "MVP", 322, 56, 70, T.Gold, "Left")
	say(mvp, r.Mvp, 256, 128, math.min(48, 380 / #r.Mvp), nil, "Left").Name = "Called"
	say(mvp, r.Why, 256, 164, 26, T.Cream, "Left", 226).Name = "Why"
	for i, v in r.Gain do
		local b = Kit.appear(Kit.well(w, "Gain" .. i, { 1028 + (i - 1) * 168, 436, 160, 194 }, v[4], "Mid", 0.8))
		picture(b, v[1], { 40, 18, 80, 80 }, { ImageColor3 = hex(v[4]) })
		say(b, v[2], 80, 124, 44).Name = "Now"
		say(b, v[3], 80, 164, 24, T.Dim)
	end

	-- what comes next
	say(w, "VOTE FOR THE NEXT MATCH", 40, 662, 34, nil, "Left")
	local clock = say(w, tostring(r.Seconds), 1520, 662, 44, T.Gold, "Right")
	clock.Name = "Now"
	for i, id in Demo.Vote do
		local v = Demo.Modes[1]
		for _, mode in Demo.Modes do
			v = if mode.Id == id then mode else v
		end
		local h = Kit.appear(Kit.tile(w, "Vote" .. i, { 36 + (i - 1) * 502, 694, 484, 172 }, v.Color))
		h.ZIndex = 3
		h:SetAttribute("Vote", i)
		picture(h.Face, v.Icon, { 20, 24, 124, 124 }, { Name = "Picture" })
		title(h.Face, v.Name, 162, 54, math.min(56, 540 / #v.Name), v.Color, "Left")
		if v.Tag ~= "" then
			local chip = Kit.metal(h.Face, "Tag", { 396, 14, 74, 40 }, v.Color, "Low", 0.8)
			say(chip, v.Tag, 37, 19, 26)
		end
		say(h.Face, v.Text, 162, 96, 25, T.Cream, "Left")
		say(h.Face, "0", 162, 136, 34, T.Gold, "Left").Name = "Votes"
		picture(h.Face, "Check", { 412, 112, 52, 52 }, { Name = "Mine", ImageColor3 = hex(T.Mint), Visible = false })
	end
	return g
end

Screens.powers = powers
Screens.Order = {
	"Lobby",
	"Match",
	"Result",
	"Shop",
	"Stats",
	"Codes",
	"Styles",
	"Auras",
	"Earn",
	"Locker",
	"Teams",
	"Join",
	"Title",
	"Loading",
}

-- For Studio's command bar: puts all screens into StarterGui, to move and recolor them by hand.
function Screens.edit()
	local StarterGui = game:GetService("StarterGui")
	local old = StarterGui:FindFirstChild("TipOff")
	if old then
		old:Destroy()
	end
	local holder = Kit.new("ScreenGui", { Name = "TipOff", ResetOnSpawn = false }, StarterGui)
	for _, name in Screens.Order do
		(Screens :: any)[name]().Parent = holder
	end
end

return Screens
