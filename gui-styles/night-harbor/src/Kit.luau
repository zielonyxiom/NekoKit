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
	return if face == Look.Font.Party then 1.06 elseif face == Look.Font.Plain then 1.13 else 1.17
end

-- Words with a line around them. The line grows with the letters.
function Kit.words(parent: Instance?, text: string, b: Box, w: Words): any
	local face = w.Font or Look.Font.Title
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
		Thickness = w.Thick or math.clamp(w.Size * 0.09, 1.6, 6),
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

-- A picture that repeats: Fish, Rocks or Dots
function Kit.tiles(
	parent: Instance?,
	name: string,
	b: Box,
	wide: number,
	high: number,
	clear: number,
	hex: string?
): any
	return Kit.picture(parent, name, b, {
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(wide, high),
		ImageTransparency = clear,
		ImageColor3 = Color3.fromHex(hex or "000000"),
	})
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

-- A white star that blinks
function Kit.spark(parent: Instance?, x: number, y: number, size: number, turn: number?, hex: string?): any
	local s = Kit.picture(parent, "Spark", { x, y, size, size }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = turn or 0,
		ImageColor3 = Color3.fromHex(hex or "FFFFFF"),
		ZIndex = 9,
	})
	s:SetAttribute("Twinkle", x + y)
	return s
end

-- A button with a darker foot below its face
function Kit.button(parent: Instance?, kind: string, b: Box, text: string?, size: number?, font: Font?): any
	local k = (Look.Button :: any)[kind]
	local deep = math.clamp(b[4] * 0.08, 3, 7)
	local hit = Kit.hit(parent, text or "Button", b, { ZIndex = 6, BackgroundColor3 = Color3.fromHex(k.Foot) })
	hit:SetAttribute("Press", true)
	Kit.round(hit, k.Round)
	Kit.line(hit, k.Thick or 2, k.Line)
	local face = Kit.box(hit, { 0, 0, b[3], b[4] - deep }, { Name = "Face", BackgroundTransparency = 0 })
	Kit.round(face, k.Round)
	Kit.gradient(face, k.Fill)
	Kit.gradient(Kit.line(face, k.Edge or 2, k.Rim, true), nil, 90, k.Fade or { 0, 0.6, 1 })
	if k.Shine then
		local clip = Kit.box(face, { 4, 4, b[3] - 8, b[4] - deep - 8 }, { Name = "Glass", ClipsDescendants = true })
		Kit.picture(clip, "Shine", { b[3] * 0.25, 0, b[3] * 0.7, b[4] }, { ImageTransparency = 0.45 })
	end
	local shine = Kit.box(hit, { 0, 0, b[3], b[4] - deep }, {
		Name = "Shine",
		BackgroundTransparency = 0,
		Visible = false,
		ZIndex = 3,
	})
	Kit.round(shine, k.Round)
	Kit.gradient(shine, nil, 20, { 1, 1, 1, 1, 0.45, 1, 1, 1, 1 }).Offset = Vector2.new(-1, 0)
	shine:SetAttribute("Shine", true)
	if text then
		Kit.words(hit, text, { 0, 0, b[3], b[4] - deep }, { Size = size or 34, Line = k.Ink, Font = font })
	end
	return hit
end

-- Robux price. The sign is a letter that Roblox fonts carry themselves.
function Kit.price(parent: Instance?, b: Box, robux: number, size: number?): any
	local text = utf8.char(0xE002) .. robux
	local hit = Kit.button(parent, "Robux", b, text, size or b[4] * 0.56, Look.Font.Heavy)
	hit.Name = "Buy"
	hit:SetAttribute("Price", robux)
	return hit
end

-- Golden square button: buy it for a friend
function Kit.gift(parent: Instance?, b: Box): any
	local hit = Kit.button(parent, "Gift", b)
	hit.Name = "Gift"
	hit:SetAttribute("Gift", true)
	local s = b[3] * 0.8
	Kit.picture(hit, "Gift", { (b[3] - s) / 2, (b[4] - s) / 2 - 2, s, s }, { Name = "Picture", ZIndex = 5 })
	Kit.spark(hit, 3, 4, b[3] * 0.42)
	return hit
