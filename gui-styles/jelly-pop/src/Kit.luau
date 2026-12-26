--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Kit: the building blocks. Every function makes plain Instances and gives them back, so it works in a running
-- game and in Studio's edit mode. Sizes are pixels on a screen 1040 high, Live scales them to the real one.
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

function Kit.picture(parent: Instance?, name: string, b: Box, props: Props?): any
	local i = new("ImageLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
	})
	Images.set(i, name)
	for k, v in props or {} do
		i[k] = v
	end
	i.Parent = parent
	return i
end

-- A pattern over a whole surface. Diamonds and Marks repeat, the others are stretched.
function Kit.pattern(parent: Instance, name: string, clear: number, props: Props?): any
	local i = Kit.picture(parent, name, { 0, 0, 0, 0 }, { Size = UDim2.fromScale(1, 1), ImageTransparency = clear })
	if name == "Diamonds" or name == "Marks" then
		local size = if name == "Diamonds" then 44 else 22
		i.ScaleType, i.TileSize = Enum.ScaleType.Tile, UDim2.fromOffset(size, size)
	end
	for k, v in props or {} do
		i[k] = v
	end
	return i
end

-- A light edge inside a surface, clear at the top and strong at the bottom.
function Kit.rim(parent: Instance, thick: number, hex: string, radius: number, clear: { number }?): any
	local r = Kit.box(parent, { 0, 0, 0, 0 }, { Name = "Rim", Size = UDim2.fromScale(1, 1), ZIndex = 4 })
	Kit.round(r, radius)
	Kit.gradient(Kit.line(r, thick, hex, true), nil, 90, clear or { 0.75, 0.35, 0 })
	return r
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

