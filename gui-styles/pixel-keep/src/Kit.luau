--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Kit: the building blocks. Every function makes plain Instances and gives them back, so it works in a running
-- game and in Studio's edit mode. Nothing is round here: a corner is one missing pixel, and one pixel is 4 wide.
local Images = require(script.Parent.Images)
local Look = require(script.Parent.Look)

local Kit = {}

type Props = { [string]: any }
export type Box = { number } -- x, y, wide, high

local PX = 4 -- one pixel of the frames
Kit.Pixel = PX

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

-- The same color, darker below 1, brighter above
function Kit.tone(hex: string, much: number): Color3
	local c = Color3.fromHex(hex)
	return Color3.new(math.min(c.R * much, 1), math.min(c.G * much, 1), math.min(c.B * much, 1))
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

-- One flat piece of a frame: left, top, right, bottom are how far it stays away from the edges.
-- A number below 1 for wide or high is not possible, so side says which edge a thin piece sticks to.
local function piece(parent: Instance, name: string, color: Color3, l: number, t: number, r: number, b: number): any
	return new("Frame", {
		Name = name,
		BackgroundColor3 = color,
		Position = UDim2.fromOffset(l, t),
		Size = UDim2.new(1, -l - r, 1, -t - b),
	}, parent)
end

local function strip(parent: Instance, name: string, color: Color3, side: string, thick: number, off: number): any
	local flat = side == "Top" or side == "Bottom"
	local far = side == "Bottom" or side == "Right"
	return new("Frame", {
		Name = name,
		BackgroundColor3 = color,
		AnchorPoint = Vector2.new(if far and not flat then 1 else 0, if far and flat then 1 else 0),
		Position = if flat
			then UDim2.new(0, 0, if far then 1 else 0, if far then -off else off)
			else UDim2.new(if far then 1 else 0, if far then -off else off, 0, 0),
		Size = if flat then UDim2.new(1, 0, 0, thick) else UDim2.new(0, thick, 1, 0),
	}, parent)
end

-- The dark outline with its four missing corner pixels
local function outline(parent: Instance, color: Color3)
	piece(parent, "Ink", color, 0, PX, 0, PX).ZIndex = 0
	piece(parent, "Ink", color, PX, 0, PX, 0).ZIndex = 0
end

-- A raised thing with a foot, made from one color. foot: how high the dark part at the bottom is.
function Kit.raise(parent: Instance, hex: string, foot: number): any
	outline(parent, tone(hex, 0.09))
	local body = piece(parent, "Body", tone(hex, 1), PX, PX, PX, PX)
	body:SetAttribute("Hex", hex)
	strip(body, "Left", tone(hex, 1.11), "Left", PX, 0)
	strip(body, "Right", tone(hex, 0.82), "Right", PX, 0)
	strip(body, "Top", tone(hex, 1.19), "Top", 5, 0)
	if foot > 0 then
		strip(body, "Foot", tone(hex, 0.646), "Bottom", foot, 0)
		strip(body, "Sole", tone(hex, 0.42), "Bottom", 5, 0)
	end
	return body
end

-- A quiet panel that holds other things
function Kit.panel(parent: Instance?, name: string, b: Box, look: any?): any
	local k = look or Look.Panel
	local p = Kit.box(parent, b, { Name = name })
	outline(p, Color3.fromHex(Look.Ink))
	local body = piece(p, "Body", Color3.fromHex(k.Body), PX, PX, PX, PX)
	strip(body, "Low", Color3.fromHex(k.Shade), "Bottom", 9, 0)
	strip(body, "Right", Color3.fromHex(k.Dark), "Right", 5, 0)
	strip(body, "Bottom", Color3.fromHex(k.Dark), "Bottom", 5, 0)
	strip(body, "Left", Color3.fromHex(k.Light), "Left", 5, 0).Size = UDim2.new(0, 5, 1, -5)
	strip(body, "Top", Color3.fromHex(k.Light), "Top", 5, 0)
	return p
end