end

-- The red diamond that closes a window. x and y are its middle.
function Kit.close(parent: Instance?, x: number, y: number, size: number): any
	local hit = Kit.hit(parent, "Close", { x - size / 2, y - size / 2, size, size }, {
		BackgroundTransparency = 1,
		ZIndex = 20,
	})
	hit:SetAttribute("Close", true)
	hit:SetAttribute("Press", true)
	local side = size * 0.68
	local d = Kit.box(hit, { size / 2, size / 2, side, side }, {
		Name = "Diamond",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = 45,
		BackgroundTransparency = 0,
	})
	Kit.round(d, 3)
	Kit.gradient(d, { "EF5546", "D8301F" }, 45)
	Kit.line(d, 2.5, "5E0D08")
	Kit.line(d, size * 0.035, "FF8D78", true)
	Kit.shade(d, { Blur = 18, Hex = "FF2A1C", Clear = 0.35, Grow = 2 })
	Kit.picture(hit, "Cross", { size * 0.26, size * 0.26, size * 0.48, size * 0.48 }, { Name = "Picture", ZIndex = 3 })
	return hit
end

export type GlassLook = {
	Round: number?,
	Head: Box, -- the lighter strip behind the title
	Title: Box?, -- where the title stands
	Size: number?,
	Align: string?,
	Rocks: boolean?, -- stones along the bottom
	Close: number?, -- size of the close button
	Clear: number?,
}

-- Dark see-through window: black line, title strip with waves and fish, red diamond at its corner
function Kit.glass(parent: Instance?, title: string, b: Box, w: GlassLook): any
	local win = Kit.box(parent, b, {
		Name = title,
		BackgroundTransparency = w.Clear or 0.14,
		BackgroundColor3 = Color3.fromHex(Look.Glass.Body),
		Active = true,
	})
	Kit.round(win, w.Round or 4)
	Kit.line(win, 4, "000000")
	Kit.shade(win, { Blur = 30, Clear = 0.5, Down = 8, Grow = 2 })
	if w.Rocks then
		Kit.tiles(win, "Rocks", { 8, b[4] - 82, b[3] - 16, 74 }, 74, 74, 0.72)
	end
	local h = w.Head
	local strip = Kit.box(win, h, {
		Name = "Strip",
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromHex(Look.Glass.Strip),
		ClipsDescendants = true,
	})
	local band = math.min(h[4] * 0.62, 40)
	local fish = Kit.tiles(strip, "Fish", { 0, (h[4] - band) / 2, h[3], band }, band * 5, band, 0.76)
	Kit.gradient(fish, nil, 0, if w.Title then { 1, 0.95, 0.4, 0.2, 0 } else { 0.4, 0, 0 })
	if w.Title then
		Kit.words(win, title, w.Title, { Size = w.Size or 46, Align = w.Align or "Left" }).Name = "Title"
	end
	Kit.close(win, b[3] - 2, 4, w.Close or 100)
	return win
end

export type CardLook = {
	Kind: string,
	Picture: string,
	Zoom: number?, -- of the picture, 1 is as wide as the card
	Round: number?,
	Edge: number?,
	Pill: number?, -- where the soft shape behind the picture is, 0 top to 1 bottom
}

