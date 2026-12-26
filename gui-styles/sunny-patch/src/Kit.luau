--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Kit: the building blocks. Every function makes plain Instances and gives them back, so it works in a running
-- game and in Studio's edit mode. Sizes are pixels on the screen the window was made for, Live scales them to the real one.
local Images = require(script.Parent.Images)
local Look = require(script.Parent.Look)

local Kit = {}

type Props = { [string]: any }
export type Box = { number } -- x, y, wide, high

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

function Kit.colors(list: { string }): ColorSequence
	local keys = {}
	for i, hex in list do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#list - 1), Color3.fromHex(hex)))
	end
	return ColorSequence.new(keys)
end

function Kit.fade(list: { number }): NumberSequence
	local keys = {}
	for i, v in list do
		table.insert(keys, NumberSequenceKeypoint.new((i - 1) / (#list - 1), v))
	end
	return NumberSequence.new(keys)
end

function Kit.gradient(parent: Instance, list: { string }?, turn: number?, clear: { number }?): UIGradient
	local g = new("UIGradient", { Rotation = turn or 90 })
	if list then
		g.Color = Kit.colors(list)
	end
	if clear then
		g.Transparency = Kit.fade(clear)
	end
	g.Parent = parent
	return g
end

function Kit.round(parent: Instance, radius: number)
	new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

function Kit.line(parent: Instance, thick: number, hex: string?, inside: boolean?): UIStroke
	return new("UIStroke", {
		Thickness = thick,
		Color = Color3.fromHex(hex or Look.Ink),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		BorderStrokePosition = if inside then Enum.BorderStrokePosition.Inner else Enum.BorderStrokePosition.Outer,
	}, parent)
end

export type Shade = {
	Blur: number,
	Hex: string?,
	Clear: number?, -- 0 strong, 1 nothing
	Down: number?, -- how far it falls
	Grow: number?, -- how much bigger than its parent
	Text: boolean?, -- of the letters, not of the box
	Inside: boolean?,
}

-- A soft shadow, or a light when the color is bright. Studio draws it, no picture is needed.
function Kit.shade(parent: Instance, s: Shade): any
	return new("UIShadow", {
		BlurRadius = UDim.new(0, s.Blur),
		Color = Color3.fromHex(s.Hex or Look.Ink),
		Transparency = s.Clear or 0.5,
		Offset = UDim2.fromOffset(0, s.Down or 0),
		Spread = UDim2.fromOffset(s.Grow or 0, s.Grow or 0),
		Mode = if s.Text then Enum.ApplyShadowMode.Text else Enum.ApplyShadowMode.Shape,
		Inset = s.Inside or false,
		ShowBehindParent = false,
	}, parent)
end

function Kit.box(parent: Instance?, b: Box, props: Props?): any
	local p: Props =
		{ Position = UDim2.fromOffset(b[1], b[2]), Size = UDim2.fromOffset(b[3], b[4]), BackgroundTransparency = 1 }
	for k, v in props or {} do
		p[k] = v
	end
	return new("Frame", p, parent)
end

-- A soft spot of light behind something
function Kit.glow(parent: Instance?, b: Box, hex: string, clear: number, blur: number): any
	local g = Kit.box(parent, b, { Name = "Light", ZIndex = 0 })
	Kit.round(g, math.min(b[3], b[4]) / 2)
	Kit.shade(g, { Blur = blur, Hex = hex, Clear = clear }).ShowBehindParent = true
	return g
end

function Kit.picture(parent: Instance?, name: string, b: Box, props: Props?, mirror: boolean?): any
	local i = new("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
	})
	Images.set(i, name, mirror)
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end

export type Words = {
	Size: number,
	Fill: { string }?,
	Line: string?,
	Thick: number?,
	Font: Font?,
	Align: string?, -- "Left", "Center", "Right"
	Turn: number?, -- direction of the gradient
	Wrap: boolean?,
}

-- Fonts leave different room above their letters, this makes one Size look the same in all of them.
local function grow(face: Font): number
	return if face == Look.Font.Hand then 1.15 else 1.17
end

-- Words with a line around them. The line grows with the letters.
function Kit.words(parent: Instance?, text: string, b: Box, w: Words): any
	local face = w.Font or Look.Font.Hand
	local t = new("TextLabel", {
		Name = "Words",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		FontFace = face,
		Text = text,
		TextSize = math.min(w.Size * grow(face), 100), -- Roblox stops at 100
		TextColor3 = Color3.new(1, 1, 1),
		TextWrapped = w.Wrap or false,
		TextXAlignment = (Enum.TextXAlignment :: any)[w.Align or "Center"],
		ZIndex = 5,
	})
	if w.Fill then
		Kit.gradient(t, w.Fill, w.Turn)
	end
	new("UIStroke", {
		Thickness = w.Thick or math.clamp(w.Size * 0.07, 1.3, 4),
		Color = Color3.fromHex(w.Line or Look.Ink),
		LineJoinMode = Enum.LineJoinMode.Round,
	}, t)
	t.Parent = parent
	return t
end

-- Words as wide as their letters, for rows made by a list.
function Kit.fit(t: any): any
	t.AutomaticSize, t.Size = Enum.AutomaticSize.X, UDim2.new(0, 0, t.Size.Y.Scale, t.Size.Y.Offset)
	return t
end

function Kit.row(parent: Instance?, b: Box, gap: number, align: string?): any
	local r = Kit.box(parent, b, { Name = "Row", ZIndex = 5 })
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = (Enum.HorizontalAlignment :: any)[align or "Center"],
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	}, r)
	return r
