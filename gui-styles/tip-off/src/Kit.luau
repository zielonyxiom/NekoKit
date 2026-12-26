--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Kit: the building blocks. Every function makes plain Instances and gives them back, so it works in a running
-- game and in Studio's edit mode. Metal plates with two cut corners, light stripes and dots: that is the style.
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

-- The same color, darker below 1, on its way to white above 1
function Kit.tone(color: string, much: number): Color3
	local c = hex(color)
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
		Color = hex(color),
		Thickness = thick,
		Transparency = clear or 0,
	}, i)
end

-- A flat colored area, round is the size of its corners
function Kit.flat(parent: Instance?, b: Box, color: string, clear: number?, round: number?, props: Props?): any
	local f = Kit.box(parent, b, props)
	f.BackgroundColor3, f.BackgroundTransparency = hex(color), clear or 0
	if round then
		new("UICorner", { CornerRadius = UDim.new(0, round) }, f)
	end
	return f
end

-- From above to below, or in another direction
function Kit.fade(i: any, from: Color3, to: Color3, turn: number?): any
	return new("UIGradient", { Color = ColorSequence.new(from, to), Rotation = turn or 90 }, i)
end

-- Many colors from left to right, for everything lucky
function Kit.rainbow(i: any, turn: number?): any
	local keys = {}
	for n, c in Look.Lucky do
		table.insert(keys, ColorSequenceKeypoint.new((n - 1) / (#Look.Lucky - 1), hex(c)))
	end
	return new("UIGradient", { Color = ColorSequence.new(keys), Rotation = turn or 8 }, i)
end

-- Lets something get invisible towards one side
function Kit.vanish(i: any, from: number, to: number, turn: number?): any
	local g = i:FindFirstChildOfClass("UIGradient") or new("UIGradient", { Rotation = turn or 90 }, i)
	g.Transparency = NumberSequence.new(from, to)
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

-- A pattern that repeats: Dots, Stripes, Balls. It lies inside of its parent and is cut off there.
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

local EDGE = { Big = 60, Mid = 36, Low = 24 } -- how much of a corner never stretches

-- A plate that stretches: "Big", "Mid" or "Low" is the size of its cut corners. It fills its parent.
-- kind: Metal, Plate, Line, Fill, Edge. Without uploaded pictures it is a plain frame.
function Kit.plate(parent: Instance, size: string, kind: string, color: string, scale: number?, props: Props?): any
	local m = (EDGE :: any)[size]
	local i = new("ImageLabel", {
		Name = kind,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(m, m, 240 - m, 240 - m),
		SliceScale = (scale or 1) / 1.5,
		ImageColor3 = hex(color),
		ZIndex = 1,
	})
	i:SetAttribute("Slice", (scale or 1) / 1.5) -- Live makes it smaller on small screens
	Images.set(i, size .. kind)
	if not Images.has(size .. kind) then
		if kind == "Line" or kind == "Edge" then
			Kit.outline(i, color, 3)
		else
			i.BackgroundTransparency, i.BackgroundColor3 = 0, hex(color)
		end
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, i)
	end
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end

-- The light that lies on every plate: two slanted stripes, and dots that fade out
local function gloss(parent: any, inset: number, size: number, clear: number, dots: boolean?)
	local clip = Kit.box(parent, { 0, 0, 0, 0 }, {
		Name = "Gloss",
		Position = UDim2.fromOffset(inset, 5),
		Size = UDim2.new(1, -inset * 2, 1, -10),
		ClipsDescendants = true,
		ZIndex = 2,
	})
	if dots then
		Kit.vanish(Kit.pattern(clip, "Dots", 70, clear + 0.02), 0, 1, 115)
	end
	Kit.pattern(clip, "Stripes", size, clear)
end

-- A thing made of metal with this color. size: Big for windows, Mid for buttons, Low for small things
function Kit.metal(parent: Instance?, name: string, b: Box, color: string, size: string, scale: number?): any
	local f = Kit.box(parent, b, { Name = name })
	local body = Kit.plate(f, size, "Metal", if color == Look.Button.Lucky then "FFFFFF" else color, scale)
	body.Name = "Body"
	if color == Look.Button.Lucky then
		Kit.rainbow(body)
	else
		Kit.fade(body, Color3.new(1, 1, 1), Color3.fromRGB(186, 186, 204))
	end
	gloss(f, (({ Big = 33, Mid = 18, Low = 11 }) :: any)[size] * (scale or 1), b[4] * 2.2, 0.86)
	return f
end

-- The dark metal of a window: from above to below, with dots, stripes and a thin bright edge
function Kit.panel(parent: Instance?, name: string, b: Box, look: any?, size: string?, scale: number?): any
	local k = look or Look.Panel
	local s = size or "Big"
	local f = Kit.box(parent, b, { Name = name })
	local body = Kit.plate(f, s, "Plate", "FFFFFF", scale, { Name = "Body" })
	Kit.fade(body, hex(k.Top), hex(k.Low))
	local inset = (({ Big = 33, Mid = 18, Low = 11 }) :: any)[s] * (scale or 1)
	gloss(f, inset, math.max(b[4], 160), 0.955, s == "Big")
	if s ~= "Low" then
		Kit.plate(f, s, "Edge", "8C9CEB", scale, { ImageTransparency = 0.35, ZIndex = 2 })
	end
	return f
end

-- A hole in the metal: a bright rim around something dark
function Kit.well(parent: Instance?, name: string, b: Box, rim: string?, size: string?, scale: number?): any
	local s = size or "Low"
	local f = Kit.box(parent, b, { Name = name })
	Kit.fade(Kit.plate(f, s, "Plate", "FFFFFF", scale, { Name = "Body" }), hex(Look.Well.Top), hex(Look.Well.Low))
	local line = Kit.plate(f, s, "Line", rim or "55629F", scale, { ZIndex = 2 })
	Kit.fade(line, Color3.new(1, 1, 1), Color3.fromRGB(130, 130, 150))
	return f
end

local LOW = 1.2 -- this font is lower than others of the same size

-- Words. x is their left edge, their middle or their right edge, that is what align says. y is their middle.
-- wide: only for words that have to break into lines, then y is the top of the first one.
function Kit.say(
	parent: Instance?,
	text: string,
	x: number,
	y: number,
	size: number,
	color: string?,
	align: string?,
	wide: number?,
	thin: boolean?
): any
	local a = align or "Center"
	local side = if a == "Left" then 0 elseif a == "Right" then 1 else 0.5
	local giant = math.max(size * LOW / 100, 1) -- Roblox stops at TextSize 100, a UIScale does the rest
	local t = new("TextLabel", {
		Name = "Words",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(side, if wide then 0 else 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset((wide or 900) / giant, (if wide then size * 5 else size * 1.5) / giant),
		FontFace = if thin then Look.Thin else Look.Font,
		Text = text,
		TextSize = size * LOW / giant,
		TextColor3 = hex(color or "FFFFFF"),
		TextWrapped = wide ~= nil,
		TextXAlignment = (Enum.TextXAlignment :: any)[a],
		TextYAlignment = if wide then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		ZIndex = 5,
	})
	if wide then
		t.LineHeight = 0.95
	end
	new("UIStroke", { Thickness = math.clamp(size * 0.075, 1.6, 5) / giant, Color = hex(Look.Ink) }, t)
	if giant > 1 then
		t:SetAttribute("Giant", giant) -- Motion comes back to this size
		new("UIScale", { Name = "Touch", Scale = giant }, t)
	end
	t.Parent = parent
	return t
end
local say = Kit.say

-- Big words that are white above and get their color below
function Kit.title(parent: Instance?, text: string, x: number, y: number, size: number, color: string, align: string?)
	local t = say(parent, text, x, y, size, nil, align)
	Kit.fade(t, Color3.new(1, 1, 1), hex(color))
	return t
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

-- A button of metal. What lies on it is in the frame Face, that one goes down when it is pressed.
function Kit.button(
	parent: Instance?,
	name: string,
	b: Box,
	kind: string,
	text: string?,
	size: number?,
	icon: string?
): any
	local hit = Kit.hit(parent, name, b)
	hit:SetAttribute("Press", true)
	local small = b[4] < 62
	local m = Kit.metal(
		hit,
		"Metal",
		{ 0, 0, b[3], b[4] },
		(Look.Button :: any)[kind] or kind,
		if small then "Low" else "Mid",
		if small then math.clamp(b[4] / 46, 0.7, 1.15) else math.clamp(b[4] / 76, 0.8, 1.1)
	)
	m.Size = UDim2.fromScale(1, 1)
	local face = Kit.box(hit, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 4 })
	local s = size or b[4] * 0.5
	if text and icon then -- the picture stands before the words, both together in the middle
		local row = Kit.box(face, { 0, 0, 0, 0 }, { Name = "Row", Size = UDim2.fromScale(1, 1) })
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, s * 0.14),
		}, row)
		Kit.picture(row, icon, { 0, 0, s * 1.15, s * 1.15 }, { Name = "Picture", LayoutOrder = 1 })
		local t = say(row, text, 0, 0, s)
		t.LayoutOrder, t.AutomaticSize, t.Size = 2, Enum.AutomaticSize.X, UDim2.fromOffset(0, s * 1.5)
	elseif text then
		say(face, text, b[3] / 2, b[4] / 2 - 1, s)
	elseif icon then
		local z = math.min(b[3], b[4]) * 0.72
		Kit.picture(face, icon, { (b[3] - z) / 2, (b[4] - z) / 2, z, z }, { Name = "Picture" })
	end
	return hit
