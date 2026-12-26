--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Kit: the building blocks. Every function makes plain Instances and gives them back, so it works in a running
-- game and in Studio's edit mode. Black frames with a line of light, dots and slanted sides: that is the style.
local Images = require(script.Parent.Images)
local Look = require(script.Parent.Look)

local Kit = {}

type Props = { [string]: any }
export type Box = { number } -- x, y, wide, high

local hex = Color3.fromHex

function Kit.new(class: string, props: Props, parent: Instance?): any
	local i = Instance.new(class :: any) :: any
	if i:IsA("GuiObject") then
		i.BorderSizePixel = 0
		i.BackgroundColor3 = Color3.new(1, 1, 1)
	end
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local new = Kit.new

-- A name of Look.Neon or a color like "FF00AA"
function Kit.color(name: string): string
	return (Look.Neon :: any)[name] or name
end

-- The same color, darker below 1, on its way to white above 1
function Kit.tone(color: string, much: number): Color3
	local c = hex(Kit.color(color))
	return if much > 1 then c:Lerp(Color3.new(1, 1, 1), much - 1) else Color3.new(c.R * much, c.G * much, c.B * much)
end
local tone = Kit.tone

function Kit.box(parent: Instance?, b: Box, props: Props?): any
	local p: Props =
		{ Position = UDim2.fromOffset(b[1], b[2]), Size = UDim2.fromOffset(b[3], b[4]), BackgroundTransparency = 1 }
	for k, v in props or {} do
		p[k] = v
	end
	return new("Frame", p, parent)
end

-- A line around something that is not words
function Kit.outline(i: any, color: string, thick: number, clear: number?): any
	return new("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = tone(color, 1),
		Thickness = thick,
		Transparency = clear or 0,
	}, i)
end

-- A flat colored area, round is the size of its corners
function Kit.flat(parent: Instance?, b: Box, color: string, clear: number?, round: number?, props: Props?): any
	local f = Kit.box(parent, b, props)
	f.BackgroundColor3, f.BackgroundTransparency = tone(color, 1), clear or 0
	if round then
		new("UICorner", { CornerRadius = UDim.new(0, round) }, f)
	end
	return f
end