end

-- Something to click. Its middle is its anchor, so it grows and shrinks around itself.
function Kit.hit(parent: Instance?, name: string, b: Box, props: Props?): any
	local h = new("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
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

-- Live lets these pop in one after the other when their window opens. They grow from their middle.
function Kit.appear(i: any): any
	i:SetAttribute("Appear", true)
	if i.AnchorPoint == Vector2.zero then
		i.AnchorPoint = Vector2.new(0.5, 0.5)
		i.Position += UDim2.fromOffset(i.Size.X.Offset / 2, i.Size.Y.Offset / 2)
	end
	return i
end

-- Light rays that turn slowly. They are cut off at the edge of the box.
function Kit.rays(parent: Instance?, b: Box, x: number, y: number, size: number, clear: number, hex: string?): any
	local clip = Kit.box(parent, b, { Name = "Clip", ClipsDescendants = true })
	local r = Kit.picture(clip, "Rays", { x, y, size, size }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageTransparency = clear,
		ImageColor3 = Color3.fromHex(hex or "FFFFFF"),
	})
	r:SetAttribute("Spin", 5)
	return clip
end

-- A flat button: strong color, thin black line, nothing else
function Kit.button(parent: Instance?, kind: string, b: Box, text: string?, size: number?, font: Font?): any
	local k = (Look.Button :: any)[kind]
	local hit = Kit.hit(parent, text or "Button", b, { ZIndex = 6 })
	hit:SetAttribute("Press", true)
	Kit.round(hit, k.Round or 6)
	Kit.gradient(hit, k.Fill)
	Kit.line(hit, k.Thick or 2.5)
	if k.Shine then
		local shine = Kit.box(hit, { 0, 0, b[3], b[4] }, {
			Name = "Shine",
			BackgroundTransparency = 0,
			Visible = false,
			ZIndex = 3,
		})
		Kit.round(shine, k.Round or 6)
		Kit.gradient(shine, nil, 20, { 1, 1, 1, 1, 0.45, 1, 1, 1, 1 }).Offset = Vector2.new(-1, 0)
		shine:SetAttribute("Shine", true)
	end
	if text then
		Kit.words(hit, text, { 0, 0, b[3], b[4] - 1 }, { Size = size or 32, Font = font })
	end
	return hit
end

-- Robux price. The sign is a letter that Roblox fonts carry themselves.
function Kit.price(parent: Instance?, b: Box, robux: string, size: number?, over: string?): any
	local hit = Kit.button(parent, "Lime", b)
	local top = if over then b[4] * 0.36 else 0
	hit.Name = "Buy"
	hit:SetAttribute("Price", tonumber((string.gsub(robux, ",", ""))))
	if over then
		Kit.words(hit, over, { 0, 4, b[3], top }, { Size = 25 }).Name = "Over"
	end
	Kit.words(hit, utf8.char(0xE002) .. " " .. robux, { 0, top, b[3], b[4] - top - 1 }, {
		Size = size or 28,
		Font = Look.Font.Bold,
	})
	return hit
end

-- Purple square button: buy it for a friend
function Kit.gift(parent: Instance?, b: Box): any
	local hit = Kit.button(parent, "Purple", b)
	hit.Name = "Gift"
	hit:SetAttribute("Gift", true)
	local s = b[3] * 0.84
	Kit.picture(hit, "Gift", { (b[3] - s) / 2, (b[4] - s) / 2, s, s }, { Name = "Picture", ZIndex = 5 })
	return hit
