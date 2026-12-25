--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Screens: every screen of the style, built from Kit and filled with Demo. Each function gives back one ScreenGui.
-- Attributes tell Live what a thing does: Open = "Shop", Panel = "Mount", Close, Press, Toggle, Slider, Jump. Motion.Loops has the endless ones: Spin, Pulse, Bob ...
local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Screens = {}
local T, F = Look.Text, Look.Font

-- Root is scaled by Live, so everything in it can be placed in pixels of a screen 1040 high.
local function gui(name: string, order: number, shown: boolean, safe: boolean?): (any, any)
	local g = Kit.new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		DisplayOrder = order,
		Enabled = shown,
		ScreenInsets = if safe then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.None,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = Kit.box(g, { 0, 0, 0, 0 }, { Name = "Root", Size = UDim2.fromScale(1, 1) })
	Kit.new("UIScale", { Name = "Fit" }, root)
	return g, root
end

-- A window in the middle of its own screen, with a dark layer behind it
local function middle(name: string, wide: number, tall: number, w: any): (any, any, any)
	local g, root = gui(name, 20, false)
	g:SetAttribute("Window", true)
	local dim = Kit.new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, g)
	dim:SetAttribute("Close", true)
	local win, content = Kit.window(root, name, { 0, 0, wide, tall }, w)
	win.Name = "Window"
	win.AnchorPoint, win.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 8)
	Kit.new("UIScale", { Name = "Pop" }, win)
	return g, win, content
end

-- Hangs a box on an edge of the screen. ax, ay: 0 left or top, 1 right or bottom.
local function hang(
	parent: any,
	name: string,
	ax: number,
	ay: number,
	x: number,
	y: number,
	wide: number,
	tall: number
): any
	return Kit.box(parent, { 0, 0, wide, tall }, {
		Name = name,
		AnchorPoint = Vector2.new(ax, ay),
		Position = UDim2.new(ax, x, ay, y),
	})
end