-- Two or more colors, from above to below or in another direction
function Kit.fade(i: any, colors: { any }, turn: number?): any
	local keys = {}
	for n, c in colors do
		local color = if type(c) == "string" then tone(c, 1) else c
		table.insert(keys, ColorSequenceKeypoint.new((n - 1) / math.max(#colors - 1, 1), color))
	end
	if #keys == 1 then
		table.insert(keys, ColorSequenceKeypoint.new(1, keys[1].Value))
	end
	local g = i:FindFirstChildOfClass("UIGradient") or new("UIGradient", {}, i)
	g.Color, g.Rotation = ColorSequence.new(keys), turn or 90
	return g
end

-- Lets something get invisible towards one side, or towards both when three numbers are given
function Kit.vanish(i: any, steps: { number }, turn: number?): any
	local g = i:FindFirstChildOfClass("UIGradient") or new("UIGradient", { Rotation = turn or 90 }, i)
	local keys = {}
	for n, v in steps do
		table.insert(keys, NumberSequenceKeypoint.new((n - 1) / (#steps - 1), v))
	end
	g.Transparency = NumberSequence.new(keys)
	return g
end

function Kit.picture(parent: Instance?, name: string, b: Box, props: Props?): any
	local i = new("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		ZIndex = 3,
	})
	Images.set(i, name)
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end

-- An icon of light, in the two colors of Look.Icon
function Kit.icon(parent: Instance?, name: string, b: Box, color: string, props: Props?): any
	local i = Kit.picture(parent, name, b, props)
	Kit.fade(i, (Look.Icon :: any)[color] or { tone(color, 1.2), tone(color, 0.9) })
	return i
end

-- A pattern that repeats: Dots, Net, Checks. It fills its parent.
function Kit.pattern(parent: Instance?, name: string, size: number, clear: number, props: Props?): any
	local p: Props = {
		Position = UDim2.new(),
		Size = UDim2.fromScale(1, 1),
		ImageTransparency = clear,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(size, size),
		ZIndex = 1,
	}
	for k, v in props or {} do
		p[k] = v
	end
	return Kit.picture(parent, name, { 0, 0, 0, 0 }, p)
end

-- These frames have light around them, so their picture is bigger than the thing itself
local GLOWS = { Tile = true, Glow = true, Slant = true, SlantDark = true, Window = true, Odds = true, SlantLine = true }
-- how much of each side never stretches: nearly half where there are dots or slanted sides, less for plain ones
local SIDES = { Card = 48, Line = 48, Edge = 48, Row = 52, Key = 60 }
local ROUND = { Card = 40, Line = 36, Edge = 37, Row = 40, Tab = 46, Key = 34, Pill = 128, PillLine = 119 }

-- A frame that stretches and fills its parent. scale: how big its corners are, 0.5 is right for a window.
function Kit.frame(parent: Instance, kind: string, color: string, scale: number, props: Props?): any
	local m = if (GLOWS :: any)[kind] then 24 * scale else 0
	local side = (SIDES :: any)[kind] or 126
	local i = new("ImageLabel", {
		Name = kind,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-m, -m),
		Size = UDim2.new(1, m * 2, 1, m * 2),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(side, side, 256 - side, 256 - side),
		SliceScale = scale,
		ImageColor3 = tone(color, 1),
		ZIndex = 1,
	})
	i:SetAttribute("Slice", scale) -- Live makes it smaller on small screens
	Images.set(i, kind)
	if not Images.has(kind) then
		if string.find(kind, "Line") or kind == "Edge" then
			Kit.outline(i, color, 3)
		else
			i.BackgroundTransparency, i.BackgroundColor3 = 0, tone(color, if m > 0 then 0.3 else 1)
		end
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, i)
	end
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local frame = Kit.frame

-- A plain card with round corners. round is their size.
function Kit.card(parent: Instance, kind: string, color: string, round: number, props: Props?): any
	return frame(parent, kind, color, round / (ROUND :: any)[kind], props)
end

-- Words. x is their left edge, their middle or their right edge, that is what align says. y is their middle.
-- wide: only for words that have to break into lines, then y is the top of the first one.
-- font: Font, Thin, Lean or Fat of Look
function Kit.say(
	parent: Instance?,
	text: string,
	x: number,
	y: number,
	size: number,
	color: string?,
	align: string?,
	wide: number?,
	font: string?
): any
	local a = align or "Center"
	local side = if a == "Left" then 0 elseif a == "Right" then 1 else 0.5
	local t = new("TextLabel", {
		Name = "Words",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(side, if wide then 0 else 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(wide or 900, if wide then size * 5 else size * 1.5),
		FontFace = (Look :: any)[font or "Font"],
		Text = text,
		TextSize = math.min(size, 100), -- Roblox stops at 100
		TextColor3 = tone(color or "FFFFFF", 1),
		TextWrapped = wide ~= nil,
		TextXAlignment = (Enum.TextXAlignment :: any)[a],
		TextYAlignment = if wide then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		ZIndex = 5,
	})
	new("UIStroke", {
		Thickness = math.clamp(size * 0.085, 1.4, 5),
		Color = hex(Look.Ink),
	}, t)
	t.Parent = parent
	return t
end
local say = Kit.say

-- Big words in two colors
function Kit.title(
	parent: Instance?,
	text: string,
	x: number,
	y: number,
	size: number,
	colors: { any },
	align: string?,
	font: string?
): any
	local t = say(parent, text, x, y, size, nil, align, nil, font or "Lean")
	Kit.fade(t, colors)
	return t
end

-- A line that gets invisible at both ends
function Kit.line(parent: Instance?, x: number, y: number, wide: number, color: string, thick: number?): any
	local l = Kit.flat(parent, { x, y, wide, thick or 2 }, color, 0, nil, { Name = "Line", ZIndex = 3 })
	Kit.vanish(l, { 1, 0, 1 }, 0)
	return l
end

-- Something to click. Its middle is its anchor, so it grows and shrinks around itself.
function Kit.hit(parent: Instance?, name: string, b: Box, props: Props?): any
	local h = new("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(b[1] + b[3] / 2, b[2] + b[4] / 2),
		Size = UDim2.fromOffset(b[3], b[4]),
	})
	for k, v in props or {} do
		h[k] = v
	end
	h.Parent = parent
	return h
end

-- Words and a picture next to each other, both together in the middle
local function row(face: any, text: string, size: number, icon: string, color: string?, font: string?, after: boolean?)
	local r = Kit.box(face, { 0, 0, 0, 0 }, { Name = "Row", Size = UDim2.fromScale(1, 1) })
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, size * 0.25),
	}, r)
	Kit.picture(r, icon, { 0, 0, size * 1.35, size * 1.35 }, { Name = "Picture", LayoutOrder = if after then 3 else 1 })
	local t = say(r, text, 0, 0, size, color, nil, nil, font)
	t.LayoutOrder, t.AutomaticSize, t.Size = 2, Enum.AutomaticSize.X, UDim2.fromOffset(0, size * 1.5)
