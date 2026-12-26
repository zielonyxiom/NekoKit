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
local tone = Kit.tone
local T = Look.Text
local WIDE, HIGH = 1861, 1048
local WHITE = Color3.new(1, 1, 1)

-- The sport that is played now
function Screens.sport(): Demo.Sport
	return Demo.Sports[Demo.Sport]
end

-- The things that change with the sport carry an attribute, so Live.sport finds them:
-- SportIcon is the flat ball, SportBall the real one ("Real") or the white one that gets a color ("White")
local function ballIcon(parent: any, b: Box, color: string?, props: any?): any
	local i = if color
		then Kit.icon(parent, "Flat" .. Screens.sport().Ball, b, color, props)
		else picture(parent, "Flat" .. Screens.sport().Ball, b, props)
	i:SetAttribute("SportIcon", true)
	return i
end
local function ball(parent: any, b: Box, colors: { string }?, props: any?): any
	local white = colors and #colors > 0
	local i = picture(parent, (if white then "White" else "") .. Screens.sport().Ball, b, props)
	i:SetAttribute("SportBall", if white then "White" else "Real")
	if white then
		Kit.fade(i, colors :: any, 65)
	end
	return i
end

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

-- The black window: light around it, a net inside, a spiky corner with an icon, a title that ends in a curve
local function window(name: string, wide: number, high: number, size: Box, icon: string, words: string): (any, any)
	local colors = (Look.Title :: any)[name]
	local g, root = screen(name, 20, size)
	g:SetAttribute("Window", true)
	g.Enabled = false
	new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = tone(Look.Ink, 1),
		BackgroundTransparency = 0.5,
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
	picture(w, "Spikes", { -62, -58, 150, 150 }, { ZIndex = 1 })
	Kit.frame(w, "Glow", colors[3], 0.9, { ImageTransparency = 0.35, ZIndex = 0 })
	Kit.frame(w, "Window", colors[3], 0.5, { ZIndex = 1 })
	local inside = box(w, { 9, 9, wide - 18, high - 18 }, { Name = "Inside", ClipsDescendants = true, ZIndex = 1 })
	local low = flat(inside, { 0, high * 0.35, wide, high * 0.65 }, colors[3], 0, nil, { ZIndex = 1 })
	Kit.vanish(low, { 1, 0.86 })
	picture(inside, "Net", { -60, high * 0.18, wide * 1.15, wide * 0.8 }, {
		ImageColor3 = tone(colors[3], 1),
		ImageTransparency = 0.94,
		Rotation = -8,
		ZIndex = 1,
	})
	local banner = picture(w, "Banner", { 14, 13, wide - 84, 46 }, { ZIndex = 2 })
	Kit.fade(banner, { colors[1], colors[2] }, 0)
	local corner = box(w, { 8, 8, 62, 56 }, { Name = "Corner", ZIndex = 3 })
	flat(corner, { -2, -2, 58, 58 }, Look.Ink, 0, 29, { ZIndex = 1 })
	if icon == "Ball" then
		ballIcon(corner, { 2, 2, 50, 50 }, colors[1])
	else
		Kit.icon(corner, icon, { 2, 2, 50, 50 }, colors[1])
	end
	local t = say(w, words, 82, 36, 40, nil, "Left", nil, "Fat")
	t.Name = "Title"
	t.UIStroke.Thickness = 4
	for i, s in { { wide - 158, 14, 74 }, { wide - 230, 48, 54 } } do
		picture(w, "Shine", { s[1], s[2], s[3], s[3] }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 18,
			ZIndex = 6,
		}):SetAttribute("Twinkle", i)
	end
	Kit.close(w, { wide - 76, 13, 62, 47 })
	return g, w
end

-- A heading in the middle, with a line that gets invisible at both ends
local function heading(parent: any, text: string, x: number, y: number, wide: number, colors: { string }, size: number?)
	local t = title(parent, text, x, y, size or 28, colors, nil, "Font")
	Kit.line(parent, x - wide / 2, y + 20, wide, colors[1])
	return t
end