-- A card in the color of its rarity: rays, a soft pill and the picture. Words come from the screen.
function Kit.card(parent: Instance?, name: string, b: Box, w: CardLook): any
	local k = (Look.Rarity :: any)[w.Kind]
	local wide, high = b[3], b[4]
	local round, edge = w.Round or 8, w.Edge or 5
	local card = Kit.appear(Kit.box(parent, b, { Name = name, BackgroundTransparency = 0 }))
	Kit.round(card, round)
	Kit.gradient(card, k.Fill)
	Kit.line(card, edge, "050505")
	local middle = high * (w.Pill or 0.52)
	Kit.rays(
		card,
		{ edge, edge, wide - edge * 2, high - edge * 2 },
		wide / 2 - edge,
		middle - edge,
		math.max(wide, high) * 1.1,
		k.Clear,
		k.Ray
	)
	local pill = Kit.box(card, { wide * 0.12, middle - wide * 0.15, wide * 0.76, wide * 0.3 }, {
		Name = "Pill",
		BackgroundTransparency = k.PillClear,
		BackgroundColor3 = Color3.fromHex(k.Pill),
	})
	Kit.round(pill, wide * 0.13)
	local s = wide * (w.Zoom or 0.8)
	Kit.picture(card, w.Picture, { (wide - s) / 2, middle - s / 2, s, s }, { Name = "Picture", ZIndex = 3 })
	local rim = Kit.box(card, { 0, 0, wide, high }, { Name = "Edge", ZIndex = 4 })
	Kit.round(rim, round)
	Kit.gradient(Kit.line(rim, edge, "FFFFFF", true), k.Edge)
	return card
end

-- A wide offer in the store: black line, bright edge on top of its decoration. Put things into the frame Inside.
function Kit.banner(parent: Instance?, name: string, b: Box, kind: string): (any, any)
	local k = (Look.Banner :: any)[kind]
	local banner = Kit.appear(Kit.box(parent, b, { Name = name, BackgroundTransparency = 0 }))
	Kit.round(banner, 9)
	Kit.gradient(banner, k.Fill, k.Turn or 90)
	Kit.line(banner, 3, "050505")
	local inside = Kit.box(banner, { 3, 3, b[3] - 6, b[4] - 6 }, { Name = "Inside", ClipsDescendants = true })
	local rim = Kit.box(banner, { 0, 0, b[3], b[4] }, { Name = "Edge", ZIndex = 4 })
	Kit.round(rim, 9)
	Kit.gradient(Kit.line(rim, k.Thick or 5, "FFFFFF", true), k.Edge)
	return banner, inside
end

-- "Limited" in a golden frame
function Kit.limited(parent: Instance?, b: Box): any
	local l = Kit.box(parent, b, {
		Name = "Limited",
		BackgroundTransparency = 0.35,
		BackgroundColor3 = Color3.fromHex("8A5A2A"),
		ZIndex = 7,
	})
	Kit.round(l, 5)
	Kit.line(l, 2.5, "FFD98A", true)
	Kit.words(
		l,
		"Limited",
		{ 0, 0, b[3], b[4] - 2 },
		{ Size = b[4] * 0.74, Fill = { "FFF3B8", "F2B54A" }, Line = "4A2C10" }
	)
	Kit.spark(l, 2, b[4] / 2, 26)
	return l
end

-- Red dot with a number
function Kit.badge(parent: Instance?, x: number, y: number, text: string): any
	local d = Kit.box(parent, { x, y, 24, 24 }, {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		ZIndex = 9,
	})
	Kit.round(d, 12)
	Kit.gradient(d, { "FF3344", "E00A20" })
	Kit.line(d, 1.5, "7A0010")
	Kit.words(d, text, { 0, 0, 24, 23 }, { Size = 17, Thick = 1 })
	d:SetAttribute("Pulse", true)
	return d
end

-- A candy cane that hangs over a golden button
function Kit.candy(parent: Instance?, x: number, y: number, size: number, turn: number?): any
	return Kit.picture(parent, "Candy", { x, y, size, size }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = turn or 0,
		ZIndex = 8,
	})
end

export type ScrollLook = { Bar: string?, Thick: number?, Side: boolean?, Clear: number? }

-- long: how much there is to scroll. Side: from left to right.
function Kit.scroll(parent: Instance?, b: Box, long: number, w: ScrollLook?): any
	local l: ScrollLook = w or {}
	return new("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = if l.Side then UDim2.fromOffset(long, 0) else UDim2.fromOffset(0, long),
		ScrollBarThickness = l.Thick or 9,
		ScrollBarImageColor3 = Color3.fromHex(l.Bar or "C9CACC"),
		ScrollBarImageTransparency = l.Clear or 0.2,
		ScrollingDirection = if l.Side then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y,
		ZIndex = 2,
	}, parent)
end

return Kit