end

-- The slanted button. kind: a name of Look.Button is full of color. A color of Look.Neon is black with a line of light.
-- What lies on it is in the frame Face, that one goes down when it is pressed.
function Kit.button(
	parent: Instance?,
	name: string,
	b: Box,
	kind: string,
	text: string?,
	size: number?,
	icon: string?,
	dark: boolean?
): any
	local hit = Kit.hit(parent, name, b)
	hit:SetAttribute("Press", true)
	local full = (Look.Button :: any)[kind]
	if full and not dark then
		local body = frame(hit, "Slant", "FFFFFF", b[4] / 208)
		Kit.fade(body, full)
	else
		frame(hit, "SlantDark", kind, b[4] / 208)
	end
	hit:SetAttribute("Kind", kind)
	Kit.picture(hit, "Zap", { b[4] * -0.02, b[4] * 0.7, b[4] * 0.42, b[4] * 0.32 }, { ZIndex = 3 })
	local face = Kit.box(hit, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 4 })
	local s = size or b[4] * 0.46
	if text and icon then
		row(face, text, s, icon)
	elseif text then
		say(face, text, b[3] / 2, b[4] / 2, s, nil, nil, nil, "Lean")
	elseif icon then
		local z = math.min(b[3], b[4]) * 0.62
		Kit.icon(face, icon, { (b[3] - z) / 2, (b[4] - z) / 2, z, z }, kind, { Name = "Picture" })
	end
	return hit
end

-- What something costs: "R" Robux, "G" gems, "C" coins
function Kit.price(parent: Instance?, name: string, b: Box, money: string, amount: number, size: number?): any
	local n = Kit.comma(amount)
	local s = size or b[4] * 0.46
	if money == "R" then
		local hit = Kit.button(parent, name, b, "Green")
		say(hit.Face, "\u{E002} " .. n, b[3] / 2, b[4] / 2, s)
		return hit
	end
	local hit = Kit.button(parent, name, b, if money == "G" then "Purple" else "Gold")
	row(hit.Face, n, s, if money == "G" then "OneGem" else "Coin", nil, nil, true)
	if money == "C" then
		hit.Face.Row.Picture.ImageColor3 = tone("Gold", 1)
	end
	return hit
end

-- A black tile with a line of light and dots at the bottom. picture: colored icon, or a real picture when plain.
function Kit.tile(parent: Instance?, name: string, b: Box, color: string, icon: string?, plain: boolean?): any
	local hit = Kit.hit(parent, name, b)
	hit:SetAttribute("Press", true)
	frame(hit, "Tile", color, b[4] / 208, { Name = "Body" })
	local face = Kit.box(hit, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 4 })
	if icon then
		local z = math.min(b[3], b[4]) * (if plain then 0.86 else 0.68)
		local at: Box = { (b[3] - z) / 2, (b[4] - z) / 2, z, z }
		if plain then
			Kit.picture(face, icon, at, { Name = "Picture" })
		else
			Kit.icon(face, icon, at, color, { Name = "Picture" })
		end
	end
	return hit
end

function Kit.comma(n: number): string
	local s, count = tostring(math.round(n)), 1
	while count > 0 do
		s, count = string.gsub(s, "^(%-?%d+)(%d%d%d)", "%1,%2")
	end
	return s
end

-- 12,400 is 12.4K, 3,204,000 is 3.2M
function Kit.short(n: number): string
	for _, k in { { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } } :: { { any } } do
		if n >= k[1] then
			return (string.gsub(string.format("%.1f", math.floor(n / k[1] * 10) / 10), "%.0$", "")) .. k[2]
		end
	end
	return tostring(math.round(n))
end

-- A thin bar. part: 0 to 1
function Kit.bar(parent: Instance?, name: string, b: Box, color: string, part: number): any
	local w = Kit.flat(parent, b, "05060C", 0.25, b[4] / 2, { Name = name, ZIndex = 3 })
	local full = Kit.flat(w, { 0, 0, 0, 0 }, "FFFFFF", 0, b[4] / 2, { Name = "Full", ZIndex = 2 })
	full.Size = UDim2.fromScale(part, 1)
	Kit.fade(full, { tone(color, 1.35), tone(color, 0.85) })
	return w