end

export type WindowLook = {
	Head: number?, -- how high the title bar is
	Icon: string?,
	IconAt: Box?,
	Title: Box?,
	Size: number?,
	Gold: boolean?,
	Close: Box?,
	Clear: { number }?, -- how much of the world is seen, top to bottom
}

-- A black see-through window with a darker title bar. The world stays visible behind it, only soft.
function Kit.window(parent: Instance?, title: string, b: Box, w: WindowLook): any
	local head = w.Head or 68
	local win = Kit.box(parent, b, { Name = "Frame", Active = true })
	local body = Kit.box(win, { 0, 0, b[3], b[4] }, {
		Name = "Body",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.new(0, 0, 0),
	})
	Kit.round(body, 8)
	Kit.gradient(body, nil, 90, w.Clear or { 0.6, 0.45 })
	Kit.shade(body, { Blur = 26, Clear = 0.55, Down = 6 })
	local bar = Kit.box(win, { 0, 0, b[3], head }, {
		Name = "Bar",
		BackgroundTransparency = 0.22,
		BackgroundColor3 = Color3.fromHex("141414"),
	})
	Kit.round(bar, 8)
	local edge = Kit.box(win, { 0, 0, b[3], b[4] }, { Name = "Edge", ZIndex = 8 })
	Kit.round(edge, 8)
	Kit.line(edge, 4)
	if w.Icon then
		Kit.picture(win, w.Icon, w.IconAt or { 8, 4, 62, 62 }, { Name = "Icon", ZIndex = 12 })
	end
	Kit.words(win, title, w.Title or { 78, 0, 500, head }, {
		Size = w.Size or 46,
		Align = "Left",
		Fill = if w.Gold then Look.Text.Gold else nil,
	}).Name =
		"Title"
	local c = w.Close or { b[3] - 81, 12, 70, 48 }
	local x = Kit.button(win, "Red", c)
	x.Name, x.ZIndex = "Close", 12
	x:SetAttribute("Close", true)
	Kit.words(x, "X", { 0, 0, c[3], c[4] }, { Size = c[4] * 0.72, Font = Look.Font.Bold, Thick = 2 }).Name = "Picture"
	return win
end

-- An offer in the shop: strong color, white line inside, black line outside. Put things into the frame Inside.
function Kit.banner(parent: Instance?, name: string, b: Box, kind: string): (any, any)
	local k = (Look.Banner :: any)[kind]
	local banner = Kit.appear(Kit.box(parent, b, { Name = name, BackgroundTransparency = 0 }))
	Kit.round(banner, 5)
	Kit.gradient(banner, k.Fill, 90, k.Clear)
	Kit.line(banner, 3)
	local inside = Kit.box(banner, { 3, 3, b[3] - 6, b[4] - 6 }, { Name = "Inside", ClipsDescendants = true })
	local rim = Kit.box(banner, { 0, 0, b[3], b[4] }, { Name = "Edge", ZIndex = 4 })
	Kit.round(rim, 5)
	Kit.gradient(Kit.line(rim, 3, "FFFFFF", true), k.Edge or { "FFFFFF", "FFFFFF" })
	return banner, inside
end

-- One of several things of which only one is picked. Set: which ones belong together.
function Kit.choice(hit: any, set: string, value: string, on: boolean, thick: number?): any
	hit:SetAttribute("Choice", set)
	hit:SetAttribute("Value", value)
	hit:SetAttribute("Press", true)
	local line = Kit.line(hit, thick or 2.5, if on then "FFFFFF" else "000000")
	line.Name = "Choice"
	return hit
end

-- Red dot, with or without a number
function Kit.badge(parent: Instance?, x: number, y: number, size: number, text: string?): any
	local d = Kit.box(parent, { x, y, size, size }, {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex("E8000C"),
		ZIndex = 9,
	})
	Kit.round(d, size / 2)
	Kit.line(d, 1.5, "4A0004")
	if text then
		Kit.words(d, text, { 0, 0, size, size }, { Size = size * 0.66, Font = Look.Font.Black, Thick = 0.8 })
	end
	d:SetAttribute("Pulse", true)
	return d
end