end

-- Another color for a button that is already there
function Kit.paint(hit: any, kind: string)
	local body = hit.Metal.Body
	body.ImageColor3 = hex((Look.Button :: any)[kind] or kind)
	if not Images.has("LowMetal") then
		body.BackgroundColor3 = body.ImageColor3
	end
end

-- One of several things of which only one is picked. It has its color then, and is dark when not.
function Kit.tab(
	parent: Instance?,
	set: string,
	value: string,
	b: Box,
	text: string?,
	size: number?,
	on: boolean,
	color: string?,
	icon: string?
): any
	local hit = Kit.button(parent, value, b, if on then color or "Gold" else "Dark", text, size, icon)
	hit:SetAttribute("Choice", set)
	hit:SetAttribute("Value", value)
	hit:SetAttribute("Color", color or "Gold")
	hit:SetAttribute("On", on or nil)
	return hit
end

-- What something costs: "R" for Robux with its sign, "S" for stars with a star
function Kit.price(parent: Instance?, name: string, b: Box, money: string, amount: number, size: number?): any
	local n = Kit.comma(amount)
	if money == "R" then
		return Kit.button(parent, name, b, "Green", "\u{E002} " .. n, size)
	end
	local hit = Kit.button(parent, name, b, "Gold", n, size, "Star")
	hit.Face.Row.Picture.ImageColor3 = hex("FFE98A")
	return hit