function Screens.Hud(): any
	local g, root = gui("Hud", 5, true, true)
	-- left buttons
	local left = hang(root, "Left", 0, 0.5, 12, 6, 104, 368)
	local shop = Kit.hudButton(left, { 0, 0, 100, 100 }, { "FFFFFF", "FFFFFF" }, "Cart", "Shop", { 14, 12, 74, 74 })
	shop.UIGradient:Destroy()
	Kit.round(Kit.picture(shop, "Rainbow", { 0, 0, 100, 100 }, { ZIndex = 1 }), 9)
	Kit.picture(
		shop,
		"Rays",
		{ 50, 50, 140, 140 },
		{ AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0.45, ZIndex = 2 }
	)
		:SetAttribute("Spin", 12)
	shop:SetAttribute("Open", "Shop")
	Kit.badge(shop, 93, 8, "!")
	local index = Kit.hudButton(
		left,
		{ 0, 113, 100, 100 },
		{ "4F86A6", "22A5D6", "10C2FF" },
		"Book",
		"Index",
		{ 13, 7, 74, 74 }
	)
	index:SetAttribute("Open", "Index")
	local ride = Kit.hudButton(
		left,
		{ 0, 226, 100, 67 },
		{ "B45CB8", "9A4FDC", "7E3BFA" },
		"Saddle",
		nil,
		{ 19, 2, 76, 76 }
	)
	Kit.words(ride, "Ride", { 1, 50, 70, 34 }, { Size = 32, Align = "Left" }).ZIndex = 6
	ride:SetAttribute("Panel", "Mount")
	Kit.picture(left, "Bolt", { 6, 308, 44, 48 })
	Kit.words(left, Demo.Level, { 60, 308, 120, 48 }, { Size = 46, Fill = T.Gold, Font = F.WideItalic, Align = "Left" }).Name =
		"Level"

	local stats = hang(root, "Stats", 0, 1, 10, -8, 300, 134)
	Kit.picture(stats, "Power", { 0, 0, 62, 62 }, { Name = "Icon Power" })
	Kit.words(
		stats,
		Demo.Power,
		{ 72, 0, 220, 62 },
		{ Size = 58, Thick = 4, Fill = T.Blood, Font = F.WideItalic, Align = "Left" }
	).Name =
		"Power"
	Kit.picture(stats, "Cash", { 0, 66, 62, 62 }, { Name = "Icon Cash" })
	Kit.words(
		stats,
		Demo.Cash,
		{ 70, 66, 220, 62 },
		{ Size = 58, Thick = 4, Fill = { "C6FF3A", "4BE84B" }, Font = F.WideItalic, Align = "Left", Line = "12330A" }
	).Name =
		"Cash"

	local goal = hang(root, "Goal", 0.5, 0, 0, 208, 640, 62)
	Kit.strip(goal, { 0, 0, 640, 62 }, 0.78)
	Kit.words(goal, Demo.Goal, { 0, 0, 640, 62 }, { Size = 58, Font = F.Wide })

	local right = hang(root, "Right", 1, 0.5, -13, 4, 82, 176)
	local eggs = Kit.hudButton(right, { 0, 0, 82, 82 }, { "C8473F", "E03A34", "F2453C" }, "Egg", nil, { 11, 9, 62, 62 })
	eggs:SetAttribute("Panel", "Eggs")
	Kit.badge(eggs, 9, 74, tostring(#Demo.Growing))
	Kit.hudButton(right, { 0, 94, 82, 82 }, { "D99A2E", "EFB03A", "FFC24A" }, "Fence", nil, { 11, 10, 62, 62 })
		:SetAttribute("Panel", "Active")

	local night = hang(root, "Night", 1, 1, -30, -14, 330, 62)
	Kit.strip(night, { -40, 0, 400, 62 }, 0.72)
	Kit.picture(night, "Moon", { 32, 1, 60, 60 })
	Kit.words(
		night,
		Demo.Night,
		{ 0, 0, 330, 60 },
		{ Size = 66, Fill = T.Cloud, Line = "172A45", Font = F.TitleItalic, Align = "Right" }
	).Name =
		"Time"

	-- round buttons beside the ones Roblox has at the top
	local top = Kit.box(g, { 212, 10, 100, 44 }, { Name = "Top" })
	for i, d in { { "Fence", "Backpack" }, { "Gear", "Settings" }, { "Gift", "Free Gift!" } } do
		local b = Kit.hit(
			top,
			d[2],
			{ (i - 1) * 52, 0, 44, 44 },
			{ BackgroundColor3 = Color3.fromHex("121215"), BackgroundTransparency = 0.08 }
		)
		Kit.round(b, 22)
		Kit.picture(b, if i == 1 then "Paw" else d[1], { 9, 9, 26, 26 })
		b:SetAttribute("Press", true)
		b:SetAttribute(if i == 1 then "Bag" else "Open", d[2])
	end
	return g
end

local function slot(parent: any, x: number, key: string, item: string?): any
	local s = Kit.hit(parent, key, { x, 0, 86, 86 })
	s:SetAttribute("Slot", key)
	Kit.round(s, 9)
	Kit.gradient(s, { "33373F", "252931" })
	Kit.line(s, 3)
	local rim = Kit.box(s, { 0, 0, 86, 86 }, { Name = "Edge", ZIndex = 3 })
	Kit.round(rim, 9)
	Kit.gradient(Kit.line(rim, 3, "FFFFFF", true), { "C6DAFF", "93A7D0" }, 20)
	if item then
		Kit.picture(s, item, { 12, 12, 62, 62 }, { ZIndex = 2 })
	end
	Kit.words(s, key, { 7, 2, 30, 22 }, { Size = 22, Align = "Left" })
	return s
end

function Screens.Backpack(): any
	local g, root = gui("Backpack", 8, true, true)
	local bar = hang(root, "Hotbar", 0.5, 1, 0, -12, 972, 86)
	Kit.new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
	}, bar)
	for i = 1, 10 do
		local s = slot(bar, 0, tostring(i % 10), if i == 1 then Demo.Tool else nil)
		s.LayoutOrder, s.Visible = i, i == 1 -- empty ones show while the backpack is open
		s:SetAttribute("Full", i == 1)
		s:SetAttribute("Press", true)
	end

	local bag = hang(root, "Bag", 0.5, 1, 0, -112, 980, 436)
	bag.Visible = false
	local back = Kit.box(
		bag,
		{ 0, 0, 980, 436 },
		{ Name = "Back", BackgroundTransparency = 0.35, BackgroundColor3 = Color3.new(0, 0, 0), Active = true }
	)
	Kit.round(back, 12)
	Kit.line(back, 3)
	local hint = Kit.box(
		bag,
		{ 588, -62, 392, 50 },
		{ Name = "Hint", BackgroundTransparency = 0.35, BackgroundColor3 = Color3.new(0, 0, 0) }
	)
	Kit.round(hint, 12)
	Kit.line(hint, 3)
	local words = Kit.row(hint, { 0, 0, 392, 48 }, 8)
	Kit.fit(Kit.words(words, "Use", { 0, 0, 0, 48 }, { Size = 33 }))
	local key = Kit.box(words, { 0, 0, 34, 34 }, { Name = "Key", BackgroundTransparency = 0, LayoutOrder = 1 })
	Kit.round(key, 7)
	Kit.gradient(key, { "FFFFFF", "C9D2E2" })
	Kit.line(key, 2)
	Kit.words(key, "B", { 0, 0, 34, 32 }, { Size = 28 })
	Kit.fit(Kit.words(words, "to close the Backpack", { 0, 0, 0, 48 }, { Size = 33 })).LayoutOrder = 2

	for i, d in { { "All", "Paw", "Egg" }, { "Pets", "PawDark" }, { "Eggs", "Egg" } } do
		local t = Kit.hit(
			bag,
			d[1],
			{ -94, (i - 1) * 94, 82, 82 },
			{ BackgroundTransparency = 0.35, BackgroundColor3 = Color3.new(0, 0, 0) }
		)
		t:SetAttribute("Filter", d[1])
		t:SetAttribute("Press", true)
		Kit.round(t, 9)
		Kit.line(t, 3, if i == 1 then "FFFFFF" else nil)
		local clip = Kit.box(t, { 0, 0, 82, 82 }, { Name = "Clip", ClipsDescendants = true })
		if d[3] then
			Kit.picture(clip, d[3], { 32, 14, 66, 66 })
			Kit.picture(clip, d[2], { 8, 34, 60, 60 })
		else
			Kit.picture(clip, d[2], { 14, 18, 74, 74 })
		end
		Kit.words(t, d[1], { 6, 2, 70, 26 }, { Size = 25, Align = "Left" })
	end

	local fav = Kit.hit(
		bag,
		"Favorite",
		{ 14, 14, 152, 30 },
		{ BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 3 }
	)
	fav:SetAttribute("Press", true)
	Kit.round(fav, 15)
	Kit.line(fav, 3)
	Kit.words(fav, "Favorite", { 24, 0, 80, 28 }, { Size = 25, Align = "Left" })
	Kit.picture(fav, "Star", { 107, 2, 26, 26 })
	local shrink = Kit.hit(
		bag,
		"Shrink",
		{ 728, 14, 30, 30 },
		{ BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("4A4D50"), ZIndex = 3 }
	)
	shrink:SetAttribute("Bag", "Backpack")
	shrink:SetAttribute("Press", true)
	Kit.round(shrink, 7)
	Kit.line(shrink, 3)
	Kit.picture(shrink, "Shrink", { 4, 4, 22, 22 })
	local find = Kit.box(
		bag,
		{ 772, 14, 194, 30 },
		{ Name = "Find", BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 3 }
	)
	Kit.round(find, 7)
	Kit.line(find, 3)
	Kit.new("TextBox", {
		Name = "Input",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(150, 30),
		FontFace = F.Title,
		Text = "",
		PlaceholderText = "Search...",
		PlaceholderColor3 = Color3.fromHex("A9B0A4"),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 22,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, find)
	Kit.picture(find, "Lens", { 168, 4, 22, 22 }, { ImageTransparency = 0.3 })
	local list = Kit.scroll(bag, { 12, 58, 960, 368 }, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(142, 136),
		CellPadding = UDim2.fromOffset(14, 14),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	Kit.new(
		"UIPadding",
		{ PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) },
		list
	)
	for i, item in Demo.Bag do
		local t = Kit.tile(list, { 0, 0, 142, 136 }, item :: any)
		t.LayoutOrder = i
		t:SetAttribute("Kind", item.Kind)
	end
	return g
end

function Screens.Shop(): any
	local g, win, body = middle("Shop", 1014, 676, {
		Head = "Magenta",
		High = 88,
		Center = true,
		Warm = true,
		Icon = "Cart",
		IconBox = { -36, -28, 134, 134 },
		Size = 72,
	})
	win.Head.Words.Text = "SHOP"
	local s = Kit.scroll(body, { 0, 0, 1012, 584 }, 1990)
	local y = 14
	local jumps = {}

	jumps.Passes = y
	Kit.heading(s, "PASSES", { 0, y, 1014, 80 }, T.Sky)
	y += 94
	for i, p in Demo.Passes do
		local c = Kit.card(s, p.Card, { 24 + (i - 1) * 497, y, 470, 212 }, { 105, 100, 620 })
		Kit.picture(c.Face, p.Picture, { 18, 14, 176, 176 }, { ZIndex = 5 }):SetAttribute("Bob", i)
		Kit.words(
			c.Face,
			"2x",
			{ 12, 98, 110, 90 },
			{ Size = 82, Fill = p.Times, Line = p.TimesLine, Font = F.WideItalic }
		).Rotation =
			-6
		Kit.words(
			c.Face,
			p.Title,
			{ 0, 6, 455, 54 },
			{ Size = 52, Fill = T.Gold, Line = "4A2A00", Font = F.Card, Align = "Right" }
		)
		Kit.words(c.Face, p.Text, { 0, 56, 455, 70 }, { Size = 36, Font = F.Card, Align = "Right" })
		Kit.price(c, { 272, 184, 176, 50 }, p.Price)
	end
	y += 252

	jumps.Power = y
	Kit.heading(s, "POWER", { 0, y, 1014, 80 }, T.Rose)
	y += 90
	local d = Kit.card(s, "Aqua", { 24, y, 967, 262 }, nil, "Streaks")
	local title = Kit.row(d.Face, { 0, 10, 967, 60 }, 14)
	Kit.fit(Kit.words(title, "DOUBLE", { 0, 0, 0, 60 }, { Size = 64, Fill = T.Pink, Line = "5A1450", Font = F.Card }))
	Kit.fit(Kit.words(title, "Your Power", { 0, 0, 0, 60 }, { Size = 64, Font = F.Card })).LayoutOrder = 1
	local clip = Kit.box(d.Face, { 5, 5, 400, 244 }, { Name = "Cut", ClipsDescendants = true, ZIndex = 3 })
	Kit.picture(clip, "Power", { -12, 86, 254, 254 }):SetAttribute("Spin", 14)
	Kit.words(d.Face, "x1", { 310, 90, 130, 110 }, { Size = 110, Fill = T.Silver, Line = "2C3350", Font = F.Card })
	Kit.picture(d.Face, "ArrowRight", { 437, 100, 92, 92 }, { ZIndex = 5 }):SetAttribute("Nudge", true)
	Kit.words(d.Face, "x2", { 530, 90, 140, 110 }, { Size = 110, Fill = T.Sun, Line = "5A3300", Font = F.Card })
	Kit.price(d, { 776, 170, 180, 70 }, 3)
	y += 288

	local u = Kit.card(s, "Mint", { 24, y, 967, 292 }, nil, "Diamonds")
	title = Kit.row(u.Face, { 0, 12, 967, 66 }, 14)
	Kit.fit(
		Kit.words(
			title,
			"UPGRADE",
			{ 0, 0, 0, 66 },
			{ Size = 68, Fill = T.Rainbow, Turn = 0, Line = "14323A", Font = F.Card }
		)
	)
	Kit.fit(Kit.words(title, "YOUR PLOT!", { 0, 0, 0, 66 }, { Size = 68, Font = F.Card })).LayoutOrder = 1
	Kit.picture(u.Face, "Fence", { 176, 100, 150, 150 }, { ZIndex = 5 })
	Kit.picture(u.Face, "ArrowRight", { 432, 122, 104, 104 }, { ZIndex = 5 }):SetAttribute("Nudge", true)
	for i, x in { 566, 640, 714 } do
		Kit.picture(u.Face, "Fence", { x, 96 - i % 2 * 6, 160, 160 }, { ZIndex = 5 })
	end
	Kit.price(u, { 776, 206, 180, 70 }, 99)
	y += 318

	-- two shelves of the same shape
	for shelf, k in
		{ { "Power", "Fire", "PowerPictures", T.Ice, "22365A" }, { "Cash", "Lime", "CashPictures", T.Gold, "4A2A00" } } :: { any }
	do
		if shelf == 2 then
			jumps.Cash = y
			Kit.heading(s, "CASH", { 0, y, 1014, 80 }, T.Lime)
			y += 92
		end
		local pictures = (Demo :: any)[k[3]]
		for i, p in Demo.Packs :: { any } do
			local words = p[1] .. " " .. k[1]
			if i <= 4 then
				local c = Kit.card(s, k[2], { 24 + (i - 1) * 248, y, 223, 184 }, { 106, 92, 380 })
				Kit.picture(c.Face, pictures[i], { 49, 38, 126, 126 }, { ZIndex = 5 })
				Kit.words(c.Face, words, { 0, 6, 223, 42 }, { Size = 37, Fill = k[4], Line = k[5], Font = F.Card })
				Kit.price(c, { 30, 156, 163, 46 }, p[2])
			else
				local c = Kit.card(s, k[2], { 24 + (i - 5) * 495, y + 230, 471, 184 }, { 120, 100, 520 })
				Kit.picture(c.Face, pictures[i], { 34, -2, 184, 184 }, { ZIndex = 5 })
				Kit.words(
					c.Face,
					words,
					{ 0, 10, 454, 58 },
					{ Size = 56, Fill = k[4], Line = k[5], Font = F.Card, Align = "Right" }
				)
				Kit.price(c, { 288, 156, 163, 46 }, p[2])
			end
		end
		y += 440
	end
	s.CanvasSize = UDim2.fromOffset(0, y)

	for i, t in { { "Passes", "Ticket" }, { "Power", "PowerBag" }, { "Cash", "CashBag" } } do
		local b = Kit.hit(win, t[1], { 1034, 88 + (i - 1) * 123, 104, 112 }, { BackgroundTransparency = 1 })
		Kit.picture(b, t[2], { 0, 0, 104, 104 })
		Kit.words(b, t[1], { -20, 76, 144, 34 }, { Size = 31 })
		b:SetAttribute("Press", true)
		b:SetAttribute("Jump", jumps[t[1]])
	end
	return g
end

function Screens.Index(): any
	local g, _, body = middle("Index", 1084, 676, { Head = "Blue", Body = "Slate", High = 70, Icon = "Book" })
	local well = Kit.well(body, { 13, 13, 696, 482 })
	local s = Kit.scroll(well, { 4, 4, 690, 474 }, 0)
	local y, found, all = 9, 0, 0
	for _, w in Demo.Worlds do
		local look = (Look.Banner :: any)[w.Banner]
		local have = 0
		for _, p in w.Pets :: { any } do
			have += if p.Found == false then 0 else 1
		end
		found += have
		all += #w.Pets
		local part = Kit.box(s, { 8, y, 670, 466 }, { Name = w.Name })
		Kit.round(part, 12)
		Kit.line(part, 3, look.Edge, true)
		local banner = Kit.box(part, { 0, 0, 670, 60 }, { Name = "Banner", BackgroundTransparency = 0 })
		Kit.round(banner, 12)
		Kit.gradient(banner, look.Fill)
		Kit.pattern(banner, "Diamonds", 0.8)
		Kit.line(banner, 3, look.Edge, true)
		Kit.words(
			banner,
			w.Name,
			{ 0, 0, 670, 56 },
			{ Size = 50, Fill = look.Text, Line = look.Line, Font = F.TitleItalic }
		)
		for i, p in w.Pets do
			Kit.tile(part, { 11 + (i - 1) % 4 * 165, 86 + (i - 1) // 4 * 165, 148, 142 }, p :: any)
				:SetAttribute("Pick", true)
		end
		Kit.bar(
			part,
			{ 64, 408, 594, 46 },
			`Discovered: {have}/{#w.Pets}`,
			have / #w.Pets,
			{ "C9FF1E", "7DDB12" },
			{ "4E6410", "2E4A0C" }
		)
		local egg = Kit.box(part, { 8, 400, 62, 60 }, { Name = "Egg", BackgroundTransparency = 0, ZIndex = 3 })
		Kit.round(egg, 10)
		Kit.gradient(egg, { "3A404C", "242932" })
		Kit.line(egg, 3, "B9CCF2")
		Kit.picture(egg, w.Egg, { 4, 3, 54, 54 })
		y += 484
	end
	s.CanvasSize = UDim2.fromOffset(0, y)
	Kit.bar(
		body,
		{ 38, 522, 452, 54 },
		`Discovered: {found}/{all}`,
		found / all,
		{ "00F0FF", "009CFF" },
		{ "007880", "004F82" }
	).Name =
		"Total"
	Kit.button(body, "Grey", { 506, 520, 200, 57 }, "Claimed!", 46)

	local pick = Demo.Worlds[1].Pets[1]
	local show = Kit.well(body, { 725, 15, 344, 312 }, "FFFFFF", 6)
	show.Name = "Show"
	show.UIGradient.Color = Kit.colors({ "24272D", "1A1C20" })
	Kit.gradient(show.Edge, Look.Rarity.Common.Edge, 20)
	Kit.words(show, pick.Name, { 18, 12, 310, 52 }, { Size = 56, Align = "Left" }).Name = "Title"
	Kit.words(show, pick.Rarity, { 18, 60, 310, 36 }, { Size = 37, Fill = Look.Rarity.Common.Edge, Align = "Left" }).Name =
		"Rarity"
	Kit.glow(show, { 122, 118, 100, 100 }, "C6DAFF", 0.72, 70)
	Kit.picture(show, pick.Picture, { 82, 78, 180, 180 }, { Name = "Picture" }):SetAttribute("Bob", 1)
	Kit.words(show, pick.Rate .. "/s", { 0, 250, 344, 50 }, { Size = 48, Fill = T.Lime, Font = F.Wide }).Name = "Rate"

	local gifts = Kit.well(body, { 725, 341, 344, 246 })
	gifts.Name = "Rewards"
	Kit.words(gifts, "Rewards:", { 13, 8, 300, 42 }, { Size = 40, Fill = T.Sun, Align = "Left" })
	for i, r in { { "Cash", "x250" }, { "Power", "x25" } } do
		local b = Kit.box(gifts, { 76 + (i - 1) * 106, 54, 88, 88 }, { Name = r[1], BackgroundTransparency = 0 })
		Kit.round(b, 7)
		Kit.gradient(b, { "68F809", "2BA526" })
		Kit.line(b, 3, "0B3A0C")
		Kit.pattern(b, "Marks", 0.86)
		Kit.rim(b, 4, "63C95A", 7, { 1, 0.6, 0 })
		Kit.picture(b, r[1], { 9, 4, 70, 70 }, { ZIndex = 5 })
		Kit.words(b, r[2], { 0, 56, 88, 30 }, { Size = 28 }).ZIndex = 6
	end
	Kit.button(gifts, "Green", { 58, 165, 228, 64 }, "Claim", 50):SetAttribute("Claim", true)
	return g
end

function Screens.Sell(): any
	local g, win, body = middle(
		"Sell",
		1118,
		676,
		{ Head = "Blue", Body = "Slate", High = 70, Icon = "Cash", IconBox = { -42, -22, 92, 92 } }
	)
	for i, t in { "Pets", "Eggs" } do
		local b = Kit.button(win, if i == 1 then "Green" else "GreenOff", { 393 + (i - 1) * 172, 10, 156, 46 }, t, 32)
		b:SetAttribute("SellTab", t)
		local cut = Kit.box(b, { 0, 0, 60, 46 }, { Name = "Cut", ClipsDescendants = true, ZIndex = 2 })
		Kit.picture(cut, if i == 1 then "Paw" else "Egg", { 2, 4, 48, 48 }, { ImageTransparency = 0.35 })
	end
	local sort = Kit.well(body, { 21, 19, 246, 428 })
	Kit.words(sort, "Sort By:", { 0, 10, 246, 44 }, { Size = 36, Font = F.Wide })
	for i, k in
		{
			{ "Weight", "Grey", "ArrowDown", 66 },
			{ "Value", "Green", "ArrowDown", 141 },
			{ "Select All", "Green", "Check", 237 },
		} :: { any }
	do
		local b = Kit.button(sort, k[2], { 15, k[4], 216, 60 })
		b.Name = k[1]
		b:SetAttribute("Sort", k[1])
		Kit.picture(b, k[3], { 10, 7, 46, 46 }, { ZIndex = 5 })
		Kit.words(
			b,
			k[1],
			{ 58, 0, 154, 58 },
			{ Size = if i == 3 then 38 else 40, Line = (Look.Button :: any)[k[2]].Line }
		)
	end
	Kit.round(
		Kit.box(
			sort,
			{ 24, 215, 198, 7 },
			{ Name = "Split", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("4B4D52"), ZIndex = 3 }
		),
		3
	)

	local s = Kit.scroll(body, { 282, 18, 822, 430 }, 0)
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(148, 142),
		CellPadding = UDim2.fromOffset(12, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, s)
	Kit.new(
		"UIPadding",
		{ PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) },
		s
	)
	for i, item in Demo.Bag do
		local t = Kit.tile(s, { 0, 0, 148, 142 }, item :: any)
		t.LayoutOrder, t.Visible = -item.Value, item.Kind == "Pets"
		t:SetAttribute("Kind", item.Kind)
		t:SetAttribute("Value", item.Value)
		t:SetAttribute("Weight", i)
		t:SetAttribute("Select", false)
	end

	local foot = Kit.well(body, { 21, 470, 1074, 114 })
	foot.Name = "Total"
	foot.ClipsDescendants = true
	Kit.glow(foot, { 340, 26, 340, 62 }, "3C9A17", 0.1, 60)
	Kit.words(foot, "Total Value:", { 18, 0, 420, 110 }, { Size = 56, Font = F.Wide, Align = "Left" })
	local sum = Kit.row(foot, { 380, 0, 280, 110 }, 10)
	Kit.picture(sum, "Cash", { 0, 0, 62, 62 })
	local n = Kit.fit(Kit.words(sum, "$0", { 0, 0, 0, 110 }, { Size = 58, Font = F.WideItalic }))
	n.Name, n.LayoutOrder = "Sum", 1
	local sell = Kit.button(foot, "Grey", { 818, 23, 232, 66 }, "Sell", 48)
	sell.Name = "SellNow"
	sell:SetAttribute("SellNow", true)
	return g
end

function Screens.Settings(): any
	local g, _, body = middle(
		"Settings",
		710,
		676,
		{ Head = "Blue", Body = "Slate", High = 70, Icon = "Gear", IconBox = { -28, -22, 78, 78 }, Size = 52 }
	)
	Kit.glow(body, { 255, 46, 200, 8 }, "FFFFFF", 0.82, 22)
	Kit.words(body, "General", { 0, 12, 710, 72 }, { Size = 60, Font = F.TitleItalic })
	for i, name in { "Music", "SFX" } do
		Kit.slider(Kit.setting(body, { 13, 97 + (i - 1) * 94, 686, 80 }, name), { 344, 26, 332, 28 }, 0.5)
	end
	for i, name in { "Show My Pets", "Show Other's Pets" } do
		Kit.toggle(Kit.setting(body, { 13, 285 + (i - 1) * 94, 686, 80 }, name), { 518, 12, 146, 54 }, true)
	end
	return g
end

function Screens.Gift(): any
	local g, win, body = middle(
		"Free Gift!",
		948,
		676,
		{ Head = "Blue", Body = "Slate", High = 70, Icon = "Gift", IconBox = { -34, -26, 88, 88 }, Size = 54 }
	)
	-- warm colors instead of the grey body
	local sun = Kit.picture(win, "Sunset", { 0, 0, 948, 676 }, { ZIndex = 1 })
	Kit.round(sun, 11)
	Kit.pattern(sun, "Marks", 0.86)
	local rays = Kit.box(body, { 0, 0, 948, 600 }, { Name = "Light", ClipsDescendants = true, ZIndex = 0 })
	Kit.picture(
		rays,
		"Rays",
		{ 230, 150, 1300, 1300 },
		{ AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0.6 }
	)
		:SetAttribute("Spin", 5)
	Kit.picture(body, "Hero", { 12, -14, 380, 380 }):SetAttribute("Bob", 1)
	Kit.words(body, "~~ LIMITED TIME ~~", { 350, 84, 590, 56 }, { Size = 60, Fill = T.Coral, Font = F.Card })
	local offer = Kit.row(body, { 350, 142, 590, 60 }, 10)
	Kit.fit(
		Kit.words(offer, "1,000 Power", { 0, 0, 0, 60 }, { Size = 60, Fill = { "3DF2FF", "00C8FF" }, Font = F.Card })
	)
	Kit.fit(Kit.words(offer, "+", { 0, 0, 0, 60 }, { Size = 60, Font = F.Card })).LayoutOrder = 1
	Kit.fit(Kit.words(offer, "CAT", { 0, 0, 0, 60 }, { Size = 64, Fill = T.Rainbow, Turn = 0, Font = F.Card })).LayoutOrder =
		2

	for i, step in
		{
			{ "1. Like the game!", "Thumb", "Like" },
			{ "2. Favorite the game!", "Star", "Favorite" },
			{ "3. Join the community!", "Friends", "Join" },
		}
	do
		local c = Kit.appear(
			Kit.box(
				body,
				{ 12 + (i - 1) * 313, 292, 298, 172 },
				{ Name = "Step" .. i, BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(0, 0, 0) }
			)
		)
		Kit.round(c, 11)
		Kit.line(c, 3)
		Kit.words(c, step[1], { 0, 2, 298, 40 }, { Size = 32, Font = F.Card })
		local view = Kit.box(
			c,
			{ 8, 48, 282, 116 },
			{ Name = "View", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("121215") }
		)
		Kit.round(view, 9)
		Kit.line(view, 2.5, "FFFFFF")
		if i == 3 then
			Kit.picture(view, step[2], { 10, 8, 52, 52 })
			Kit.words(view, "Our Community", { 70, 14, 200, 40 }, { Size = 26, Align = "Left", Thick = 0 })
			local join = Kit.box(
				view,
				{ 20, 68, 242, 34 },
				{ Name = "Join", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("335FFF") }
			)
			Kit.round(join, 6)
			Kit.words(join, "Join Community", { 0, 0, 242, 32 }, { Size = 22, Thick = 0 })
			Kit.picture(view, "Swoop", { 226, 22, 60, 60 }, { Rotation = 100, ZIndex = 7 }):SetAttribute("Nudge", true)
		else
			Kit.picture(view, step[2], { 122, 16, 48, 48 })
			Kit.words(view, step[3], { 71, 66, 150, 30 }, { Size = 24, Thick = 0 })
			Kit.picture(view, "Bell", { 206, 20, 38, 38 }, { ImageTransparency = 0.5 })
			Kit.words(view, "Notify", { 175, 66, 100, 30 }, { Size = 20, Thick = 0 }).TextTransparency = 0.45
			Kit.picture(view, "Swoop", { 28, 22, 90, 90 }, { ZIndex = 7 }):SetAttribute("Nudge", true)
		end
	end
	Kit.button(body, "Green", { 324, 500, 300, 76 }, "CLAIM!", 62):SetAttribute("Claim", true)
	return g
end

-- Panels that slide in from the sides
function Screens.Panels(): any
	local g, root = gui("Panels", 10, true, true)
	local function panel(name: string, title: string, head: string, right: boolean): (any, any, any)
		local p = hang(root, name, if right then 1 else 0, 0.5, if right then -10 else 12, 30, 444, 370)
		p.Visible = false
		p:SetAttribute("Slide", if right then 1 else -1)
		local win, body = Kit.window(
			p,
			title,
			{ 0, 0, 444, 370 },
			{ Head = head, Body = "Violet", High = 66, NoClose = true, Size = 52 }
		)
		win.Name = "Window"
		local back = Kit.button(p, "Red", { if right then -72 else 459, 156, 56, 56 })
		back.Name = "Back"
		Kit.picture(back, "Back", { 8, 8, 40, 40 }, { ZIndex = 5, Rotation = if right then 180 else 0 })
		back:SetAttribute("Hide", name)
		return p, win, body
	end

	local mount, _, stable = panel("Mount", "Mount", "Purple", false)
	Kit.button(mount, "Green", { 3, 386, 220, 62 }, "Equip Best", 44)
	for i = 1, 5 do
		local item = Demo.Bag[i]
		Kit.tile(stable, { 14 + (i - 1) % 3 * 142, 14 + (i - 1) // 3 * 142, 130, 128 }, item :: any).Count:Destroy()
	end

	local _, win, rows = panel("Eggs", "Growing Eggs", "Orange", true)
	Kit.button(win, "Green", { 297, 10, 134, 44 }, "Grow All", 34)
	for i, e in Demo.Growing do
		local r = Kit.appear(Kit.well(rows, { 8, 13 + (i - 1) * 79, 428, 70 }, "7A8398"))
		Kit.round(Kit.picture(r, "Spark", { 3, 3, 98, 64 }, { ZIndex = 1, ScaleType = Enum.ScaleType.Crop }), 9)
		r.Spark.ImageTransparency = 0.1
		Kit.picture(r, e[1], { 16, 6, 58, 58 }, { ZIndex = 5 }):SetAttribute("Rock", i)
		Kit.words(r, e[2], { 108, 0, 150, 66 }, { Size = 30, Fill = T.Ice, Align = "Left" })
		Kit.button(r, "Green", { 266, 13, 148, 42 }, "Open", 38)
	end

	local active, awin, team = panel("Active", "2/6 Active", "Purple", true)
	Kit.button(active, "Green", { 222, -84, 218, 62 }, "Equip Best", 44)
	Kit.button(awin, "Green", { 248, 12, 180, 44 }, "+1 Equip [$100k]", 26)
	for i, n in { 5, 4 } do
		Kit.tile(team, { 14 + (i - 1) * 142, 14, 130, 128 }, Demo.Bag[n] :: any).Count:Destroy()
	end
	return g
end

Screens.Order = { "Hud", "Backpack", "Panels", "Shop", "Index", "Sell", "Settings", "Gift" }

-- Puts the screens into StarterGui, to move and recolor them by hand. In the command bar of Studio:
-- require(game.ReplicatedStorage.JellyPop.Screens).edit()
-- Screens that are there already stay as they are.
function Screens.edit()
	local home = game:GetService("StarterGui")
	local view = (workspace :: any).CurrentCamera.ViewportSize
	for _, name in Screens.Order do
		local g = (Screens :: any)[name]()
		if home:FindFirstChild(g.Name) then
			g:Destroy()
			continue
		end
		local s = view.Y / 1040
		g.Root.Fit.Scale, g.Root.Size = s, UDim2.fromScale(1 / s, 1 / s)
		g.Parent = home
	end
end

return Screens