-- A picture with green or golden arrows running around it: something that works by itself
function Kit.machine(parent: Instance?, ring: string, picture: string, b: Box, zoom: number?): any
	local m = Kit.box(parent, b, { Name = "Picture", ZIndex = 2 })
	local disc = Kit.box(m, { b[3] * 0.14, b[4] * 0.14, b[3] * 0.72, b[4] * 0.72 }, {
		Name = "Disc",
		BackgroundTransparency = 0.15,
		BackgroundColor3 = Color3.fromHex(if ring == "RingGreen" then "0C3A18" else "5A3A0A"),
	})
	Kit.round(disc, b[3] / 2)
	Kit.picture(m, ring, { 0, 0, b[3], b[4] }, { Name = "Ring", ZIndex = 2 })
	local s = b[3] * (zoom or 0.62)
	Kit.picture(m, picture, { (b[3] - s) / 2, (b[4] - s) / 2, s, s }, { Name = "Inside", ZIndex = 3 })
	return m
end

export type HexLook = {
	Kind: string, -- Done, Group, Buy or Hidden
	Text: string?,
	Picture: string?,
	Zoom: number?,
	Price: string?,
	Rich: boolean?, -- enough money
	Clock: boolean?,
	Badge: string?,
}

-- A hexagon of the upgrade tree. x and y are its middle, 136 wide.
function Kit.hexagon(parent: Instance?, name: string, x: number, y: number, w: HexLook): any
	local k = (Look.Hex :: any)[w.Kind]
	local hit = Kit.hit(parent, name, { x - 68, y - 59, 136, 118 }, { BackgroundTransparency = 1, ZIndex = k.Over })
	hit:SetAttribute("Hex", w.Kind)
	hit:SetAttribute("Press", w.Kind ~= "Hidden")
	local function layer(what: string, size: number, z: number): any
		return Kit.picture(hit, what, { 68 - size / 2, 59 - size / 2, size, size }, { ZIndex = z })
	end
	if w.Kind == "Buy" then
		local far = layer("HexLine", 222, 0)
		far.Name, far.ImageTransparency = "Far", 0.88
		far.Visible = w.Rich == true -- only what you can buy right now has a light
		far:SetAttribute("Breathe", true)
	end
	local edge = layer("Hex", 139, 1)
	edge.Name, edge.ImageColor3, edge.ImageTransparency = "Rim", Color3.fromHex(k.Edge), k.Clear
	local body = layer("Hex", 121, 2)
	body.Name, body.ImageTransparency = "Body", k.Clear
	Kit.gradient(body, k.Fill)
	if w.Kind == "Hidden" then
		for n, s in { { 25, 48, 50 }, { 68, 64, 88 }, { 111, 48, 50 } } do
			Kit.picture(hit, "Question", { s[1] - s[3] / 2, 59 - s[3] / 2, s[3], s[3] }, {
				Name = "Mark" .. n,
				ImageColor3 = Color3.fromHex("9A9A9A"),
				ZIndex = 4,
			})
		end
		return hit
	end
	local s = 82 * (w.Zoom or 1)
	if w.Picture then
		Kit.picture(hit, w.Picture, { 68 - s / 2, 50 - s / 2, s, s }, { Name = "Picture", ZIndex = 4 })
	end
	if w.Clock then
		Kit.picture(hit, "Clock", { 74, 22, 28, 28 }, { ZIndex = 5 })
	end
	local text = w.Text or name
	local lines = select(2, string.gsub(text, "\n", "")) + 1
	local size = if lines > 1 then 24 else math.min(25, 205 / #text) -- long names get smaller letters
	local label = Kit.words(hit, text, { 0, if lines > 1 then 32 else 64, 136, if lines > 1 then 54 else 26 }, {
		Size = size,
		Thick = 1.8,
	})
	label.Name = "Label"
	if w.Kind == "Group" then
		Kit.words(hit, "OPEN", { 0, 87, 136, 24 }, { Size = 20.5, Fill = { "FFE9A0", "FFC04A" } }).Name = "Price"
	elseif w.Price then
		Kit.words(hit, w.Price, { 0, 87, 136, 24 }, {
			Size = 21.5,
			Fill = if w.Rich then Look.Text.Gold else Look.Text.Red,
		}).Name =
			"Price"
	end
	if w.Badge then
		Kit.badge(hit, 27, 19, 42, w.Badge)
	end
	return hit
end

-- long: how much there is to scroll
function Kit.scroll(parent: Instance?, b: Box, long: number, bar: number?): any
	return new("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = UDim2.fromOffset(0, long),
		ScrollBarThickness = bar or 12,
		ScrollBarImageColor3 = Color3.new(0, 0, 0),
		ScrollBarImageTransparency = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		ZIndex = 2,
	}, parent)
end

return Kit