-- A hole: dark above, light below. Numbers, bars and pictures lie in it.
function Kit.well(parent: Instance?, name: string, b: Box, hex: string?): any
	local w = Kit.box(parent, b, { Name = name })
	outline(w, Color3.fromHex(Look.Ink))
	local body = piece(w, "Body", Color3.fromHex(hex or Look.Well.Body), PX, PX, PX, PX)
	strip(body, "Right", Color3.fromHex(Look.Well.Light), "Right", 3, 0)
	strip(body, "Bottom", Color3.fromHex(Look.Well.Light), "Bottom", 3, 0)
	strip(body, "Top", Color3.fromHex(Look.Well.Shade), "Top", 3, 0)
	return w
end

-- The golden frame of every window, with a small stud in each corner
function Kit.frame(parent: Instance?, name: string, b: Box, studs: boolean?): any
	local k = Look.Frame
	local f = Kit.box(parent, b, { Name = name })
	local ink = Color3.fromHex(Look.Ink)
	outline(f, ink)
	piece(f, "Dark", Color3.fromHex(k.Dark), PX, PX, PX, PX)
	piece(f, "Light", Color3.fromHex(k.Light), PX, PX, PX * 2, PX * 2)
	piece(f, "Gold", Color3.fromHex(k.Gold), PX * 2, PX * 2, PX * 2, PX * 2)
	piece(f, "Line", ink, PX * 3, PX * 3, PX * 3, PX * 3)
	local body = piece(f, "Body", Color3.fromHex(k.Body), PX * 4, PX * 4, PX * 4, PX * 4)
	strip(body, "Bottom", Color3.fromHex(k.Shade), "Bottom", PX, 0)
	strip(body, "Right", Color3.fromHex(k.Shade), "Right", PX, 0)
	strip(body, "Left", Color3.fromHex(k.Shine), "Left", PX, 0)
	strip(body, "Top", Color3.fromHex(k.Shine), "Top", PX, 0)
	if studs then
		for _, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
			local s = new("Frame", {
				Name = "Stud",
				BackgroundColor3 = Color3.fromHex(k.Gold),
				AnchorPoint = Vector2.new(at[1], at[2]),
				Position = UDim2.new(at[1], if at[1] == 0 then 8 else -8, at[2], if at[2] == 0 then 8 else -8),
				Size = UDim2.fromOffset(9, 9),
			}, body)
			piece(s, "Light", Color3.fromHex(k.Light), 0, 0, 5, 5)
			piece(s, "Dark", Color3.fromHex(k.Dark), 5, 5, 0, 0)
		end
	end
	return f
end

function Kit.picture(parent: Instance?, name: string, b: Box, props: Props?, mirror: boolean?): any
	local i = new("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		ZIndex = 3,
	})
	Images.set(i, name, mirror)
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end