-- Fits words into a width, the font is about 0.62 times as wide as high
local function fits(text: string, wide: number, most: number): number
	return math.min(most, wide / (math.max(#text, 1) * 0.6))
end

-- ---------------------------------------------------------------- pictures of things

function Screens.thing(id: string): Demo.Thing?
	for _, v in Demo.Things do
		if v.Id == id then
			return v
		end
	end
	return nil
end

-- Draws a thing into a box: a ball in its colors, a card, an effect, an emote, a title, a chat bubble
function Screens.draw(parent: any, v: Demo.Thing, b: Box): any
	local x, y, w, h = b[1], b[2], b[3], b[4]
	local look = v.Look
	if v.Group == "Balls" then
		return ball(parent, b, look, { Name = "Picture" })
	elseif v.Group == "Cards" then
		local wide = h * 0.74
		local c = box(parent, { x + (w - wide) / 2, y, wide, h }, { Name = "Picture", Rotation = -6, ZIndex = 3 })
		Kit.fade(Kit.card(c, "Card", "FFFFFF", h * 0.09), { look[1], look[2] }, 65)
		Kit.pattern(c, "Dots", h * 0.3, 0.86, { ImageColor3 = Color3.new(), ZIndex = 2 })
		Kit.card(c, "Line", "FFFFFF", h * 0.09, { ZIndex = 3 })
		local z = wide * 0.66
		picture(c, look[3], { (wide - z) / 2, (h - z) / 2, z, z }, { ZIndex = 4 })
		return c
	elseif v.Group == "Score FX" then
		local f = box(parent, b, { Name = "Picture", ZIndex = 3 })
		picture(f, "Soft", { -w * 0.15, -h * 0.15, w * 1.3, h * 1.3 }, { ImageColor3 = tone(look[2], 1), ZIndex = 1 })
		Kit.icon(f, look[1], { w * 0.08, h * 0.08, w * 0.84, h * 0.84 }, look[2], { ZIndex = 2 })
		return f
	elseif v.Group == "Titles" then
		local t = title(
			parent,
			look[1],
			x + w / 2,
			y + h / 2,
			fits(look[1], w, h * 0.34),
			{ "FFFFFF", (Look.Rare :: any)[v.Rare] }
		)
		t.Name = "Picture"
		return t
	elseif v.Group == "Bubbles" then
		return Kit.icon(parent, "Hi", b, look[1], { Name = "Picture" })
	end
	return picture(parent, look[1], b, { Name = "Picture" })
end

-- The Id of a thing or the name of a picture, for lists in the shop
local function draw(parent: any, what: string, b: Box): any
	local v = Screens.thing(what)
	return if v then Screens.draw(parent, v, b) else picture(parent, what, b, { Name = "Picture" })
end

-- The picture of the player, or the one of the example
local function face(parent: any, b: Box, id: number): any
	local i = picture(parent, "You", b, { Name = "You" })
	if id > 0 then
		i.Image = `rbxthumb://type=AvatarBust&id={id}&w=420&h=420`
		i.ImageRectOffset, i.ImageRectSize = Vector2.zero, Vector2.zero
	end
	return i
end

-- ---------------------------------------------------------------- lobby

function Screens.Lobby(): any
	local g, root = screen("Lobby", 5, { WIDE, HIGH, 800 })
	local you = Demo.Player
	local left = Kit.side(root, "Left", 0, 0.5)

	local friends = flat(left, { 0, 340, 330, 92 }, "3C9E1E", 0, nil, { Name = "Friends" })
	Kit.vanish(friends, { 0.35, 1 }, 0)
	say(friends, "FRIENDS", 17, 15, 17, T.Green, "Left", nil, "Lean")
	local add = Kit.hit(friends, "Invite", { 12, 34, 46, 46 })
	add:SetAttribute("Press", true)
	add:SetAttribute("Go", "Invite")
	flat(add, { 2, 2, 42, 42 }, "123A0A", 0.1, 21)
	picture(add, "Ring", { 0, 0, 46, 46 }, { ImageColor3 = tone("Green", 0.9) })
	Kit.icon(box(add, { 0, 0, 46, 46 }, { Name = "Face", ZIndex = 4 }), "Plus", { 10, 10, 26, 26 }, "Green")
	local row = box(friends, { 68, 36, 250, 42 }, { Name = "List" }) -- Live puts the faces of friends in here
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, row)

	-- coins, gems and the level
	local function money(name: string, y: number, color: string, icon: string, real: boolean, open: string): any
		local c = Kit.hit(left, name, { 12, y, 254, 74 })
		c:SetAttribute("Press", true)
		c:SetAttribute("Open", open)
		Kit.frame(c, "SlantDark", color, 74 / 208)
		Kit.vanish(flat(c, { 60, 33, 120, 8 }, color, 0, 4, { ZIndex = 2 }), { 1, 0.55, 1 }, 0)
		picture(c, "Zap", { 1, 50, 30, 30 })
		local f = box(c, { 0, 0, 254, 74 }, { Name = "Face", ZIndex = 4 })
		if real then
			picture(f, icon, { 12, 9, 56, 56 }, { Name = "Picture" })
		else
			Kit.icon(f, icon, { 12, 9, 56, 56 }, color, { Name = "Picture" })
		end
		Kit.icon(f, "Plus", { 196, 18, 38, 38 }, color, { Name = "Plus" })
		return f
	end
	local coins = money("Coins", 446, "Orange", "Coin", false, "Shop/Coins")
	coins.Picture.UIGradient.Color = ColorSequence.new(tone("FFE94A", 1), tone("FF9A00", 1))
	title(coins, Kit.short(you.Coins), 76, 37, 30, { "FFE94A", "FFAA1F" }, "Left", "Font").Name = "Now"
	local gems = money("Gems", 530, "Magenta", "OneGem", true, "Shop/Gems")
	title(gems, Kit.short(you.Gems), 76, 37, 30, { "FFD8FF", "FF5CF0" }, "Left", "Font").Name = "Now"
	local level = money("Level", 614, "Cyan", "Star", false, "Career")
	title(level, "LVL " .. you.Level, 76, 29, 27, { "FFFFFF", "9AE8FF" }, "Left", "Font").Name = "Now"
	Kit.bar(level, "Bar", { 76, 49, 112, 10 }, "Blue", you.Part)

	local rewards = Kit.button(left, "Rewards", { 12, 700, 178, 36 }, "Blue", "LEVEL REWARDS", 16)
	rewards:SetAttribute("Go", "Rewards")
	local many = Kit.button(left, "Many", { 194, 700, 66, 36 }, "Green", tostring(you.Rewards), 22)
	many:SetAttribute("Go", "Rewards")
	many.Face.Words.Name = "Now"

	-- tasks
	local right = Kit.side(root, "Right", 1, 0.5)
	local list = box(right, { 1562, 418, 299, 236 }, { Name = "Tasks" })
	local back = flat(list, { 0, 0, 299, 236 }, "1C2A6E", 0, nil, { Name = "Back" })
	Kit.vanish(back, { 1, 0.35, 0.2 }, 0)
	picture(list, "Streak", { 22, 9, 96, 24 })
	say(list, Demo.TaskTitle, 246, 21, 17, nil, "Right", nil, "Lean")
	local again = Kit.hit(list, "Refresh", { 256, 3, 36, 36 })
	again:SetAttribute("Press", true)
	again:SetAttribute("Go", "Refresh")
	picture(box(again, { 0, 0, 36, 36 }, { Name = "Face" }), "Refresh", { 0, 0, 36, 36 }, { Name = "Picture" })
	for i in Screens.sport().Tasks do
		local r = box(list, { 0, 42 + (i - 1) * 65, 299, 62 }, { Name = "Task" .. i })
		Kit.vanish(flat(r, { 20, 0, 279, 60 }, "4A78FF", 0, nil, { Name = "Strip" }), { 1, 0.62, 0.55 }, 0)
		picture(r, "Coins", { 14, -3, 52, 52 }, { Name = "Picture" })
		say(r, "", 40, 49, 17).Name = "Get"
		say(r, "", 78, 19, 19, nil, "Left").Name = "Text"
		say(r, "", 290, 44, 18, nil, "Right").Name = "Now"
		Kit.bar(r, "Bar", { 80, 39, 140, 9 }, "Cyan", 0)
		Kit.icon(r, "Check", { 262, 28, 32, 32 }, "Green", { Name = "Done", Visible = false })
	end

	-- the bundle of the week and the season
	local news = Kit.hit(right, "News", { 1682, 676, 160, 212 })
	news:SetAttribute("Press", true)
	news:SetAttribute("Open", "Shop/" .. Demo.News.Section)
	local f = box(news, { 0, 0, 160, 212 }, { Name = "Face" })
	picture(f, "Soft", { -40, -22, 240, 240 }, { ImageColor3 = tone("Magenta", 1), ZIndex = 1 })
	picture(f, "Rays", { -20, 0, 200, 200 }, { ImageColor3 = tone("Magenta", 1), ZIndex = 1 }):SetAttribute("Spin", 24)
	picture(f, Demo.News.Picture, { 4, 14, 152, 152 }, { Name = "Picture" }):SetAttribute("Bob", 1)
	local chip = box(f, { 32, 0, 96, 34 }, { Name = "Chip", ZIndex = 5 })
	Kit.card(chip, "Card", Look.Ink, 9)
	Kit.card(chip, "Line", "Pink", 9, { ZIndex = 2 })
	title(chip, "NEW!", 48, 17, 20, { "FFF3B0", "FFB52E" })
	title(f, Demo.News.Name, 80, 158, fits(Demo.News.Name, 178, 23), { "FFFFFF", "38D8FF" })
	local ends = flat(f, { 24, 178, 112, 30 }, Look.Ink, 0.2, 8, { Name = "Ends", ZIndex = 5 })
	say(ends, "", 56, 15, 20, T.Gold).Name = "Now"
	local season = Kit.hit(right, "Season", { 1682, 900, 160, 140 })
	season:SetAttribute("Press", true)
	season:SetAttribute("Go", "Season")
	local s = box(season, { 0, 0, 160, 140 }, { Name = "Face" })
	picture(s, "Soft", { -10, -26, 180, 180 }, { ImageColor3 = tone("Gold", 1), ZIndex = 1 })
	picture(s, Demo.Season.Picture, { 26, -6, 110, 110 }, { Name = "Picture" }):SetAttribute("Bob", 2)
	title(s, Demo.Season.Name, 80, 116, 29, { "FFE94A", "FF7A1F" })

	-- the row of buttons
	local low = Kit.side(root, "Low", 0.5, 1)
	local x = 318
	for _, m in Demo.Menu do
		if m[1] == "" then
			picture(low, "Four", { x + 9, 966, 28, 28 }, { ImageColor3 = tone("Gold", 1) })
			x += 46
			continue
		end
		local big = m[1] == "Play"
		local z = if big then 136 else 114
		local b = Kit.appear(Kit.tile(low, m[1], { x, 1035 - z, z, z }, m[4]))
		b:SetAttribute("Open", m[1])
		local at = z * (if big then 0.1 else 0.13)
		local spot: Box = { at, at - 4, z - at * 2, z - at * 2 }
		if m[3] == "Ball" then
			ballIcon(b.Face, spot, m[4], { Name = "Picture" })
		else
			Kit.icon(b.Face, m[3], spot, m[4], { Name = "Picture" })
		end
		say(b, m[2], z / 2, z - 2, if big then 32 else 26).ZIndex = 8
		if big then
			for i, q in { { z - 4, 4, 58 }, { 4, z - 6, 64 } } do
				picture(b, "Nova", { q[1], q[2], q[3], q[3] }, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					ImageColor3 = tone("Green", 1),
					ZIndex = 7,
				}):SetAttribute("Twinkle", i)
			end
		elseif m[1] == "Abilities" or m[1] == "Styles" then
			Kit.dot(b, z - 8, 6, 46)
		end
		x += z + 32
	end
	return g
end

-- ---------------------------------------------------------------- match

function Screens.Match(): any
	local g, root = screen("Match", 4, { WIDE, HIGH, 720 })
	g.Enabled = false
	local m = Demo.Match
	local top = Kit.side(root, "Top", 0.5, 0)
	picture(top, "Home", { 652, -4, 208, 52 })
	picture(top, "Away", { 1010, -4, 208, 52 })
	say(top, m.Homes, 757, 20, 34, "FFFFFF", nil, nil, "Fat").Name = "Homes"
	say(top, m.Aways, 1115, 20, 34, "FFFFFF", nil, nil, "Fat").Name = "Aways"
	local s = box(top, { 826, -6, 214, 72 }, { Name = "Score", ZIndex = 4 })
	picture(s, "Score", { 0, 0, 214, 72 }, { ZIndex = 1 })
	say(s, tostring(m.Home), 80, 29, 50, nil, "Right").Name = "Home"
	say(s, "-", 109, 27, 44)
	say(s, tostring(m.Away), 138, 29, 50, nil, "Left").Name = "Away"
	say(top, "0:00", 935, 88, 34).Name = "Clock"

	-- big words after a point
	local call = box(root, { 0, 0, 900, 190 }, {
		Name = "Call",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Visible = false,
		ZIndex = 6,
	})
	picture(call, "Stroke", { 30, 18, 840, 160 }, { Name = "Band", ImageColor3 = tone("Magenta", 1), ZIndex = 1 })
	picture(call, "Stroke", { 50, 34, 800, 128 }, { Name = "Ink", ImageColor3 = tone(Look.Ink, 1), ZIndex = 2 })
	local big = title(call, "", 450, 92, 104, { "FFFFFF", "FFD21F" }, nil, "Fat")
	big.Name, big.UIStroke.Thickness = "Text", 6
	local who = box(call, { 270, 158, 360, 52 }, { Name = "Who", ZIndex = 4 })
	Kit.vanish(flat(who, { 0, 0, 360, 52 }, Look.Ink, 0), { 1, 0.1, 0.1, 1 }, 0)
	say(who, "", 180, 25, 32, nil, nil, nil, "Lean").Name = "Now"

	-- ability and moves
	local low = Kit.side(root, "Low", 0.5, 1)
	local power = Kit.hit(low, "Power", { 832, 838, 236, 38 })
	power:SetAttribute("Act", "Power")
	power:SetAttribute("Press", true)
	Kit.fade(Kit.frame(power, "SlantDark", "FFFFFF", 38 / 208), { "5A2BFF", "FF2BC8", "FF3A24" }, 0)
	local fill = box(power, { 8, 5, 220, 28 }, { Name = "Fill", ClipsDescendants = true, ZIndex = 2 })
	fill.Size = UDim2.fromOffset(220 * m.Power, 28)
	Kit.fade(flat(fill, { 0, 0, 220, 28 }, "FFFFFF", 0.45, 5), { "5A2BFF", "FF2BC8", "FF3A24" }, 0)
	local pf = box(power, { 0, 0, 236, 38 }, { Name = "Face", ZIndex = 4 })
	say(pf, string.upper(Demo.Using.Abilities), 14, 19, 19, nil, "Left", nil, "Fat").Name = "Now"
	say(pf, "0%", 226, 19, 21, nil, "Right", nil, "Lean").Name = "Part"
	Kit.key(power, m.PowerKey, -33, 2, 34):SetAttribute("Hint", true)
	for i, z in { 126, 126, 104 } do
		local x = ({ 731, 882, 1033 })[i]
		local b = Kit.tile(low, "Move" .. i, { x, 1032 - z, z, z }, "FF5A1F")
		b:SetAttribute("Act", tostring(i))
		Kit.fade(b.Body, { "8A2BFF", "FF5A1F" })
		local inside = Kit.pattern(b, "Dots", 40, 0.88, { ZIndex = 1 })
		Kit.fade(inside, { "8A2BFF", "FF5A1F" })
		inside.Size, inside.Position = UDim2.new(1, -14, 1, -14), UDim2.fromOffset(7, 7)
		local pose = picture(b.Face, "Bump", { -6, -16, z + 12, z + 12 }, { Name = "Pose" })
		pose:SetAttribute("Big", z)
		ball(b.Face, { 0, 0, 40, 40 }, nil, { Name = "Ball", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 })
		local wait = box(
			b,
			{ 6, 6, z - 12, z - 12 },
			{ Name = "Wait", ClipsDescendants = true, Visible = false, ZIndex = 6 }
		)
		flat(
			wait,
			{ 0, 0, z - 12, z - 12 },
			"05040A",
			0.35,
			10,
			{ Name = "Shade", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1) }
		)
		say(wait, "", (z - 12) / 2, (z - 12) / 2, 40).Name = "Left"
		local t = say(b, "", z / 2, z - 8, if i == 3 then 27 else 32)
		t.Name, t.ZIndex = "Name", 8
		local k = box(b, { -4, -22, 60, 40 }, { Name = "KeyRoom", ZIndex = 9 })
		k:SetAttribute("Hint", true)
	end
	-- camera lock
	local corner = Kit.side(root, "Corner", 1, 1)
	local aim = Kit.hit(corner, "Aim", { 1741, 918, 66, 66 })
	aim:SetAttribute("Press", true)
	aim:SetAttribute("Act", "Aim")
	picture(box(aim, { 0, 0, 66, 66 }, { Name = "Face" }), "Aim", { 0, 0, 66, 66 }, {
		Name = "Picture",
		ImageColor3 = tone("Blue", 1),
	})
	Kit.key(aim, "SHIFT", -16, -8, 22):SetAttribute("Hint", true)
	return g