end

-- A key of the keyboard, or the mouse with its left button
function Kit.key(parent: Instance?, key: string, x: number, y: number, size: number): any
	if key == "M1" then
		return Kit.picture(
			parent,
			"Click",
			{ x, y - size * 0.12, size * 1.2, size * 1.2 },
			{ Name = "Key", ZIndex = 8 }
		)
	end
	local wide = math.max(size, #key * size * 0.36 + size * 0.5)
	local k = Kit.box(parent, { x, y, wide, size }, { Name = "Key", ZIndex = 8 })
	Kit.card(k, "Key", "FFFFFF", size * 0.16)
	local t = say(k, key, wide / 2, size * 0.46, size * (if #key > 1 then 0.42 else 0.56), "1B1A22")
	t.UIStroke.Transparency = 1
	return k
end

-- A black circle with a mark: something new is behind this button
function Kit.dot(parent: Instance?, x: number, y: number, size: number?): any
	local s = size or 44
	local d = Kit.picture(parent, "Badge", { x, y, s, s }, {
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = tone("Red", 1),
		ZIndex = 9,
	})
	d:SetAttribute("Pulse", true)
	return d
end

-- Something to type in
function Kit.field(parent: Instance?, name: string, b: Box, hint: string, size: number, icon: string?): any
	local w = Kit.box(parent, b, { Name = name })
	Kit.card(w, "Card", "24232B", 10)
	Kit.card(w, "Line", "3E3D4A", 10, { ZIndex = 2 })
	local x = if icon then b[4] + 2 else 18
	if icon then
		Kit.picture(w, icon, { b[4] * 0.24, b[4] * 0.2, b[4] * 0.6, b[4] * 0.6 }, { ImageColor3 = tone("Grey", 1) })
	end
	new("TextBox", {
		Name = "Input",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x - 14, 1, 0),
		FontFace = Look.Thin,
		Text = "",
		TextSize = size,
		TextColor3 = Color3.new(1, 1, 1),
		PlaceholderText = hint,
		PlaceholderColor3 = hex("85859A"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		ZIndex = 5,
	}, w)
	return w
end

-- The red button with the cross
function Kit.close(parent: Instance?, b: Box): any
	local h = Kit.hit(parent, "Close", b, { ZIndex = 12 })
	h:SetAttribute("Press", true)
	h:SetAttribute("Close", true)
	Kit.fade(Kit.card(h, "Card", "FFFFFF", 9), { "FF2B48", "C4001E" })
	local face = Kit.box(h, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 4 })
	local s = b[4] * 0.86
	Kit.picture(face, "X", { (b[3] - s) / 2, (b[4] - s) / 2, s, s }, { Name = "Picture", ImageColor3 = hex("FFFFFF") })
	return h
end

-- long: how much there is to scroll
function Kit.scroll(parent: Instance?, name: string, b: Box, long: number, color: string?): any
	return new("ScrollingFrame", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = UDim2.fromOffset(0, long),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = tone(color or "Magenta", 1),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		ZIndex = 3,
	}, parent)
end

-- A corner or a side of the screen. What you put in keeps its place there on every screen size, and you still
-- write the numbers of the design, which is 1861 wide and 1048 high. x and y: 0 left or top, 0.5 middle, 1 right.
function Kit.side(parent: Instance, name: string, x: number, y: number, z: number?): any
	local side = Kit.box(parent, { 0, 0, 0, 0 }, {
		Name = name,
		Position = UDim2.new(x, -x * 1861, y, -y * 1048),
		ZIndex = z or 2,
	})
	side:SetAttribute("Side", x)
	new("UIPadding", { Name = "Notch" }, side) -- Live moves it out of the notch of a phone
	return side
end

-- Live lets these pop in one after the other when their window opens. They grow from their middle.
function Kit.appear(i: any): any
	i:SetAttribute("Appear", true)
	if i.AnchorPoint == Vector2.zero then
		i.AnchorPoint = Vector2.new(0.5, 0.5)
		i.Position += UDim2.fromOffset(i.Size.X.Offset / 2, i.Size.Y.Offset / 2)
	end
	return i
end

return Kit