-- Words. x is their left edge, their middle or their right edge, that is what align says. y is their middle.
-- wide: only for words that have to break into lines, then y is the top of the first one.
function Kit.say(
	parent: Instance?,
	text: string,
	x: number,
	y: number,
	size: number,
	hex: string?,
	align: string?,
	wide: number?
): any
	local a = align or "Center"
	local side = if a == "Left" then 0 elseif a == "Right" then 1 else 0.5
	local t = new("TextLabel", {
		Name = "Words",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(side, if wide then 0 else 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(wide or 900, if wide then size * 4 else size * 1.6),
		FontFace = Look.Font,
		Text = text,
		TextSize = size,
		TextColor3 = Color3.fromHex(hex or "FFFFFF"),
		TextWrapped = wide ~= nil,
		TextXAlignment = (Enum.TextXAlignment :: any)[a],
		TextYAlignment = if wide then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		ZIndex = 5,
	})
	if wide then
		t.LineHeight = 1.75
	end
	new("UIStroke", {
		Thickness = math.clamp(size * 0.19, 1.8, 4),
		Color = Color3.fromHex(Look.Ink),
		LineJoinMode = Enum.LineJoinMode.Miter,
	}, t)
	t.Parent = parent
	return t
end
local say = Kit.say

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

-- A button. What lies on it is in the frame Face, that one goes down when it is pressed.
function Kit.button(
	parent: Instance?,
	name: string,
	b: Box,
	kind: string,
	text: string?,
	size: number?,
	foot: number?
): any
	local hit = Kit.hit(parent, name, b)
	hit:SetAttribute("Press", true)
	local low = foot or math.floor(math.clamp(b[4] * 0.22, 12, 26))
	Kit.raise(hit, (Look.Button :: any)[kind] or kind, low)
	local face = Kit.box(hit, { 0, 0, b[3], b[4] }, { Name = "Face", ZIndex = 4 })
	if text then
		say(face, text, b[3] / 2, (b[4] - low) / 2 + 3, size or 17)
	end
	return hit
end

-- Another color for a button that is already there
function Kit.paint(hit: any, kind: string)
	local hex = (Look.Button :: any)[kind] or kind
	local body = hit.Body
	body:SetAttribute("Hex", hex)
	body.BackgroundColor3 = tone(hex, 1)
	for name, much in { Left = 1.11, Right = 0.82, Top = 1.19, Foot = 0.646, Sole = 0.42 } :: { [string]: number } do
		local p = body:FindFirstChild(name)
		if p then
			p.BackgroundColor3 = tone(hex, much)
		end
	end
end

-- One of several things of which only one is picked. It is gold then, and grey when not.
function Kit.tab(parent: Instance?, set: string, value: string, b: Box, text: string, size: number, on: boolean): any
	local hit = Kit.button(parent, value, b, if on then "Gold" else "Grey", text, size)
	hit.Face.Words.TextColor3 = Color3.fromHex(if on then "FFFFFF" else Look.Text.Dim)
	hit:SetAttribute("Choice", set)
	hit:SetAttribute("Value", value)
	return hit
end

-- A bar in a hole. part: 0 to 1
function Kit.bar(parent: Instance?, name: string, b: Box, hex: string, part: number, text: string?, size: number?): any
	local w = Kit.well(parent, name, b, Look.Well.Shade)
	local room = Kit.box(w, { 0, 0, 0, 0 }, {
		Name = "Room",
		Position = UDim2.fromOffset(PX + 2, PX + 1),
		Size = UDim2.new(1, -PX * 2 - 4, 1, -PX * 2 - 3),
		ZIndex = 2,
	})
	Kit.full(room, hex, part)
	if text then
		say(w, text, b[3] / 2, b[4] / 2 + 1, size or 12)
	end
	return w
end

-- What fills a bar: bright above, dark below
function Kit.full(parent: Instance?, hex: string, part: number): any
	local full = new("Frame", {
		Name = "Full",
		BackgroundColor3 = tone(hex, 0.82),
		Size = UDim2.fromScale(part, 1),
	}, parent)
	new("Frame", { Name = "Top", BackgroundColor3 = tone(hex, 1), Size = UDim2.fromScale(1, 0.34) }, full)
	new("Frame", {
		Name = "Low",
		BackgroundColor3 = tone(hex, 0.6),
		Position = UDim2.fromScale(0, 0.74),
		Size = UDim2.fromScale(1, 0.26),
	}, full)
	return full
end

function Kit.stars(parent: Instance?, x: number, y: number, many: number, size: number): any
	local s = Kit.box(parent, { x, y, size * (0.72 * many + 0.28), size }, { Name = "Stars", ZIndex = 5 })
	for i = 1, many do
		Kit.picture(s, "Star", { (i - 1) * size * 0.72, 0, size, size })
	end
	return s
end

-- A thing in its colored frame. Secret ones have a frame of many colors.
function Kit.slot(parent: Instance?, name: string, b: Box, picture: string, rare: string, press: boolean?): any
	local hex = (Look.Rare :: any)[rare]
	local s = Kit.hit(parent, name, b)
	s:SetAttribute("Press", press or nil)
	outline(s, tone(hex, 0.08))
	local rim = piece(s, "Rim", tone(hex, 0.86), PX, PX, PX, PX)
	if rare == "Secret" then
		rim.BackgroundColor3 = Color3.new(1, 1, 1)
		new("UIGradient", {
			Rotation = 60,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("FFFFFF")),
				ColorSequenceKeypoint.new(0.35, Color3.fromHex("F09AF0")),
				ColorSequenceKeypoint.new(0.65, Color3.fromHex("9A9AFF")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("8AF4F0")),
			}),
		}, rim)
	else
		strip(rim, "Bottom", tone(hex, 0.62), "Bottom", PX, 0)
		strip(rim, "Right", tone(hex, 0.62), "Right", PX, 0)
		strip(rim, "Left", tone(hex, 1), "Left", PX, 0)
		strip(rim, "Top", tone(hex, 1), "Top", PX, 0)
	end
	piece(s, "Line", tone(hex, 0.06), PX * 2 + 2, PX * 2 + 2, PX * 2 + 2, PX * 2 + 2)
	piece(s, "Hole", tone(hex, 0.2), PX * 3 + 2, PX * 3 + 2, PX * 3 + 2, PX * 3 + 2)
	local size = b[3] * 0.72
	Kit.picture(s, picture, { (b[3] - size) / 2, (b[4] - size) / 2, size, size }, { Name = "Picture" })
	return s