end

-- ---------------------------------------------------------------- best player

function Screens.Mvp(): any
	local g, root = screen("Mvp", 30, { WIDE, HIGH, 800 })
	g:SetAttribute("Cover", true)
	g.Enabled = false
	local m = Demo.Mvp
	for name, y in { Up = 0, Down = 1 } :: { [string]: number } do -- the black bars of a film
		local bar = flat(root, { 0, 0, 0, 0 }, "000000", 0, nil, {
			Name = name,
			AnchorPoint = Vector2.new(0, y),
			Position = UDim2.fromScale(0, y),
			Size = UDim2.new(1, 0, 0, 132),
			ZIndex = 1,
		})
		local line = flat(bar, { 0, 0, 0, 0 }, if y == 0 then "Green" else "Orange", 0, nil, { Name = "Edge" })
		line.Size, line.Position = UDim2.new(1, 0, 0, 3), UDim2.new(0, 0, 1 - y, if y == 0 then 0 else -3)
	end
	local glow = flat(root, { 0, 0, 0, 0 }, "7A1BFF", 0, nil, { Name = "Glow", ZIndex = 0 })
	glow.Size, glow.Position = UDim2.new(1, 0, 0, 380), UDim2.new(0, 0, 1, -512)
	Kit.vanish(glow, { 1, 0.35 })
	local top = Kit.side(root, "Top", 0.5, 0)
	local line = title(top, m.Line, 930, 186, 62, { "D8FF2E", "35E01A" }, nil, "Fat")
	line.Name, line.UIStroke.Thickness = "Line", 5
	local low = Kit.side(root, "Low", 0.5, 1)
	picture(low, "Mvp", { 520, 650, 380, 254 }, { Name = "Logo", ZIndex = 4 })
	local name = title(low, m.Name, 916, 832, 58, { "FFE94A", "FF8A1F" }, "Left", "Fat")
	name.Name, name.UIStroke.Thickness = "Who", 5
	say(low, m.Stat, 918, 882, 27, nil, "Left", nil, "Lean").Name = "Stat"
	local pay = box(low, { 1330, 726, 300, 64 }, { Name = "Pay", ZIndex = 3 })
	picture(pay, "Coin", { 0, 6, 50, 50 }, { ImageColor3 = tone("Gold", 1) })
	title(pay, "+" .. m.Coins, 58, 32, 36, { "FFE94A", "FFAA1F" }, "Left", "Font").Name = "Coins"
	picture(pay, "Star", { 166, 6, 50, 50 }, { ImageColor3 = tone("Cyan", 1) })
	title(pay, "+" .. m.Exp, 224, 32, 36, { "FFFFFF", "38D8FF" }, "Left", "Font").Name = "Exp"
	local on = Kit.button(low, "Next", { 1330, 940, 250, 66 }, "Green", "CONTINUE", 30)
	on:SetAttribute("Do", "Continue")
	return g
end

-- ---------------------------------------------------------------- spins

function Screens.powers(kind: string): { Demo.Power }
	return if kind == "Styles" then Demo.Styles else Demo.Abilities
end
-- The words for a power. Styles have other names in every sport.
function Screens.called(kind: string, name: string): string
	return if kind == "Styles" then Screens.sport().Styles[tonumber(name) or 1] or name else name
end