end

function Kit.comma(n: number): string
	local s, count = tostring(math.round(n)), 1
	while count > 0 do
		s, count = string.gsub(s, "^(%-?%d+)(%d%d%d)", "%1,%2")
	end
	return s
end

-- A bar in a hole. part: 0 to 1
function Kit.bar(parent: Instance?, name: string, b: Box, color: string, part: number): any
	local w = Kit.flat(parent, b, "070A20", 0.15, b[4] / 2, { Name = name })
	Kit.outline(w, Look.Ink, 2)
	local full = Kit.flat(w, { 0, 0, 0, 0 }, "FFFFFF", 0, b[4] / 2, { Name = "Full", ZIndex = 2 })
	full.Size = UDim2.fromScale(part, 1)
	Kit.fade(full, tone(color, 1.35), tone(color, 0.78))
	return w
end

-- A thing on a dark tile with the color of how rare it is. Everything in lists looks like this.
function Kit.tile(parent: Instance?, name: string, b: Box, rare: string, picture: string?, words: string?): any
	local color = (Look.Rare :: any)[rare] or rare
	local hit = Kit.hit(parent, name, b)
	hit:SetAttribute("Press", true)
	Kit.fade(Kit.plate(hit, "Mid", "Plate", "FFFFFF", 0.9, { Name = "Body" }), tone(color, 0.5), hex(Look.Tile.Low))
	local clip = Kit.box(hit, { 5, 5, b[3] - 10, b[4] - 10 }, { Name = "Glow", ClipsDescendants = true })
	Kit.pattern(clip, "Dots", 52, 0.93)
	Kit.picture(clip, "Soft", { -b[3] * 0.1, -b[4] * 0.2, b[3] * 1.2, b[4] * 1.2 }, {
		ImageColor3 = hex(color),
		ImageTransparency = 0.45,
	})
	Kit.plate(hit, "Mid", "Line", color, 0.9, { ZIndex = 4 })
	local face = Kit.box(hit, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 5 })
	if picture then
		local z = math.min(b[3], b[4] - (if words then b[4] * 0.16 else 0)) * 0.9
		Kit.picture(face, picture, { (b[3] - z) / 2, if words then b[4] * 0.02 else (b[4] - z) / 2, z, z }, {
			Name = "Picture",
		})
	end
	if words then
		say(face, words, b[3] / 2, b[4] - b[4] * 0.13, math.min(b[4] * 0.15, 30))
	end
	return hit