end

-- A thin line around a hero card, in the color of how rare the hero is
function Kit.rim(parent: any, hex: string, thick: number)
	new("UIStroke", {
		Name = "Rim",
		Thickness = thick,
		Color = Color3.fromHex(hex),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		BorderStrokePosition = Enum.BorderStrokePosition.Inner,
		LineJoinMode = Enum.LineJoinMode.Miter,
	}, parent)
end

-- Red dot: something new is behind this button
function Kit.dot(parent: Instance?, x: number, y: number): any
	local d = Kit.picture(
		parent,
		"Dot",
		{ x, y, 40, 40 },
		{ Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9 }
	)
	d:SetAttribute("Pulse", true)
	return d
end

-- Something to type in
function Kit.field(parent: Instance?, name: string, b: Box, hint: string, size: number): any
	local w = Kit.well(parent, name, b)
	local t = new("TextBox", {
		Name = "Input",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -24, 1, 0),
		FontFace = Look.Font,
		Text = "",
		TextSize = size,
		TextColor3 = Color3.new(1, 1, 1),
		PlaceholderText = hint,
		PlaceholderColor3 = Color3.fromHex("7E76A2"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		ZIndex = 5,
	}, w)
	new("UIStroke", { Thickness = 2, Color = Color3.fromHex(Look.Ink), LineJoinMode = Enum.LineJoinMode.Miter }, t)
	return w
end

-- The red button with the cross
function Kit.close(parent: Instance?, b: Box): any
	local x = Kit.button(parent, "Close", b, "Red", nil, nil, math.floor(b[4] * 0.2))
	x:SetAttribute("Close", true)
	x.ZIndex = 12
	local s = b[3] * 0.54
	Kit.picture(x.Face, "Cross", { (b[3] - s) / 2, b[4] * 0.41 - s / 2, s, s }, { Name = "Picture" })
	return x
end

-- The yellow ribbon with the title. It lies over the upper edge of its window.
function Kit.ribbon(parent: Instance?, text: string, b: Box, size: number): any
	local r = Kit.box(parent, b, { Name = "Ribbon", ZIndex = 10 })
	local ink = tone(Look.Button.Gold, 0.09)
	for _, right in { false, true } do -- the two ends that hang behind, with a cut in the middle
		local x = if right then b[3] - 2 else -34
		local e = Kit.box(r, { x, 10, 36, 82 }, { Name = "End", ZIndex = 0 })
		piece(e, "Ink", ink, 0, 0, 0, 0)
		local cloth = tone(Look.Button.Gold, 0.49)
		piece(e, "Cloth", cloth, if right then 0 else 6, 6, if right then 6 else 0, 6)
		new("Frame", {
			Name = "Cut",
			BackgroundColor3 = Color3.fromHex(Look.Frame.Body),
			AnchorPoint = Vector2.new(if right then 1 else 0, 0),
			Position = UDim2.new(if right then 1 else 0, 0, 0, 30),
			Size = UDim2.fromOffset(18, 24),
		}, e)
	end
	piece(r, "Ink", ink, 0, 0, 0, 0)
	local body = piece(r, "Body", tone(Look.Button.Gold, 1.02), 5, 5, 5, 6)
	strip(body, "Top", tone(Look.Button.Gold, 1.19), "Top", 6, 0)
	strip(body, "Foot", tone(Look.Button.Gold, 0.74), "Bottom", 11, 0)
	say(r, text, b[3] / 2, b[4] / 2 - 2, size).Name = "Title"
	return r
end

-- long: how much there is to scroll
function Kit.scroll(parent: Instance?, name: string, b: Box, long: number, bar: number?): any
	return new("ScrollingFrame", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = UDim2.fromOffset(0, long),
		ScrollBarThickness = bar or 15,
		ScrollBarImageColor3 = Color3.fromHex("8C7050"),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		ZIndex = 2,
	}, parent)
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