-- Words with a line around them. The line grows with the letters.
function Kit.words(parent: Instance?, text: string, b: Box, w: Words): any
	local t = new("TextLabel", {
		Name = "Words",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		FontFace = w.Font or Look.Font.Title,
		Text = text,
		TextSize = math.min(w.Size, 100), -- Roblox stops at 100
		TextColor3 = Color3.new(1, 1, 1),
		TextWrapped = w.Wrap or false,
		TextXAlignment = (Enum.TextXAlignment :: any)[w.Align or "Center"],
		ZIndex = 5,
	})
	if w.Fill then
		Kit.gradient(t, w.Fill, w.Turn)
	end
	new("UIStroke", {
		Thickness = w.Thick or math.clamp(w.Size * 0.05, 1.8, 3.5),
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

function Kit.button(parent: Instance?, kind: string, b: Box, text: string?, size: number?, font: Font?): any
	local k = (Look.Button :: any)[kind]
	local hit = Kit.hit(parent, text or "Button", b, { ZIndex = 6 })
	hit:SetAttribute("Press", true)
	Kit.round(hit, 6)
	Kit.gradient(hit, k.Fill)
	Kit.line(hit, 3, k.Line)
	Kit.rim(hit, 3, k.Rim, 6, { 1, 0.5, 0 })
	if kind == "Green" then
		local shine = Kit.box(
			hit,
			{ 0, 0, 0, 0 },
			{ Name = "Shine", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, Visible = false, ZIndex = 3 }
		)
		Kit.round(shine, 6)
		Kit.gradient(shine, nil, 20, { 1, 1, 1, 1, 0.35, 1, 1, 1, 1 }).Offset = Vector2.new(-1, 0)
		shine:SetAttribute("Shine", true)
	end
	if text then
		Kit.words(hit, text, { 0, 0, b[3], b[4] - 2 }, { Size = size or 40, Line = k.Line, Font = font })
	end
	return hit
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

-- Robux price. The sign is a letter that Roblox fonts carry themselves.
function Kit.price(parent: Instance?, b: Box, robux: number): any
	local hit = Kit.button(parent, "Green", b, utf8.char(0xE002) .. robux, b[4] * 0.8, Look.Font.Card)
	hit.Name = "Buy"
	hit:SetAttribute("Price", robux)
	return hit
end

-- A shop card: glow, foot, shiny face, rays behind the picture. Put things into card.Face.
function Kit.card(parent: Instance?, kind: string, b: Box, rays: Box?, tile: string?): any
	local k = (Look.Card :: any)[kind]
	local wide, high = b[3], b[4] - 8
	local card = Kit.appear(Kit.box(parent, b, { Name = "Card" }))
	local foot = Kit.box(
		card,
		{ 0, 8, wide, high },
		{ Name = "Foot", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex(k.Foot) }
	)
	Kit.round(foot, 9)
	Kit.line(foot, 3, k.Line)
	Kit.shade(foot, { Blur = 16, Hex = k.Glow, Clear = 0.45, Down = -3, Grow = 4 })
	local top = Kit.box(card, { 0, 0, wide, high }, { Name = "Top" })
	Kit.round(top, 9)
	Kit.line(top, 3, k.Line)
	local face = Kit.box(card, { 0, 0, wide, high }, { Name = "Face", BackgroundTransparency = 0, ZIndex = 2 })
	Kit.round(face, 9)
	Kit.gradient(face, k.Fill)
	-- both sides darker, like light from the middle
	local side = Kit.box(
		face,
		{ 0, 0, wide, high },
		{ Name = "Side", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex(k.Side) }
	)
	Kit.round(side, 9)
	Kit.gradient(side, nil, 0, { 0.05, 0.6, 1, 1, 0.75, 0.1 })
	if tile then
		Kit.pattern(face, tile, if tile == "Diamonds" then 0.92 else 0.82)
	end
	if rays then
		local clip = Kit.box(face, { 5, 5, wide - 10, high - 10 }, { Name = "Clip", ClipsDescendants = true })
		local r = Kit.picture(
			clip,
			"Rays",
			{ rays[1], rays[2], rays[3], rays[3] },
			{ ImageTransparency = 0.76, AnchorPoint = Vector2.new(0.5, 0.5) }
		)
		r:SetAttribute("Spin", 6)
	end
	Kit.rim(face, 5, k.Rim, 9, { 0.3, 0.2, 0 })
	return card
end

-- "• PASSES •" with a soft light behind it
function Kit.heading(parent: Instance?, text: string, b: Box, fill: { string }): any
	local h = Kit.box(parent, b, { Name = "Heading" })
	Kit.glow(h, { b[3] / 2 - 170, b[4] / 2 - 14, 340, 28 }, fill[2], 0.5, 64)
	Kit.words(h, "• " .. text .. " •", { 0, 0, b[3], b[4] }, { Size = 64, Fill = fill, Font = Look.Font.Card })
	return h
end

export type WindowLook = {
	Head: string,
	Body: string?, -- nothing: dark glass
	High: number, -- of the head
	Icon: string?,
	IconBox: Box?,
	Center: boolean?, -- title in the middle
	Warm: boolean?, -- orange close button
	NoClose: boolean?,
	Size: number?, -- of the title
}

-- A window: black line, colored head with its pattern, body. Returns the window and the frame for its content.
function Kit.window(parent: Instance?, title: string, b: Box, w: WindowLook): (any, any)
	local wide, tall, high = b[3], b[4], w.High
	local win = Kit.box(parent, b, { Name = title })
	local back = Kit.box(win, { 0, 0, wide, tall }, { Name = "Back", BackgroundTransparency = 0, Active = true })
	Kit.round(back, 11)
	Kit.line(back, 3)
	Kit.shade(back, { Blur = 26, Clear = 0.55, Down = 8, Grow = 2 })
	if w.Body then
		local body = (Look.Body :: any)[w.Body]
		Kit.gradient(back, body.Fill)
		Kit.pattern(
			back,
			"Marks",
			0.72,
			{ Position = UDim2.fromOffset(6, high + 8), Size = UDim2.new(1, -12, 1, -high - 14) }
		)
		Kit.rim(back, 3, body.Rim, 11, { 0.6, 0.2, 0 })
	else
		back.BackgroundColor3, back.BackgroundTransparency = Color3.fromHex("060A08"), 0.16
	end
	local h = (Look.Head :: any)[w.Head]
	if h.Glow then -- the head throws its light on the body
		local light = Kit.box(win, { 0, high + 3, wide, 44 }, { Name = "Under", ClipsDescendants = true })
		Kit.glow(light, { wide * 0.24, -14, wide * 0.52, 12 }, h.Glow, 0.1, 26)
	end
	local foot = Kit.box(
		win,
		{ 0, 0, wide, high },
		{ Name = "HeadFoot", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex(h.Foot), ZIndex = 2 }
	)
	Kit.round(foot, 11)
	Kit.line(foot, 3)
	local head = Kit.box(
		win,
		{ 0, 0, wide, high - (if h.Shine then 7 else 0) },
		{ Name = "Head", BackgroundTransparency = 0, ZIndex = 3 }
	)
	Kit.round(head, 11)
	Kit.gradient(head, h.Fill, if h.Side then 0 else 90)
	Kit.pattern(head, h.Tile, if h.Tile == "Waves" then 0.86 elseif h.Tile == "Marks" then 0.88 else 0.8)
	if h.Shine then
		Kit.rim(head, 3, h.Shine, 11, { 1, 0.8, 0 })
	end
	local left = if w.Icon then 56 else 13
	Kit.words(head, title, if w.Center then { 0, -1, wide, high - 4 } else { left, -1, wide - 80, high - 4 }, {
		Size = w.Size or 58,
		Line = h.Line,
		Align = if w.Center then "Center" else "Left",
	})
	if w.Icon then
		Kit.picture(win, w.Icon, w.IconBox or { -33, -20, 84, 84 }, { Name = "Icon", ZIndex = 8 })
	end
	if not w.NoClose then
		local s = math.min(high - 15, 57)
		local x = Kit.button(
			win,
			if w.Warm then "CloseWarm" else "Close",
			{ wide - s - 9, (high - 4 - s) / 2, s, s },
			"X",
			s * 0.86
		)
		x.Name = "Close"
		x:SetAttribute("Close", true)
	end
	return win, Kit.box(win, { 0, high + 3, wide, tall - high - 3 }, { Name = "Content", ZIndex = 2 })
end

-- A dark sunken box with a grey or colored edge
function Kit.well(parent: Instance?, b: Box, edge: string?, thick: number?): any
	local w = Kit.box(parent, b, { Name = "Well", BackgroundTransparency = 0 })
	Kit.round(w, 11)
	Kit.gradient(w, Look.Well.Fill)
	Kit.pattern(w, "Marks", 0.72)
	Kit.line(w, 3, Look.Well.Line).Name = "Out"
	local line = Kit.line(w, thick or 3, edge or "FFFFFF", true)
	line.Name = "Edge"
	if not edge then
		Kit.gradient(line, Look.Well.Edge)
	end
	Kit.shade(w, { Blur = 14, Clear = 0.45, Down = 2, Inside = true })
	return w
end

function Kit.scroll(parent: Instance?, b: Box, tall: number): any
	return new("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(b[1], b[2]),
		Size = UDim2.fromOffset(b[3], b[4]),
		CanvasSize = UDim2.fromOffset(0, tall),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Color3.fromHex("8C9098"),
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 2,
	}, parent)
end

export type Item = { Picture: string, Name: string?, Rarity: string, Rate: string?, Found: boolean?, Count: string? }

-- An item in its rarity color. Not found yet: black shape and ???.
function Kit.tile(parent: Instance?, b: Box, item: Item): any
	local r = (Look.Rarity :: any)[item.Rarity]
	local found = item.Found ~= false
	local wide, high = b[3], b[4]
	local hit = Kit.appear(Kit.hit(parent, item.Name or item.Picture, b))
	local facts: Props =
		{ Press = true, Item = item.Picture, Rarity = item.Rarity, Rate = item.Rate or "", Found = found }
	for k, v in facts do
		hit:SetAttribute(k, v)
	end
	Kit.round(hit, 16)
	Kit.gradient(hit, r.Fill, if #r.Fill > 2 then 45 else 60)
	Kit.line(hit, 3).Name = "Out"
	local edge = Kit.box(hit, { 0, 0, wide, high }, { Name = "Edge", ZIndex = 3 })
	Kit.round(edge, 16)
	Kit.gradient(Kit.line(edge, 5, "FFFFFF", true), r.Edge, if #r.Edge > 2 then 45 else 20)
	local s = math.min(wide, high) * (if found then 0.76 else 0.62)
	Kit.picture(hit, item.Picture, { (wide - s) / 2, (high - s) / 2 + high * 0.06, s, s }, {
		Name = "Picture",
		ImageColor3 = if found then Color3.new(1, 1, 1) else Color3.new(0, 0, 0),
		ImageTransparency = if found then 0 else 0.45,
		ZIndex = 2,
	})
	Kit.words(
		hit,
		if found then item.Name or "" else "???",
		{ 0, high * 0.05, wide, high * 0.2 },
		{ Size = high * 0.17 }
	)
	if item.Count then
		Kit.words(hit, item.Count, { 0, high * 0.74, wide - 11, high * 0.2 }, { Size = high * 0.19, Align = "Right" }).Name =
			"Count"
	end
	return hit
end

-- Rounded bar with words, full from 0 to 1
function Kit.bar(parent: Instance?, b: Box, text: string, full: number, edge: { string }, fill: { string }): any
	local bar = Kit.box(parent, b, { Name = "Bar", BackgroundTransparency = 0 })
	Kit.round(bar, b[4] / 2)
	Kit.gradient(bar, fill)
	local part = Kit.box(
		bar,
		{ 0, 0, 0, 0 },
		{ Name = "Full", Size = UDim2.fromScale(full, 1), BackgroundTransparency = 0, Visible = full > 0 }
	)
	Kit.round(part, b[4] / 2)
	Kit.gradient(part, edge, 90, { 0.4, 0.4 })
	Kit.pattern(bar, "Diamonds", 0.8, { Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(15, 0) })
	Kit.gradient(Kit.line(bar, 3, "FFFFFF", true), edge)
	Kit.words(bar, text, { 0, 0, b[3], b[4] - 2 }, { Size = 35, Font = Look.Font.Card })
	return bar
end

-- A line of the settings
function Kit.setting(parent: Instance?, b: Box, text: string): any
	local row = Kit.appear(Kit.box(parent, b, { Name = text, BackgroundTransparency = 0 }))
	Kit.round(row, 11)
	Kit.gradient(row, Look.Row.Fill)
	Kit.line(row, 3)
	Kit.pattern(row, "Marks", 0.8)
	Kit.rim(row, 3, Look.Row.Rim, 11, { 0, 0.7, 1 })
	Kit.words(row, text, { 11, 0, 400, b[4] - 4 }, { Size = 54, Align = "Left" })
	return row
end

function Kit.slider(parent: Instance?, b: Box, value: number): any
	local bar = Kit.hit(parent, "Slider", b, { ZIndex = 5 })
	bar:SetAttribute("Slider", value)
	Kit.round(bar, 5)
	Kit.gradient(bar, { "807D3E", "80642B", "804C0A" })
	Kit.line(bar, 3)
	local full = Kit.box(
		bar,
		{ 0, 0, 0, 0 },
		{ Name = "Full", Size = UDim2.fromScale(value, 1), BackgroundTransparency = 0 }
	)
	Kit.round(full, 5)
	Kit.gradient(full, { "FFF87C", "FFCB56", "FF9612" })
	local knob = Kit.box(bar, { 0, 0, 0, 0 }, {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(value, 0.5),
		Size = UDim2.fromOffset(42, 42),
		BackgroundTransparency = 0,
		ZIndex = 6,
	})
	Kit.round(knob, 6)
	Kit.gradient(knob, { "ABAEB0", "FFFFFF", "AAADAF" })
	Kit.line(knob, 3)
	return bar
end

Kit.Knob = { On = { "D2FF22", "A2EE24", "45D823" }, Off = { "FF8A78", "F0402F", "B81412" } }

function Kit.toggle(parent: Instance?, b: Box, on: boolean): any
	local hit = Kit.hit(parent, "Toggle", b, { ZIndex = 5 })
	hit:SetAttribute("Toggle", on)
	Kit.round(hit, 10)
	Kit.gradient(hit, { "424D57", "5B6B7A", "444F59" })
	Kit.line(hit, 3)
	local knob = Kit.box(hit, { 0, 0, 0, 0 }, {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(if on then 0.735 else 0.265, 0.5),
		Size = UDim2.new(0.46, 0, 1, -14),
		BackgroundTransparency = 0,
		ZIndex = 6,
	})
	Kit.round(knob, 6)
	Kit.gradient(knob, if on then Kit.Knob.On else Kit.Knob.Off)
	Kit.line(knob, 3)
	Kit.words(hit, if on then "ON" else "OFF", { -92, 0, 82, b[4] - 2 }, { Size = 50, Align = "Right" }).Name = "State"
	return hit
end

-- Square button of the HUD: picture, and the name at the bottom
function Kit.hudButton(parent: Instance?, b: Box, fill: { string }, picture: string, name: string?, over: Box?): any
	local hit = Kit.hit(parent, name or picture, b)
	hit:SetAttribute("Press", true)
	Kit.round(hit, 9)
	Kit.gradient(hit, fill)
	Kit.line(hit, 3)
	Kit.rim(hit, 5, "FFFFFF", 9, { 0.82, 0.75, 0.55 })
	local o = over or { b[3] * 0.1, b[4] * 0.04, b[3] * 0.8, b[3] * 0.8 }
	Kit.picture(hit, picture, o, { Name = "Picture", ZIndex = 5 })
	if name then
		Kit.words(hit, name, { 0, b[4] - 36, b[3], 32 }, { Size = 32 }).ZIndex = 6
	end
	return hit
end

-- Red dot with a number or a sign
function Kit.badge(parent: Instance?, x: number, y: number, text: string): any
	local d = Kit.box(
		parent,
		{ x, y, 30, 30 },
		{ Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0, ZIndex = 9 }
	)
	Kit.round(d, 15)
	Kit.gradient(d, { "FF3B3B", "C80010" })
	Kit.line(d, 3, "3A0508")
	Kit.words(d, text, { 0, 0, 30, 28 }, { Size = 28 })
	d:SetAttribute("Pulse", true)
	return d
end

-- Dark see-through strip that fades out at both ends, for words over the world
function Kit.strip(parent: Instance?, b: Box, clear: number?): any
	local s = Kit.box(parent, b, { Name = "Strip", BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0) })
	local c = clear or 0.62
	Kit.gradient(s, nil, 0, { 1, c, c, 1 })
	return s
end

return Kit