end

-- Red sign with a mark: something new is behind this button
function Kit.dot(parent: Instance?, x: number, y: number, size: number?): any
	local s = size or 44
	local d = Kit.picture(parent, "Badge", { x, y, s, s }, {
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = hex("FF3B52"),
		ZIndex = 9,
	})
	say(d, "!", s / 2, s / 2 - 1, s * 0.72)
	d:SetAttribute("Pulse", true)
	return d
end

-- Something to type in
function Kit.field(parent: Instance?, name: string, b: Box, hint: string, size: number, icon: string?): any
	local w = Kit.well(parent, name, b, nil, if b[4] > 90 then "Mid" else "Low")
	local x = if icon then b[4] + 4 else 18
	if icon then
		Kit.picture(w, icon, { b[4] * 0.18, b[4] * 0.16, b[4] * 0.68, b[4] * 0.68 })
	end
	new("TextBox", {
		Name = "Input",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x - 14, 1, 0),
		FontFace = Look.Thin,
		Text = "",
		TextSize = size * LOW,
		TextColor3 = Color3.new(1, 1, 1),
		PlaceholderText = hint,
		PlaceholderColor3 = hex("7F8CCB"),
		TextXAlignment = if icon then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		ZIndex = 5,
	}, w)
	return w
end

-- The red six-sided button with the cross
function Kit.close(parent: Instance?, x: number, y: number, size: number): any
	local h = Kit.hit(parent, "Close", { x - size / 2, y - size / 2, size, size }, { ZIndex = 12 })
	h:SetAttribute("Press", true)
	h:SetAttribute("Close", true)
	Kit.picture(h, "Hex", { 0, 0, size, size }, { Name = "Body", ImageColor3 = hex("FF5068"), ZIndex = 1 })
	local face = Kit.box(h, { 0, 0, size, size }, { Name = "Face", ZIndex = 4 })
	Kit.picture(face, "Cross", { size * 0.24, size * 0.24, size * 0.52, size * 0.52 }, { Name = "Picture" })
	return h
end

-- long: how much there is to scroll
function Kit.scroll(parent: Instance?, name: string, b: Box, long: number, bar: number?): any
	return new("ScrollingFrame", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = UDim2.fromOffset(0, long),
		ScrollBarThickness = bar or 10,
		ScrollBarImageColor3 = hex("8C9CEB"),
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