local function spins(kind: string): any
	local g, root = screen(kind, 10, { WIDE, HIGH, 860 })
	g:SetAttribute("Cover", true)
	g.Enabled = false
	local one = if kind == "Styles" then "Style" else "Ability"
	-- a dark room with a light in the color of what you have
	local room = flat(
		root,
		{ 0, 0, 0, 0 },
		"0B0E22",
		0,
		nil,
		{ Name = "Room", Size = UDim2.fromScale(1, 1), ZIndex = 0 }
	)
	room.ClipsDescendants = true
	local function wash(name: string, y: number, high: number, from: number, till: number, deep: number)
		local f = flat(room, { 0, 0, 0, 0 }, "FFFFFF", 0, nil, { Name = name, ZIndex = 2 })
		f.Position, f.Size = UDim2.fromScale(0, y), UDim2.fromScale(1, high)
		Kit.vanish(f, { from, till })
		f:SetAttribute("Tint", deep)
	end
	wash("Wall", 0, 0.655, 0.72, 0.9, 0.7)
	wash("Floor", 0.655, 0.345, 0.45, 0.72, 0.5)
	local net = picture(room, "Net", { 0, 0, 0, 0 }, { ImageTransparency = 0.955, ZIndex = 1 })
	net.Size, net.Position = UDim2.fromScale(1.2, 1.4), UDim2.fromScale(-0.1, -0.3)
	local light = picture(room, "Soft", { 0, 0, 1500, 1300 }, {
		Name = "Light",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		ImageTransparency = 0.35,
		ZIndex = 3,
	})
	light:SetAttribute("Tint", 0.75)
	local rays = picture(room, "Rays", { 0, 0, 1700, 1700 }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ImageTransparency = 0.82,
		ZIndex = 3,
	})
	rays:SetAttribute("Tint", 1)
	rays:SetAttribute("Spin", 6)

	local mid = Kit.side(root, "Mid", 0.5, 0.5)
	picture(mid, "Soft", { 640, 770, 580, 120 }, { ImageColor3 = Color3.new(), ZIndex = 1 })
	for i = 1, 2 do
		local a = picture(mid, "Aura" .. i, { 530, 178, 800, 700 }, { ZIndex = if i == 1 then 1 else 4 })
		a:SetAttribute("Tint", if i == 1 then 1 else 1.4)
		a:SetAttribute("Fire", i)
	end
	picture(mid, "Hero", { 674, 155, 512, 819 }, { Name = "You", ZIndex = 3 })
	local reel = box(
		mid,
		{ 480, 330, 900, 240 },
		{ Name = "Reel", ClipsDescendants = true, Visible = false, ZIndex = 8 }
	)
	reel:SetAttribute("Room", true)
	picture(mid, "Soft", { 930, 560, 900, 900 }, {
		Name = "Flare",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false,
		ZIndex = 7,
	})

	local top = Kit.side(root, "Top", 0.5, 0)
	say(top, `Current {one}:`, 930, 42, 28).Name = "Small"
	Kit.line(top, 676, 72, 508, "FFFFFF")
	Kit.line(top, 676, 160, 508, "FFFFFF")
	local name = say(top, "", 930, 114, 72)
	name.Name = "Now"
	Kit.fade(name, { WHITE, WHITE })
	local what = flat(top, { 662, 172, 536, 104 }, "000000", 0, 8, { Name = "What" })
	Kit.vanish(what, { 0.45, 1 })
	say(what, "", 268, 12, 27, nil, nil, 510, "Thin").Name = "Text"

	-- everything there is, on the left
	local left = Kit.side(root, "Left", 0, 0.5)
	picture(left, "Lock", { 6, 218, 40, 40 }, { Name = "Sign" })
	local lock = Kit.button(left, "Lock", { 52, 214, 180, 50 }, "Green", "LOCK", 28)
	lock:SetAttribute("Do", "Lock")
	local shelf = box(left, { 0, 278, 258, 560 }, { Name = "Shelf" })
	Kit.card(shelf, "Card", "0C0918", 12, { ImageTransparency = 0.25 })
	local list = Kit.scroll(shelf, "List", { 0, 8, 250, 544 }, #Screens.powers(kind) * 238 + 8, "Magenta")
	for i, p in Screens.powers(kind) do
		local color = (Look.Rare :: any)[p.Rare]
		local b = Kit.appear(Kit.hit(list, p.Name, { 9, 6 + (i - 1) * 238, 224, 226 }))
		b:SetAttribute("Press", true)
		b:SetAttribute("Power", p.Name)
		Kit.frame(b, "Glow", color, 0.42, { ImageTransparency = 0.45, ZIndex = 0 })
		Kit.fade(Kit.card(b, "Card", "FFFFFF", 14), { tone(color, 0.75), tone(color, 0.38) })
		local clip = box(b, { 6, 6, 212, 214 }, { Name = "Art", ClipsDescendants = true, ZIndex = 2 })
		for q = 0, 1 do
			flat(clip, { -40 + q * 118, 20, 46 + q * 20, 300 }, "FFFFFF", 0.78, nil, { Rotation = 45 })
		end
		Kit.vanish(Kit.pattern(clip, "Dots", 52, 0.78, { ImageColor3 = Color3.new() }), { 0, 1 }, 60)
		ballIcon(clip, { 26, 24, 164, 164 }, nil, { ImageColor3 = tone(color, 0.86), Name = "Sign" })
		Kit.card(b, "Line", color, 14, { ZIndex = 3 })
		local called = Screens.called(kind, p.Name)
		local n = say(b, called, 112, 84, 29, nil, nil, 206)
		n.Name, n.TextYAlignment = "Name", Enum.TextYAlignment.Center
		n.Position, n.Size = UDim2.fromOffset(112, 60), UDim2.fromOffset(206, 90)
		local state = flat(b, { 10, 176, 204, 40 }, "000000", 0.3, 10, { Name = "State", ZIndex = 4 })
		say(state, "", 102, 20, 24).Name = "Now"
		picture(b, "Lock", { 174, 10, 40, 40 }, { Name = "Closed", ZIndex = 6 })
	end

	-- the chances, on the right
	local right = Kit.side(root, "Right", 1, 0)
	local info = Kit.button(right, "Info", { 1468, 18, 82, 44 }, "Purple", nil, nil, "Question", true)
	info:SetAttribute("Do", "Info")
	say(info, "INFO", 41, 42, 19).ZIndex = 8
	for i, n in { "Normal", "Lucky" } do
		local b = Kit.button(
			right,
			n,
			{ 1422 + i * 138, 18, 134, 44 },
			if i == 1 then "Orange" else "Green",
			n .. " Odds",
			17,
			nil,
			true
		)
		b.Face.Words.FontFace = Look.Font
		b:SetAttribute("Odds", n)
		b.Visible = i == 1 or Demo.Odds.Lucky ~= nil
	end
	for i, r in Look.Order do
		local b = Kit.appear(Kit.hit(right, r, { 1571, 76 + (i - 1) * 68, 262, 54 }))
		b:SetAttribute("Press", true)
		b:SetAttribute("Rare", r)
		Kit.frame(b, "Odds", (Look.Rare :: any)[r], 54 / 208)
		local f = box(b, { 0, 0, 262, 54 }, { Name = "Face", ZIndex = 4 })
		say(f, "", 14, 27, 21, nil, "Left").Name = "Now"
		picture(f, "Left", { 230, 15, 24, 24 }, { Name = "Arrow" })
	end
	local each = box(right, { 1236, 76, 322, 100 }, { Name = "Each", Visible = false, ZIndex = 6 })
	Kit.card(each, "Card", "090714", 12, { ImageTransparency = 0.08 })
	Kit.card(each, "Line", "FFFFFF", 12, { ZIndex = 2 })

	-- spinning
	local low = Kit.side(root, "Low", 0.5, 1)
	local luck = Kit.button(low, "Lucky", { 776, 766, 230, 62 }, "Purple", "LUCKY SPIN", 25)
	luck:SetAttribute("Do", "Lucky")
	local more = Kit.button(low, "LuckyMore", { 1018, 766, 66, 62 }, "Magenta", nil, nil, "Plus")
	more:SetAttribute("Do", "BuyLucky")
	luck.Visible, more.Visible = Demo.Odds.Lucky ~= nil, Demo.Odds.Lucky ~= nil
	local go = Kit.button(low, "Spin", { 776, 848, 230, 66 }, "Green", "SPIN", 40)
	go:SetAttribute("Do", "Spin")
	Kit.button(low, "SpinMore", { 1018, 848, 66, 66 }, "Lime", nil, nil, "Plus"):SetAttribute("Open", "Shop/Bundles")
	say(low, "", 930, 936, 22).Name = "Spins"
	local money = box(low, { 830, 956, 200, 44 }, { Name = "Money" })
	picture(money, "Coin", { 22, 4, 36, 36 }, { ImageColor3 = tone("Gold", 1) })
	say(money, Kit.comma(Demo.Player.Coins), 66, 22, 29, nil, "Left").Name = "Now"

	local corner = Kit.side(root, "Back", 0, 1)
	local home = Kit.button(corner, "Return", { 41, 956, 236, 50 }, "Pink", "Return To Lobby", 22)
	home.Face.Words.FontFace = Look.Font
	home:SetAttribute("Close", true)
	local facts = Kit.side(root, "Facts", 1, 1)
	for i, n in { "Pity", "LuckyPity" } do
		say(facts, "", 1833, 838 + i * 34, 22, if i == 1 then nil else "E05CFF", "Right").Name = n
	end
	say(facts, Demo.Luck, 1833, 980, 24, T.Red, "Right").Name = "Luck"
	return g
end
function Screens.Abilities(): any
	return spins("Abilities")
end
function Screens.Styles(): any
	return spins("Styles")
end

-- ---------------------------------------------------------------- play

function Screens.Play(): any
	local high = if Demo.Choose then 640 else 470
	local g, w = window("Play", 896, high, { 1120, high + 120, high + 50 }, "Play", "PLAY")
	local y = 82
	if Demo.Choose then
		heading(w, "CHOOSE YOUR SPORT", 448, 86, 420, { "38D8FF", "FFFFFF" }, 24)
		for i, id in Demo.Order do
			local b = Kit.appear(Kit.tile(w, id, { 26 + (i - 1) * 142, 118, 130, 118 }, "Cyan"))
			b:SetAttribute("Sport", id)
			picture(b.Face, Demo.Sports[id].Ball, { 26, 8, 78, 78 }, { Name = "Picture" })
			say(b, Demo.Sports[id].Name, 65, 101, 18).ZIndex = 8
		end
		y = 260
	end
	for i, m in Demo.Modes do
		local b = Kit.appear(Kit.hit(w, m.Id, { 24 + (i - 1) * 286, y, 276, high - y - 28 }))
		b:SetAttribute("Press", true)
		b:SetAttribute("Mode", m.Id)
		local wide, tall = 276, high - y - 28
		Kit.fade(Kit.card(b, "Card", "FFFFFF", 14), { "0C0B12", tone(m.Color, 0.55) })
		Kit.vanish(Kit.pattern(b, "Dots", 46, 0.8, { ImageColor3 = tone(m.Color, 1) }), { 1, 0.6, 0 })
		Kit.card(b, "Line", m.Color, 14, { ZIndex = 3 })
		local f = box(b, { 0, 0, wide, tall }, { Name = "Face", ZIndex = 4 })
		picture(
			f,
			"Soft",
			{ wide / 2 - 100, tall * 0.4 - 100, 200, 200 },
			{ ImageColor3 = tone(m.Color, 1), ImageTransparency = 0.4, ZIndex = 1 }
		)
		say(f, m.Name, wide / 2, 38, 31)
		Kit.line(f, 38, 64, 200, m.Color)
		Kit.icon(f, m.Icon, { wide / 2 - 62, tall * 0.4 - 56, 124, 124 }, m.Color, { Name = "Picture" })
		say(f, m.Text, wide / 2, tall - 96, 22, nil, nil, 236)
		if m.Level and Demo.Player.Level < m.Level then
			flat(b, { 0, 0, wide, tall }, "050409", 0.4, 14, { Name = "Closed", ZIndex = 6 })
			local c = box(b.Closed, { 0, 0, wide, tall }, { ZIndex = 7 })
			picture(c, "Lock", { wide / 2 - 44, tall / 2 - 66, 88, 88 })
			say(c, "LEVEL " .. m.Level, wide / 2, tall / 2 + 46, 30, T.Gold)
		end
	end
	return g
end

-- ---------------------------------------------------------------- inventory

function Screens.Inventory(): any
	local g, w = window("Inventory", 896, 613, { 1290, 735, 670 }, "Ball", "INVENTORY")
	w.Position = UDim2.new(0.5, 96, 0.5, 10)
	local function tab(name: string, words: string, icon: string, y: number, green: boolean): any
		local b = Kit.appear(Kit.hit(w, name, { -204, y, 212, 50 }, { ZIndex = 0 }))
		b:SetAttribute("Press", true)
		Kit.fade(
			Kit.frame(b, "Tab", "FFFFFF", 50 / 256),
			if green then { "4DE01F", "16A012" } else { "B81FFF", "7A0AE0" }
		)
		local f = box(b, { 0, 0, 212, 50 }, { Name = "Face", ZIndex = 4 })
		if icon == "Ball" then
			ballIcon(f, { 10, 3, 44, 44 }, nil, { Name = "Picture" })
		else
			picture(f, icon, { 10, 3, 44, 44 }, { Name = "Picture" })
		end
		say(f, words, 66, 25, if green then 21 else 25, nil, "Left", nil, "Lean").Name = "Now"
		return b
	end
	tab("Sort", "Sort: Rarity", "Sort", 114, true):SetAttribute("Do", "Sort")
	for i, v in Demo.Groups do
		local b = tab(v[1], string.upper(v[1]), v[2], 114 + i * 54, false)
		b:SetAttribute("Group", v[1])
		Kit.card(b, "Line", "Orange", 9, { Name = "On", Visible = false, ZIndex = 6 })
	end
	Kit.field(w, "Search", { 14, 76, 464, 47 }, "Search for item...", 23, "Search")
	local go = Kit.hit(w, "Find", { 488, 76, 78, 47 })
	go:SetAttribute("Press", true)
	go:SetAttribute("Do", "Find")
	Kit.card(go, "Card", "0C0B10", 9)
	Kit.card(go, "Line", "Orange", 9, { ZIndex = 2 })
	Kit.icon(
		box(go, { 0, 0, 78, 47 }, { Name = "Face", ZIndex = 4 }),
		"Search",
		{ 19, 3, 40, 40 },
		"Orange",
		{ Name = "Picture" }
	)
	local room = box(w, { 14, 136, 552, 462 }, { Name = "Room" })
	Kit.card(room, "Card", "000000", 10, { ImageTransparency = 0.5 })
	Kit.scroll(room, "List", { 0, 6, 548, 450 }, 450, "Orange")
	say(room, "", 276, 220, 26, T.Dim).Name = "Empty"

	local p = box(w, { 578, 76, 305, 522 }, { Name = "Show" })
	Kit.card(p, "Card", "08070C", 10, { ImageTransparency = 0.2 })
	Kit.vanish(Kit.card(p, "Line", "FFFFFF", 10, { ZIndex = 2 }), { 0, 1 })
	local red = box(p, { 6, 426, 293, 90 }, { Name = "Red", ClipsDescendants = true })
	Kit.pattern(red, "Checks", 26, 0.82, { ImageColor3 = tone("Red", 1) })
	Kit.vanish(red.Checks, { 1, 0 })
	say(p, "", 152, 40, 48).Name = "Title"
	picture(p, "Soft", { 22, 54, 260, 260 }, { Name = "Glow", ImageTransparency = 0.3, ZIndex = 2 })
	box(p, { 67, 100, 170, 170 }, { Name = "Room", ZIndex = 4 })
	local card = box(p, { 18, 316, 270, 112 }, { Name = "Rare" })
	Kit.card(card, "Card", "FFFFFF", 12, { Name = "Back" })
	Kit.card(card, "Line", "FFFFFF", 12, { Name = "Line2", ZIndex = 2 })
	picture(card, "Shine", { -26, -24, 48, 48 }, { Name = "Star", ZIndex = 6 }):SetAttribute("Twinkle", 1)
	say(card, "", 22, 2, 24, nil, "Left").Name = "Now"
	say(card, "", 135, 28, 19, nil, nil, 240, "Thin").Name = "Text"
	local b = Kit.button(p, "Use", { 20, 442, 265, 62 }, "Red", "EQUIP", 38, nil, true)
	b:SetAttribute("Do", "Use")
	return g
end

-- One square of the inventory
function Screens.square(parent: any, v: Demo.Thing, x: number, y: number): any
	local color = (Look.Rare :: any)[v.Rare]
	local b = Kit.appear(Kit.tile(parent, v.Id, { x, y, 94, 94 }, color))
	b:SetAttribute("Thing", v.Id)
	Screens.draw(b.Face, v, { 17, 15, 60, 60 })
	local on = say(b, "Equipped", 47, 8, 16, T.Green)
	on.Name, on.ZIndex, on.Visible = "On", 8, false
	picture(b, "Lock", { 60, 58, 32, 32 }, { Name = "Closed", ZIndex = 7, Visible = not v.Has })
	return b
end

-- ---------------------------------------------------------------- shop

function Screens.Shop(): any
	local g, w = window("Shop", 896, 613, { 1270, 735, 670 }, "Ball", "SHOP")
	w.Position = UDim2.new(0.5, 80, 0.5, 10)
	local gems = Kit.hit(w, "Purse", { -168, 128, 176, 60 }, { ZIndex = 0 })
	gems:SetAttribute("Press", true)
	gems:SetAttribute("Shelf", "Gems")
	Kit.card(gems, "Card", "12061C", 8)
	Kit.vanish(Kit.card(gems, "Line", "Magenta", 8, { ZIndex = 2 }), { 0, 1 }, 0)
	local f = box(gems, { 0, 0, 176, 60 }, { Name = "Face", ZIndex = 4 })
	picture(f, "OneGem", { -34, -8, 78, 78 }, { Name = "Picture" })
	title(f, Kit.comma(Demo.Player.Gems), 52, 30, 30, { "FFD8FF", "FF3DF0" }, "Left", "Font").Name = "Now"
	for i, t in Demo.Tabs do
		local b = Kit.appear(Kit.hit(w, t[1], { -154, 142 + i * 57, 166, 48 }, { ZIndex = 0 }))
		b:SetAttribute("Press", true)
		b:SetAttribute("Shelf", t[1])
		Kit.frame(b, "SlantDark", t[2], 48 / 208)
		picture(b, "Zap", { 2, 32, 20, 20 })
		local r = box(b, { 0, 0, 166, 48 }, { Name = "Face", ZIndex = 4 })
		say(r, t[1], 24, 24, 21, nil, "Left", nil, "Lean").TextColor3 = tone(t[2], 1.35)
	end

	local list = Kit.scroll(w, "List", { 30, 66, 850, 534 }, 100)
	local wide, y = 822, 10
	local function head(name: string, words: string, colors: { string })
		local h = heading(list, words, wide / 2, y + 24, 470, colors, 30)
		h.Name = "Head" .. name
		h:SetAttribute("Section", name)
		h:SetAttribute("At", y)
		y += 60
	end
	-- a long card with everything that is in the bundle
	local function bundle(v: any)
		local r = Kit.appear(box(list, { 6, y, wide - 12, 170 }, { Name = v.Id }))
		Kit.fade(Kit.card(r, "Card", "FFFFFF", 14), { "0B0A12", "0B0A12", tone(v.Color, 0.38) })
		for q = 0, 1 do
			local edge = box(r, { 6, 6 + q * 138, wide - 24, 20 }, { ClipsDescendants = true, ZIndex = 2 })
			Kit.pattern(edge, "Checks", 20, 0.9, { ImageColor3 = tone(v.Color, 1), Rotation = 0 })
		end
		Kit.card(r, "Line", v.Color, 14, { ZIndex = 3 })
		if v.Left then
			say(r, v.Left, 18, 24, 21, nil, "Left", nil, "Lean").TextColor3 = tone(v.Color, 1.4)
		end
		local n =
			title(r, v.Name, 118, if v.Left then 62 else 52, fits(v.Name, 208, 27), { "FFFFFF", tone(v.Color, 1.1) })
		n.Rotation = -3
		local b = Kit.price(r, "Buy", { 26, 92, 188, 58 }, v.Money, v.Price, 27)
		b:SetAttribute("Buy", v.Id)
		say(
			r,
			if v.Ends then "" else "LIMITED OFFER",
			if v.Ends then wide - 32 else 408,
			14,
			if v.Ends then 21 else 19,
			nil,
			if v.Ends then "Right" else nil,
			nil,
			"Lean"
		).Name =
			"Small"
		if v.Ends then
			r.Small.TextColor3 = tone("Red", 1.15)
			r.Small:SetAttribute("Ends", v.Ends)
		else
			r.Small.TextColor3 = tone(v.Color, 1.4)
			for _, x in { 316, 482 } do
				picture(r, "Four", { x, 5, 18, 18 }, { ImageColor3 = tone(v.Color, 1.3) })
			end
		end
		for i, h in v.Has do
			local s = Kit.tile(r, "Has" .. i, { 240 + (i - 1) * 137, 27, 122, 122 }, "Magenta")
			s:SetAttribute("Press", nil)
			draw(s.Face, h[1], { 15, 11, 92, 92 })
			local t = title(s, h[2], 116, 112, 23, { "FFE94A", "FFAA1F" }, "Right", "Font")
			t.ZIndex = 8
		end
		y += 180
	end
	head("Bundles", "BUNDLES", { "38D8FF", "2E7BFF" })
	for _, v in Demo.Bundles do
		bundle(v)
	end
	head("Limited", "SEASON BUNDLES", { "FF7AC8", "FF2B6E" })
	for _, v in Demo.Limited do
		bundle(v)
	end
	head("Passes", "PASSES", { "D8FF2E", "35E01A" })
	for _, v in Demo.Passes do
		local r = Kit.appear(box(list, { 6, y, wide - 12, 164 }, { Name = v.Id }))
		Kit.fade(Kit.card(r, "Card", "FFFFFF", 14), { "0B0A12", "3A2606" })
		Kit.card(r, "Line", "Gold", 14, { ZIndex = 3 })
		local art = box(r, { 10, 8, 170, 148 }, { ClipsDescendants = true, ZIndex = 2 })
		picture(art, "Splash", { -6, -16, 182, 182 }, { ImageColor3 = tone("Gold", 1) })
		picture(art, v.Picture, { 16, 4, 138, 138 }, { Name = "Picture" })
		title(r, v.Name, 200, 32, fits(v.Name, 380, 34), { "FFF3B0", "FFB01F" }, "Left", "Fat").Rotation = 0
		say(r, v.Text, 200, 62, 21, nil, "Left", 360, "Thin")
		local b = Kit.price(r, "Buy", { 582, 30, 208, 60 }, "R", v.Price, 30)
		b:SetAttribute("Buy", v.Id)
		local gift = Kit.button(r, "Gift", { 582, 100, 208, 46 }, "Orange", "GIFT", 24, "Gift")
		gift:SetAttribute("Gift", v.Id)
		y += 174
	end
	local function packs(name: string, rows: { { number } }, art: string, money: string, color: string)
		for i, v in rows do
			local r = Kit.appear(Kit.hit(list, name .. i, { 6 + (i - 1) * 204, y, 196, 224 }))
			r:SetAttribute("Press", true)
			r:SetAttribute("Buy", name .. i)
			Kit.fade(Kit.card(r, "Card", "FFFFFF", 14), { "0B0A12", tone(color, 0.4) })
			Kit.vanish(Kit.pattern(r, "Dots", 44, 0.82, { ImageColor3 = tone(color, 1) }), { 1, 0 })
			Kit.card(r, "Line", color, 14, { ZIndex = 3 })
			local face_ = box(r, { 0, 0, 196, 224 }, { Name = "Face", ZIndex = 4 })
			picture(
				face_,
				"Soft",
				{ 8, 6, 180, 180 },
				{ ImageColor3 = tone(color, 1), ImageTransparency = 0.45, ZIndex = 1 }
			)
			local z = 84 + i * 13
			picture(
				face_,
				if i == 1 and name == "Gems" then "OneGem" else art,
				{ 98 - z / 2, 84 - z / 2, z, z },
				{ Name = "Picture" }
			)
			title(face_, Kit.comma(v[1]), 98, 148, 30, { "FFFFFF", tone(color, 1.2) }, nil, "Font")
			local p = Kit.price(face_, "Price", { 22, 168, 152, 44 }, money, v[2], 23)
			p.Active, p.Interactable = false, false
			p:SetAttribute("Press", nil)
		end
		y += 238
	end
	head("Gems", "GEMS", { "FF9AFF", "C03DFF" })
	packs("Gems", Demo.Gems, "Gems", "R", "Magenta")
	head("Coins", "COINS", { "FFE94A", "FF8A1F" })
	packs("Coins", Demo.Coins, "Coins", "G", "Orange")
	head("Codes", "CODES", { "B8A0FF", "7A4DFF" })
	local c = box(list, { 6, y, wide - 12, 190 }, { Name = "Codes" })
	Kit.fade(Kit.card(c, "Card", "FFFFFF", 14), { "0B0A12", "1E1250" })
	Kit.card(c, "Line", "Violet", 14, { ZIndex = 3 })
	say(c, Demo.CodeText, (wide - 12) / 2, 22, 21, T.Dim, nil, 700, "Thin")
	Kit.field(c, "Code", { 60, 100, 440, 60 }, "Type your code", 26)
	Kit.button(c, "Redeem", { 520, 100, 230, 60 }, "Green", "REDEEM", 28):SetAttribute("Do", "Redeem")
	y += 200
	-- the last heading can scroll up to the top as well
	list.CanvasSize = UDim2.fromOffset(0, y + 270)
	return g
end

-- ---------------------------------------------------------------- career

function Screens.Career(): any
	local g, w = window("Career", 896, 613, { 1080, 735, 670 }, "Ball", "CAREER")
	local home = box(w, { 0, 0, 896, 613 }, { Name = "Home" })
	for i, v in
		{
			{ "Stats", "Career\nStats", "Everything you did on the court!", "Orange" },
			{ "Ranked", "Ranked\nMode", "Win points in every match and rank up!", "Red" },
			{ "Profile", "Edit\nProfile", "Show the others who you are!", "Blue" },
		}
	do
		local x, wide, tall = 20 + (i - 1) * 290, 276, 514
		local b = Kit.appear(Kit.hit(home, v[1], { x, 78, wide, tall }))
		b:SetAttribute("Press", true)
		b:SetAttribute("Page", v[1])
		Kit.fade(Kit.card(b, "Card", "FFFFFF", 14), { "0E0D12", tone(v[4], 0.25), tone(v[4], 0.95) })
		local up = Kit.pattern(b, "Dots", 50, 0.8, { ImageColor3 = tone(v[4], 0.8) })
		Kit.vanish(up, { 0, 1, 1, 0.1 }, 75)
		Kit.card(b, "Line", v[4], 14, { ZIndex = 3 })
		local f = box(b, { 0, 0, wide, tall }, { Name = "Face", ZIndex = 4 })
		Kit.line(f, 38, 24, 200, v[4], 3)
		local t = say(f, v[2], wide / 2, 30, 33, nil, nil, 260)
		t.TextYAlignment, t.Size = Enum.TextYAlignment.Center, UDim2.fromOffset(260, 78)
		Kit.line(f, 38, 110, 200, v[4], 3)
		if i == 1 then
			ballIcon(f, { 66, 176, 144, 144 }, "Orange", { Name = "Picture" })
		elseif i == 2 then
			Kit.icon(f, "Podium", { 62, 170, 152, 152 }, "Red", { Name = "Picture" })
		else
			face(f, { 14, 128, 248, 248 }, Demo.Player.UserId).Name = "Picture"
		end
		say(f, v[3], wide / 2, 392, 25, nil, nil, 226)
	end
	local function page(name: string, words: string, colors: { string }): any
		local p = box(w, { 0, 0, 896, 613 }, { Name = "Page" .. name, Visible = false })
		local back = Kit.button(p, "Back", { 26, 78, 136, 46 }, "White", "BACK", 23)
		back:SetAttribute("Page", "Home")
		heading(p, words, 448, 96, 420, colors, 30)
		return p
	end
	-- numbers
	local stats = page("Stats", "CAREER STATS", { "FFE94A", "FF8A1F" })
	for i = 1, 4 do
		local r = Kit.appear(box(stats, { 26 + (i - 1) * 213, 142, 204, 108 }, { Name = "Record" .. i }))
		Kit.fade(Kit.card(r, "Card", "FFFFFF", 12), { "17120C", "4A2606" })
		Kit.card(r, "Line", "Orange", 12, { ZIndex = 2 })
		title(r, Demo.Record[i][2], 102, 42, 38, { "FFFFFF", "FFC928" }, nil, "Font").Name = "Now"
		say(r, Demo.Record[i][1], 102, 82, 20, T.Dim)
	end
	for i = 1, 6 do
		local r = Kit.appear(
			box(stats, { 26 + (i - 1) % 2 * 426, 266 + (i - 1) // 2 * 108, 417, 98 }, { Name = "Stat" .. i })
		)
		Kit.card(r, "Row", "26252E", 12)
		ballIcon(r, { 18, 22, 54, 54 }, "Orange")
		say(r, "", 90, 49, 25, nil, "Left").Name = "What"
		say(r, "", 394, 49, 31, T.Gold, "Right").Name = "Now"
	end
	-- ranks
	local ranked = page("Ranked", "RANKED MODE", { "FF9AA8", "FF2440" })
	local now, after = Demo.Ranks[1], nil :: any
	for i, r in Demo.Ranks do
		if Demo.Player.Points >= r[2] :: number then
			now, after = r, Demo.Ranks[i + 1]
		end
	end
	picture(
		ranked,
		"Soft",
		{ 60, 130, 300, 300 },
		{ ImageColor3 = tone(now[3] :: string, 1), ImageTransparency = 0.4, ZIndex = 1 }
	)
	picture(ranked, "Emblem", { 70, 138, 280, 280 }, { ZIndex = 3 }):SetAttribute("Bob", 1)
	title(ranked, now[1] :: string, 210, 424, 48, { "FFFFFF", now[3] }, nil, "Fat").Name = "Rank"
	say(ranked, Kit.comma(Demo.Player.Points) .. " points", 210, 464, 24).Name = "Points"
	local from = now[2] :: number
	local till = if after then after[2] :: number else from + 1
	Kit.bar(
		ranked,
		"Bar",
		{ 50, 490, 320, 18 },
		now[3] :: string,
		math.clamp((Demo.Player.Points - from) / (till - from), 0, 1)
	)
	say(
		ranked,
		if after then `{Kit.comma(till - Demo.Player.Points)} to {after[1]}` else "The top!",
		210,
		532,
		20,
		T.Dim
	).Name =
		"Next"
	for i, r in Demo.Ranks do
		local b = Kit.appear(box(ranked, { 420, 140 + (#Demo.Ranks - i) * 75, 446, 67 }, { Name = r[1] :: string }))
		local mine = r == now
		Kit.fade(
			Kit.card(b, "Card", "FFFFFF", 12),
			if mine then { tone(r[3] :: string, 0.3), tone(r[3] :: string, 0.6) } else { "201F27", "17161C" }
		)
		if mine then
			Kit.card(b, "Line", r[3] :: string, 12, { ZIndex = 2 })
		end
		Kit.icon(b, "Medal", { 14, 8, 50, 50 }, r[3] :: string)
		say(b, r[1] :: string, 78, 34, 27, nil, "Left", nil, "Lean")
		say(b, Kit.comma(r[2] :: number), 428, 34, 24, if mine then nil else T.Dim, "Right")
	end
	-- profile
	local profile = page("Profile", "EDIT PROFILE", { "9AE8FF", "2E7BFF" })
	local card = box(profile, { 60, 146, 330, 434 }, { Name = "Card" })
	Kit.frame(card, "Glow", "Blue", 0.4, { ImageTransparency = 0.4, ZIndex = 0 })
	Kit.fade(Kit.card(card, "Card", "FFFFFF", 16, { Name = "Back" }), { "3A3A46", "7C7C8E" }, 65)
	Kit.vanish(Kit.pattern(card, "Dots", 56, 0.8, { ImageColor3 = Color3.new(), ZIndex = 2 }), { 1, 0 })
	face(card, { 10, 40, 310, 310 }, Demo.Player.UserId)
	Kit.card(card, "Line", "FFFFFF", 16, { ZIndex = 4 })
	title(card, "#" .. Demo.Player.Number, 306, 44, 52, { "FFFFFF", "C6FF3D" }, "Right", "Fat").Name = "Number"
	local plate = flat(card, { 12, 340, 306, 82 }, "05040A", 0.25, 10, { ZIndex = 5, Name = "Plate" })
	say(plate, Demo.Player.Name, 153, 28, 32).Name = "Name"
	title(plate, "", 153, 60, 23, { "FFFFFF", "FFD21F" }).Name = "Title"
	for i, v in
		{ { "Titles", "Title", "Title" }, { "Cards", "Player card", "Cards" }, { "Number", "Number", "Figure" } }
	do
		local r = Kit.appear(box(profile, { 430, 150 + (i - 1) * 108, 436, 98 }, { Name = v[1] }))
		Kit.card(r, "Row", "26252E", 12)
		Kit.icon(r, v[3], { 14, 21, 56, 56 }, "Blue")
		say(r, v[2], 84, 32, 21, T.Dim, "Left")
		say(r, "", 84, 62, 25, nil, "Left").Name = "Now"
		for q, n in { "Left", "Right" } do
			local b = Kit.hit(r, n, { 304 + (q - 1) * 62, 22, 54, 54 })
			b:SetAttribute("Press", true)
			b:SetAttribute("Turn", v[1])
			b:SetAttribute("By", if q == 1 then -1 else 1)
			Kit.card(b, "Card", "0C0B12", 10)
			Kit.card(b, "Line", "Blue", 10, { ZIndex = 2 })
			picture(box(b, { 0, 0, 54, 54 }, { Name = "Face", ZIndex = 4 }), n, { 9, 9, 36, 36 }, { Name = "Picture" })
		end
	end
	Kit.button(profile, "Save", { 520, 494, 256, 68 }, "Green", "SAVE", 36):SetAttribute("Do", "Save")
	return g
end

-- ---------------------------------------------------------------- clan

function Screens.Clan(): any
	local g, w = window("Clan", 988, 672, { 1370, 770, 710 }, "Ball", "CLAN")
	w.Position = UDim2.new(0.5, 90, 0.5, 10)
	local young = Demo.Player.Level < Demo.ClanLevel
	for i, v in { { "Browse", "Search", "Blue" }, { "Invites", "Mail", "Orange" }, { "Info", "Info", "Gold" } } do
		local b = Kit.appear(Kit.button(w, v[1], { -180, 160 + i * 63, 188, 52 }, v[3], nil, nil, nil))
		b.ZIndex = 0
		b:SetAttribute("Door", v[1])
		picture(b.Face, v[2], { 16, 9, 34, 34 }, { Name = "Sign" })
		say(b.Face, v[1], 58, 26, 23, nil, "Left", nil, "Lean")
		if i == 2 and young then
			picture(b.Face, "Lock", { 142, 12, 28, 28 })
		end
	end
	local create = Kit.appear(Kit.button(w, "Create", { -186, 424, 194, 50 }, "Grey", "CREATE CLAN", 20))
	create.ZIndex = 0
	create:SetAttribute("Do", "Create")

	local a = box(w, { 20, 116, 526, 540 }, { Name = "Find" })
	Kit.fade(Kit.card(a, "Card", "FFFFFF", 12), { "0A0A0F", "0A0A0F", "0E3A4A" })
	heading(w, "FIND A CLAN", 283, 86, 360, { "38D8FF", "2E9BFF" }, 27)
	Kit.field(a, "Search", { 12, 12, 318, 40 }, "Search name or tag", 18, "Search")
	for i, n in { "TOP", "OPEN" } do
		local b = Kit.hit(a, n, { 340 + (i - 1) * 91, 12, 82, 40 })
		b:SetAttribute("Press", true)
		b:SetAttribute("Filter", n)
		Kit.card(b, "Card", "2A1A0C", 8, { Name = "Back" })
		Kit.card(b, "Line", "Orange", 8, { ZIndex = 2 })
		say(box(b, { 0, 0, 82, 40 }, { Name = "Face", ZIndex = 4 }), n, 41, 20, 20, nil, nil, nil, "Lean")
	end
	Kit.scroll(a, "List", { 12, 62, 508, 466 }, 466, "Lime")
	say(a, "", 263, 250, 24, T.Dim).Name = "Empty"

	local c = box(w, { 566, 116, 402, 540 }, { Name = "What" })
	Kit.fade(Kit.card(c, "Card", "FFFFFF", 12), { "0A0A0F", "0A0A0F", "4A3208" })
	heading(w, "WHAT ARE CLANS?", 767, 86, 340, { "FFE94A", "FFA01F" }, 27)
	local about = box(c, { 0, 0, 402, 540 }, { Name = "About" })
	local first = box(about, { 14, 22, 374, 124 }, { Name = "Tag" })
	Kit.card(first, "Card", "FFFFFF", 12, { ImageTransparency = 0.93 })
	local tag = Kit.hit(first, "Sign", { 16, 40, 84, 42 }, { Interactable = false })
	Kit.card(tag, "Card", "0A2A0E", 8)
	Kit.card(tag, "Line", "Green", 8, { ZIndex = 2 })
	say(tag, "[NEKO]", 42, 21, 18)
	say(first, "WEAR YOUR CLAN'S TAG", 114, 36, 20, nil, "Left", nil, "Lean")
	say(
		first,
		"The tag stands next to your name, in the lobby and in matches.",
		114,
		56,
		17,
		T.Dim,
		"Left",
		246,
		"Thin"
	)
	for i, v in Demo.ClanInfo do
		local r = box(about, { 14, 22 + i * 134, 374, 124 }, { Name = "Info" .. i })
		Kit.card(r, "Card", "FFFFFF", 12, { ImageTransparency = 0.93 })
		Kit.icon(r, v[1], { 18, 24, 76, 76 }, if i == 1 then "Blue" else "Gold")
		say(r, string.upper(v[2]), 114, 36, 20, nil, "Left", nil, "Lean")
		say(r, v[3], 114, 56, 17, T.Dim, "Left", 246, "Thin")
	end
	local sticker = box(w, { 806, 104, 178, 44 }, { Name = "Sticker", ZIndex = 8 })
	picture(sticker, "Sticker", { 0, 0, 178, 44 }, { ImageColor3 = tone("Gold", 1) })
	say(sticker, "MORE TO COME", 89, 21, 17, nil, nil, nil, "Lean").Rotation = -2
	local goal = box(about, { 16, 440, 370, 78 }, { Name = "Goal" })
	Kit.card(goal, "Card", "0B0A0F", 10)
	Kit.card(goal, "Line", "Gold", 10, { ZIndex = 2 })
	Kit.icon(goal, if young then "Lock" else "Check", { 12, 16, 46, 46 }, "Gold")
	say(
		goal,
		if young then `REACH <font color="#FFD21F">LEVEL {Demo.ClanLevel}</font>` else "CLANS ARE OPEN",
		68,
		27,
		25,
		nil,
		"Left",
		nil,
		"Lean"
	).RichText =
		true
	Kit.bar(goal, "Bar", { 70, 46, 230, 17 }, "Cyan", math.min(Demo.Player.Level / Demo.ClanLevel, 1))
	say(goal, `LEVEL {Demo.Player.Level} / {Demo.ClanLevel}`, 185, 54, 14, nil, nil, nil, "Lean")

	-- one clan, when it was clicked
	local one = box(c, { 0, 0, 402, 540 }, { Name = "One", Visible = false })
	box(one, { 131, 34, 140, 140 }, { Name = "Room" })
	say(one, "", 201, 206, 36, nil, nil, nil, "Fat").Name = "Name"
	say(one, "", 201, 242, 22, T.Dim).Name = "Tag"
	for i, n in { "Members", "Points", "Door" } do
		local r = box(one, { 24, 268 + (i - 1) * 56, 354, 48 }, { Name = n })
		Kit.card(r, "Row", "26252E", 10)
		say(r, ({ "Members", "Season points", "Door" })[i], 18, 23, 20, T.Dim, "Left")
		say(r, "", 336, 23, 22, nil, "Right").Name = "Now"
	end
	Kit.button(one, "Join", { 101, 448, 200, 62 }, "Green", "JOIN", 34):SetAttribute("Do", "Join")
	return g
end

-- The sign of a clan: an icon on two colors
function Screens.sign(parent: any, clan: any, b: Box): any
	local s = box(parent, b, { Name = "Sign", ZIndex = 3 })
	Kit.fade(Kit.card(s, "Card", "FFFFFF", b[3] * 0.18), { clan[7][1], tone(clan[7][2], 0.55) }, 60)
	Kit.icon(s, clan[6], { b[3] * 0.14, b[4] * 0.14, b[3] * 0.72, b[4] * 0.72 }, clan[7][2])
	Kit.card(s, "Line", "05040A", b[3] * 0.18, { ZIndex = 4 })
	return s
end

function Screens.clan(parent: any, clan: any, place: number, y: number): any
	local r = Kit.appear(Kit.hit(parent, clan[2], { 0, y, 492, 62 }))
	r:SetAttribute("Press", true)
	r:SetAttribute("Clan", clan[2])
	Kit.card(r, "Row", "23242E", 9)
	local f = box(r, { 0, 0, 492, 62 }, { Name = "Face", ZIndex = 4 })
	say(f, tostring(place), 22, 31, 25, ({ "FFD21F", "FFFFFF", "FF9A5C" })[place] or "FFFFFF", nil, nil, "Lean")
	Screens.sign(f, clan, { 40, 8, 46, 46 })
	-- the tag stands right behind the name, however long that is
	local line = box(f, { 96, 6, 300, 30 }, { Name = "Line" })
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}, line)
	local n = say(line, clan[1], 0, 0, 21, nil, "Left", nil, "Lean")
	n.AutomaticSize, n.Size = Enum.AutomaticSize.X, UDim2.fromOffset(0, 30)
	local wide = #clan[2] * 11 + 22
	local tag = box(line, { 0, 0, wide, 21 }, { Name = "Tag", LayoutOrder = 2 })
	Kit.card(tag, "Card", "0B0A0F", 5)
	Kit.card(tag, "Line", clan[7][2], 5, { ZIndex = 2 })
	say(tag, `[{clan[2]}]`, wide / 2, 10, 13, nil, nil, nil, "Lean").TextColor3 = tone(clan[7][2], 1.4)
	picture(f, "People", { 95, 35, 20, 20 }, { ImageColor3 = tone(T.Dim, 1) })
	say(f, clan[3] .. "/24", 119, 45, 15, T.Dim, "Left")
	local color = if clan[4] == "OPEN" then "4DFF7A" elseif clan[4] == "FULL" then "FF7A7A" else "C9C9D8"
	local door = flat(f, { 166, 36, #clan[4] * 9 + 14, 19 }, color, 0.75, 5, { Name = "Door" })
	say(door, clan[4], (#clan[4] * 9 + 14) / 2, 9, 13, color, nil, nil, "Lean").TextColor3 = tone(color, 1.4)
	say(f, Kit.short(clan[5]) .. " pts", 478, 31, 22, nil, "Right", nil, "Lean")
	return r
end

-- ---------------------------------------------------------------- settings

function Screens.Settings(): any
	local g, w = window("Settings", 780, 614, { 1000, 735, 670 }, "Gear", "SETTINGS")
	local list = Kit.scroll(w, "List", { 24, 66, 740, 530 }, 100, "Magenta")
	local y = 4
	for _, v in Demo.Settings do
		if #v == 1 then
			say(list, v[1], 2, y + 20, 28, nil, "Left")
			y += 42
			continue
		end
		local r = Kit.appear(box(list, { 0, y, 722, 72 }, { Name = v[1] }))
		Kit.card(r, "Card", "2B2B30", 11)
		say(r, v[2], 24, 36, 29, nil, "Left")
		if type(v[3]) == "number" then
			local s = Kit.hit(r, "Slider", { 440, 16, 250, 40 })
			s:SetAttribute("Slider", v[1])
			local track = Kit.bar(s, "Bar", { 0, 13, 250, 14 }, "Magenta", v[3])
			Kit.outline(track, "Magenta", 2, 0.4)
			flat(s, { 0, 0, 32, 32 }, "FFFFFF", 0, 16, {
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(v[3], 0, 0.5, 0),
				ZIndex = 6,
			})
		else
			local b = Kit.hit(r, "Switch", { 588, 14, 114, 44 })
			b:SetAttribute("Switch", v[1])
			local color = if v[3] then "7DFF2E" else "FF3A3A"
			local back = flat(b, { 0, 0, 114, 44 }, "0A0A0C", 0, 22, { Name = "Back" })
			Kit.outline(back, color, 3).BorderStrokePosition = Enum.BorderStrokePosition.Inner
			flat(b, { 0, 0, 58, 44 }, color, 0, 22, {
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(if v[3] then 85 else 29, 22),
				ZIndex = 6,
			})
		end
		y += 79
	end
	list.CanvasSize = UDim2.fromOffset(0, y + 4)
	return g
end

Screens.Order = {
	"Lobby",
	"Match",
	"Mvp",
	"Abilities",
	"Styles",
	"Play",
	"Inventory",
	"Shop",
	"Career",
	"Clan",
	"Settings",
}

-- For Studio's command bar: puts all screens into StarterGui, to move and recolor them by hand.
function Screens.edit()
	local StarterGui = game:GetService("StarterGui")
	local old = StarterGui:FindFirstChild("NeonArena")
	if old then
		old:Destroy()
	end
	local holder = Kit.new("ScreenGui", { Name = "NeonArena", ResetOnSpawn = false }, StarterGui)
	for _, name in Screens.Order do
		(Screens :: any)[name]().Parent = holder
	end
end

return Screens
