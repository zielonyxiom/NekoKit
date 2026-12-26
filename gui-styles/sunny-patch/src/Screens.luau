--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Screens: every screen of the style, built from Kit and filled with Demo. Each function gives back one ScreenGui.
-- Attributes tell Live what a thing does: Open = "Shop", Close, Press, Choice, Hex, Slot, Item, Price, Gift. Motion.Loops has the endless ones.
local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Screens = {}
local T, F = Look.Text, Look.Font
local BLACK = Color3.new(0, 0, 0)

local function comma(n: number): string
	local s = string.reverse(string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,"))
	return (string.gsub(s, "^,", ""))
end

local function short(n: number): string
	return if n >= 1e6 then n / 1e6 .. "m$" else n / 1e3 .. "k$"
end

local function clock(n: number): string
	return n // 60 .. "m " .. n % 60 .. "s"
end

-- Root is scaled by Live. fits: how wide and high the screen has to be to show everything, and how high on a phone.
local function gui(name: string, order: number, shown: boolean, fits: { number }, safe: boolean?): (any, any)
	local g = Kit.new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		DisplayOrder = order,
		Enabled = shown,
		ScreenInsets = if safe then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.None,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	g:SetAttribute("Wide", fits[1])
	g:SetAttribute("High", fits[2])
	g:SetAttribute("Tall", fits[3])
	local root = Kit.box(g, { 0, 0, 0, 0 }, { Name = "Root", Size = UDim2.fromScale(1, 1) })
	Kit.new("UIScale", { Name = "Fit" }, root)
	return g, root
end

-- A window in the middle of its own screen. dark: how much of the world goes away behind it, 1 nothing.
local function middle(
	name: string,
	wide: number,
	tall: number,
	down: number,
	fits: { number },
	dark: number
): (any, any)
	local g, root = gui(name, 40, false, fits)
	g:SetAttribute("Window", true)
	g:SetAttribute("Dark", dark)
	local dim = Kit.new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = BLACK,
		BackgroundTransparency = dark,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, g)
	dim:SetAttribute("Close", true)
	local win = Kit.box(root, { 0, 0, wide, tall }, {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, down),
	})
	Kit.new("UIScale", { Name = "Pop" }, win)
	return g, win
end

-- Hangs a box on an edge of the screen. ax, ay: 0 left or top, 1 right or bottom.
local function hang(parent: any, name: string, ax: number, ay: number, b: { number }): any
	return Kit.box(parent, { 0, 0, b[3], b[4] }, {
		Name = name,
		AnchorPoint = Vector2.new(ax, ay),
		Position = UDim2.new(ax, b[1], ay, b[2]),
	})
end

function Screens.Hud(): any
	local g, root = gui("Hud", 30, true, { 1500, 1039, 800 }, true)

	-- where to go
	local top = hang(root, "Top", 0.5, 0, { -7, 10, 590, 66 })
	for _, w in
		{
			{ "Sell", "Orange", { 0, 0, 178, 57 }, 35 },
			{ "Garden", "Green", { 195, 0, 198, 63 }, 38 },
			{ "Shop", "Cyan", { 409, 0, 179, 57 }, 35 },
		} :: { any }
	do
		Kit.button(top, w[2], w[3], w[1], w[4]):SetAttribute("Go", w[1])
	end

	-- how long the day is
	local day = hang(root, "Day", 0.5, 0, { -8, 99, 392, 21 })
	day.BackgroundTransparency, day.BackgroundColor3 = 0.62, Color3.fromHex("20262E")
	Kit.round(day, 11)
	local full = Kit.box(day, { 0, 0, 0, 0 }, {
		Name = "Full",
		BackgroundTransparency = 0,
		Size = UDim2.fromScale(Demo.Day.Left / Demo.Day.Long, 1),
	})
	Kit.round(full, 11)
	Kit.gradient(full, { "FFC81E", "FF9A00" })
	Kit.line(full, 2)
	Kit.picture(full, "Sun", { 0, 0, 40, 40 }, {
		Name = "Star",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -1, 0.5, 0),
		ZIndex = 4,
	}):SetAttribute("Spin", 24)
	Kit.words(day, clock(Demo.Day.Left), { 0, -5, 392, 30 }, { Size = 23 }).Name = "Left"

	-- what is next and what you have
	local info = hang(root, "Info", 0, 0.5, { 0, 122, 700, 310 })
	local event = Kit.box(info, { 0, 0, 700, 60 }, { Name = "Event" })
	Kit.picture(event, "Hood", { 22, 2, 58, 58 }):SetAttribute("Bob", 1)
	Kit.words(event, Demo.Event.Name .. " in " .. clock(Demo.Event.Left), { 88, 2, 610, 56 }, {
		Size = 43.5,
		Font = F.Black,
		Align = "Left",
		Thick = 2.4,
	}).Name =
		"Next"
	Kit.picture(info, "Jack", { 20, 71, 66, 66 })
	Kit.words(info, tostring(Demo.Pumpkins), { 88, 74, 200, 54 }, { Size = 42, Align = "Left" }).Name = "Pumpkins"
	Kit.words(info, comma(Demo.Money) .. "$", { 33, 140, 460, 60 }, {
		Size = 55,
		Align = "Left",
		Fill = T.Gold,
		Thick = 2.4,
	}).Name =
		"Money"
	for n, w in { { "Pets", "Dog" }, { "Gnomes", "Gnome" }, { "Plot", "Plot" }, { "Auto Sell" } } do
		local hit = Kit.hit(info, w[1], { 14 + (n - 1) * 110, 212, 104, 92 }, { BackgroundTransparency = 1 })
		hit:SetAttribute("Press", true)
		if w[2] then
			local s = if n == 3 then 92 else 78
			Kit.picture(hit, w[2], { 52 - s / 2, 36 - s / 2, s, s }, { Name = "Picture" })
			hit:SetAttribute("Open", if n == 3 then "Upgrades" else "Index")
			if n < 3 then
				hit:SetAttribute("Page", w[1])
			end
		else
			Kit.machine(hit, "RingGreen", "Pile", { 12, 0, 80, 80 })
			hit:SetAttribute("Auto", false)
			Kit.badge(hit, 79, 12, 32)
		end
		Kit.words(hit, w[1], { 0, 66, 104, 26 }, { Size = 19.5, Font = F.Bold, Thick = 2 })
	end

	local boost = hang(root, "Boost", 0, 1, { 0, -8, 400, 40 })
	Kit.words(boost, "Friend Boost: +" .. Demo.Friends .. "%", { 3, 0, 260, 40 }, { Size = 32, Align = "Left" })
	Kit.picture(boost, "Dollar", { 256, 4, 34, 34 }):SetAttribute("Bob", 2)

	-- windows
	local side = hang(root, "Side", 1, 0.5, { -16, -2, 250, 500 })
	for n, w in
		{
			{ "Shop", "Basket" },
			{ "Upgrades", "Up" },
			{ "Rebirth", "Rebirth" },
			{ "Index", "Book" },
			{ "Clans", "Clans" },
		}
	do
		local hit = Kit.hit(side, w[1], { 159, (n - 1) * 102, 91, 91 }, {
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.62,
		})
		hit:SetAttribute("Open", w[1])
		hit:SetAttribute("Press", true)
		Kit.round(hit, 5)
		Kit.line(hit, 2)
		if n == 1 then
			Kit.rays(hit, { -14, -18, 119, 109 }, 60, 52, 150, 0.35, "FFD23C")
			Kit.picture(hit, w[2], { 1, -9, 89, 89 }, { Name = "Picture", ZIndex = 3 })
			Kit.words(hit, w[1], { 0, 59, 91, 30 }, { Size = 24, Font = F.Bold, Fill = T.Gold })
		else
			Kit.picture(hit, w[2], { 12, -1, 67, 67 }, { Name = "Picture", ZIndex = 3 })
			Kit.words(hit, w[1], { -8, 62, 107, 28 }, { Size = 19.5, Font = F.Bold, Thick = 2 })
		end
		if n == 2 then
			Kit.badge(hit, 9, 9, 33, tostring(Demo.Upgrades))
		end
	end
	local deal = Kit.hit(side, "Deal", { 0, 2, 150, 88 }, { BackgroundTransparency = 1 })
	deal:SetAttribute("Press", true)
	deal:SetAttribute("Price", tonumber(Demo.Deal[3]))
	Kit.picture(deal, Demo.Deal[2] :: string, { 15, -18, 100, 100 }, { Name = "Picture", ImageTransparency = 0.1 })
	for n, at in { { 22, -14, 30, -18 }, { 48, -22, 26, 10 }, { 8, 46, 26, 14 }, { 96, 34, 26, -10 } } do
		Kit.picture(deal, "Dollar", { at[1], at[2], at[3], at[3] }, { Rotation = at[4], ZIndex = 2 })
			:SetAttribute("Bob", n)
	end
	Kit.words(deal, Demo.Deal[1] :: string, { 0, 2, 130, 52 }, { Size = 23 })
	Kit.words(deal, utf8.char(0xE002) .. " " .. Demo.Deal[3], { 0, 56, 130, 32 }, {
		Size = 25,
		Font = F.Bold,
		Fill = { "7CF03A", "4CE01E" },
	}).Name =
		"Cost"

	local bar = hang(root, "Bar", 0.5, 1, { -7, -5, 125, 60 })
	for n, picture in Demo.Slots do
		local slot = Kit.hit(bar, tostring(n), { (n - 1) * 65, 0, 60, 60 }, {
			BackgroundColor3 = Color3.fromHex("14161A"),
			BackgroundTransparency = 0.35,
		})
		slot:SetAttribute("Slot", n)
		slot:SetAttribute("Press", true)
		Kit.round(slot, 5)
		Kit.line(slot, 2, "FFFFFF", true).Transparency = 1
		Kit.picture(slot, picture, { 8, 11, 46, 46 }, { Name = "Picture" })
		Kit.words(slot, tostring(n), { 5, 2, 14, 20 }, { Size = 16, Font = F.Bold, Align = "Left", Thick = 1 })
		Kit.picture(slot, "Heart", { 41, 7, 13, 13 }, { ZIndex = 4, ImageTransparency = 0.15 })
	end
	return g
end

local function heading(parent: any, y: number, text: string)
	Kit.appear(Kit.words(parent, "- " .. text .. " -", { 0, y, 942, 44 }, { Size = 41 }))
end

-- three cards beside each other: name over the picture, one line, price and gift
local function cards(parent: any, y: number, list: { { string } })
	for n, w in list do
		local card, inside = Kit.banner(parent, w[1], { 27 + (n - 1) * 304, y, 281, 280 }, "Paper")
		if w[5] then
			local m = Kit.machine(inside, w[5], w[4], { 38, 4, 200, 200 }, 0.72)
			m.Ring:SetAttribute("Spin", 40)
		else
			Kit.rays(inside, { 0, 0, 275, 200 }, 137, 90, 240, 0.35)
			Kit.picture(inside, w[4], { 40, 2, 196, 196 }):SetAttribute("Bob", n)
		end
		Kit.words(card, w[1], { 0, 12, 281, 46 }, { Size = 40, Font = F.Black, Thick = 2.6 })
		Kit.words(card, w[2], { 0, 174, 281, 28 }, { Size = math.min(23, 520 / #w[2]), Thick = 1.6 })
		Kit.price(card, { 28, 210, 162, 54 }, w[3])
		Kit.gift(card, { 201, 210, 54, 54 })
	end
end

function Screens.Shop(): any
	local g, win = middle("Shop", 942, 630, 0, { 1240, 1039, 690 }, 1)
	local w = Kit.window(win, "Exclusive Shop", { 0, 0, 942, 630 }, {
		Head = 70,
		Icon = "Basket",
		IconAt = { -66, -44, 138, 138 },
		Title = { 71, 2, 600, 70 },
		Gold = true,
		Size = 52,
		Close = { 854, 12, 68, 48 },
	})
	local s = Kit.scroll(w, { 0, 71, 940, 557 }, 1884)

	local star = Demo.Star
	local a, ina = Kit.banner(s, "Star", { 30, 14, 884, 197 }, "Sky")
	Kit.rays(ina, { 0, 0, 330, 191 }, 128, 90, 330, 0.55)
	Kit.picture(ina, star.Picture, { 8, -24, 240, 240 }):SetAttribute("Bob", 1)
	Kit.words(a, star.Name, { 380, 8, 475, 46 }, { Size = 37, Font = F.Black, Align = "Right", Fill = T.Pink })
	Kit.words(a, star.Left, { 430, 56, 430, 38 }, { Size = 27, Align = "Right", Fill = { "9AA0AC", "7C828E" } })
	Kit.picture(a, "Dollar", { 263, 80, 62, 62 }, { ZIndex = 5 })
	Kit.words(a, star.Text, { 334, 92, 420, 40 }, { Size = 24.5, Align = "Left" })
	Kit.price(a, { 725, 129, 146, 54 }, star.Price)

	local e = Kit.banner(s, "Egg", { 30, 236, 884, 271 }, "Sky")
	Kit.words(e, "FEATURED EGG", { 0, 8, 884, 46 }, { Size = 37, Font = F.Black, Fill = T.Pink })
	for n, i in Demo.Eggs :: { any } do
		local tile = Kit.appear(Kit.box(e, { 55 + (n - 1) * 157, 63, 146, 105 }, {
			Name = i[1],
			BackgroundTransparency = 0,
			ZIndex = 5,
		}))
		Kit.gradient(tile, { "1E5A5E", "14343E" })
		Kit.picture(tile, "Shell", { 0, 0, 146, 105 }, { ImageTransparency = 0.86, Name = "Ground" })
		Kit.gradient(Kit.line(tile, 2.5, "FFFFFF", true), i[3], 35)
		local p = Kit.picture(tile, i[1], { 34, 16, 78, 78 }, { Name = "Picture", ZIndex = 3 })
		p:SetAttribute("Bob", n)
		Kit.words(tile, i[1], { 0, 4, 146, 26 }, { Size = 20.5, Thick = 1.6 })
		Kit.words(tile, i[2], { 0, 73, 146, 28 }, { Size = 26, Thick = 1.8 })
	end
	for n, i in Demo.EggPrices do
		Kit.price(e, { 60 + (n - 1) * 261, 177, 240, 82 }, i[2], 29, i[1])
	end

	local pack = Demo.Pack
	local b, inb = Kit.banner(s, "Pack", { 30, 532, 884, 197 }, "Leaf")
	Kit.rays(inb, { 0, 0, 330, 191 }, 128, 90, 330, 0.55)
	Kit.picture(inb, pack.Picture, { 22, -10, 210, 210 }):SetAttribute("Bob", 2)
	Kit.words(b, pack.Name, { 260, 14, 420, 50 }, { Size = 42, Font = F.Black, Align = "Left", Fill = T.Gold })
	Kit.words(b, pack.Left, { 420, 60, 440, 38 }, { Size = 25, Align = "Right", Fill = T.Pink })
	Kit.picture(b, "CanBlue", { 256, 92, 66, 66 }, { ZIndex = 5 })
	Kit.words(b, pack.Text, { 334, 104, 420, 40 }, { Size = 24.5, Align = "Left" })
	Kit.price(b, { 725, 129, 146, 54 }, pack.Price)

	local luck = Demo.Luck
	local c, inc = Kit.banner(s, "Luck", { 30, 754, 884, 233 }, "Luck")
	Kit.rays(inc, { 0, 0, 330, 227 }, 106, 104, 300, 0.62)
	Kit.picture(inc, "CloverBig", { 14, 10, 192, 192 }):SetAttribute("Bob", 3)
	local row = Kit.row(c, { 216, 14, 560, 52 }, 11, "Left")
	Kit.fit(Kit.words(row, "ROLL", { 0, 0, 0, 52 }, { Size = 43, Font = F.Black, Fill = T.Lime }))
	Kit.fit(Kit.words(row, "SERVER LUCK", { 0, 0, 0, 52 }, { Size = 43, Font = F.Black })).LayoutOrder = 1
	Kit.words(c, luck.Text, { 216, 66, 446, 34 }, { Size = 27 })
	local big = Kit.row(c, { 216, 106, 460, 100 }, 26, "Center")
	Kit.fit(Kit.words(big, luck.From, { 0, 0, 0, 100 }, { Size = 87 }))
	Kit.fit(Kit.words(big, ">", { 0, 0, 0, 100 }, { Size = 87 })).LayoutOrder = 1
	local to = Kit.fit(Kit.words(big, luck.To, { 0, 0, 0, 100 }, { Size = 87, Fill = T.Lime }))
	to.LayoutOrder = 2
	to:SetAttribute("Pulse", true)
	Kit.price(c, { 663, 144, 192, 66 }, luck.Price, 34)

	heading(s, 1008, "Gamepasses")
	local v, inv = Kit.banner(s, "Vip", { 30, 1072, 884, 197 }, "Paper")
	Kit.rays(inv, { 0, 0, 330, 191 }, 108, 90, 340, 0.1)
	Kit.picture(inv, "Crown", { 8, -14, 200, 200 }):SetAttribute("Bob", 1)
	Kit.words(v, "VIP", { 8, 118, 206, 60 }, { Size = 52, Font = F.Black, Fill = T.Gold, Thick = 3 })
	for n, i in ipairs(Demo.Vip :: any) do
		local line = Kit.row(v, { 230, 8 + (n - 1) * 61, 430, 58 }, 12, "Center")
		Kit.picture(line, i[1], { 0, 0, 50, 50 })
		Kit.fit(Kit.words(line, i[2], { 0, 0, 0, 58 }, { Size = 36, Thick = 2.4 })).LayoutOrder = 1
	end
	Kit.price(v, { 660, 129, 148, 54 }, Demo.Vip.Price)
	Kit.gift(v, { 818, 129, 54, 54 })
	cards(s, 1290, Demo.Passes)
	heading(s, 1572, "Boosts")
	cards(s, 1626, Demo.Boosts)
	s.CanvasSize = UDim2.fromOffset(0, 1926)
	return g
end

function Screens.Upgrades(): any
	local g, root = gui("Upgrades", 40, false, { 1500, 1044, 940 })
	g:SetAttribute("Window", true)
	g:SetAttribute("Dark", 0.42)
	Kit.new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = BLACK,
		BackgroundTransparency = 0.42,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, g)
	local win = Kit.box(root, { 0, 0, 0, 0 }, {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
	})
	Kit.new("UIScale", { Name = "Pop" }, win)
	local badges = 0
	for _, name in { "Main", "Gnomes", "Player", "Plants" } do
		-- the point 0, 0 of a map is its first hexagon. Live moves the map when you drag.
		local map = Kit.box(win, { 0, 0, 0, 0 }, {
			Name = name,
			Position = UDim2.new(0.5, 0, 0.5, if name == "Main" then 36 else 0),
			Visible = name == "Main",
			ZIndex = 2,
		})
		map:SetAttribute("Map", true)
		for _, i in (Demo.Tree :: any)[name] do
			local kind, cost = i[3], i[6]
			local badge: string? = nil
			if kind == "Group" then
				badges += 1
				badge = tostring(badges)
			end
			local hex = Kit.hexagon(map, i[4], i[1] * 108.5, i[2] * 62.5, {
				Kind = kind,
				Picture = i[5],
				Zoom = if i[5] == "Rebirth" then 1.05 else nil,
				Price = if cost then short(cost) else nil,
				Rich = cost and cost <= Demo.Money,
				Clock = i[5] == "HatWell",
				Badge = badge,
			})
			hex:SetAttribute("Cost", cost)
			hex:SetAttribute("Icon", i[5])
			Kit.appear(hex)
		end
	end
	local close = Kit.button(win, "Red", { 0, 0, 282, 82 }, "CLOSE", 57)
	close.Name, close.ZIndex = "Close", 20
	close.Position = UDim2.new(0.5, 0, 1, -56)
	close:SetAttribute("Close", true)
	return g
end

function Screens.Rebirth(): any
	local R = Demo.Rebirth
	local g, win = middle("Rebirth", 787, 525, -20, { 1000, 1039, 680 }, 1)
	local w = Kit.window(win, "Rebirth " .. R.From .. " -> " .. R.From + 1, { 0, 0, 787, 525 }, {
		Icon = "Rebirth",
		IconAt = { 4, 4, 64, 64 },
		Title = { 77, 2, 560, 68 },
		Size = 51,
		Close = { 706, 14, 68, 48 },
	})
	w.Icon:SetAttribute("Spin", 40)
	Kit.words(w, "Rewards:", { 0, 84, 787, 42 }, { Size = 32, Fill = T.Gold })
	for n, i in R.Rewards do
		local tile = Kit.appear(Kit.box(w, { 253 + (n - 1) * 99, 132, 81, 81 }, {
			Name = i[2],
			BackgroundTransparency = 0.45,
			BackgroundColor3 = Color3.fromHex("4A4A4A"),
			ZIndex = 5,
		}))
		Kit.line(tile, 1.5)
		Kit.picture(tile, i[1], { 7, 3, 66, 66 })
		Kit.words(tile, i[2], { -8, 57, 97, 24 }, { Size = 15.5, Thick = 1.4 })
		Kit.words(tile, i[3], { 0, 4, 76, 22 }, { Size = 16, Align = "Right", Fill = T.Lime, Thick = 1.4 })
	end
	local need = Kit.box(w, { 21, 238, 745, 186 }, { Name = "Need" })
	Kit.round(need, 6)
	Kit.line(need, 2.5)
	Kit.words(need, "Requirements:", { 0, 0, 745, 42 }, { Size = 28.5, Fill = T.Gold })
	for n, i in R.Items do
		local tile = Kit.appear(Kit.box(need, { 279 + (n - 1) * 102, 43, 84, 82 }, {
			Name = i[2],
			BackgroundTransparency = 0.6,
			BackgroundColor3 = BLACK,
		}))
		Kit.line(tile, 1.5)
		Kit.picture(tile, i[1], { 11, 2, 62, 62 }, { ImageColor3 = BLACK })
		Kit.words(tile, i[2], { -10, 62, 104, 18 }, { Size = 9, Thick = 1 })
	end
	local bar = Kit.box(need, { 18, 151, 707, 20 }, {
		Name = "Progress",
		BackgroundTransparency = 0.45,
		BackgroundColor3 = BLACK,
	})
	Kit.round(bar, 10)
	local full = Kit.box(bar, { 0, -8, 0, 36 }, {
		Name = "Full",
		Size = UDim2.new(math.max(Demo.Money / R.Need, 0.092), 0, 0, 36),
		BackgroundTransparency = 0,
	})
	Kit.round(full, 15)
	Kit.gradient(full, { "B4F000", "4CC800" })
	Kit.line(full, 2)
	Kit.words(bar, "$" .. comma(Demo.Money) .. " / $" .. comma(R.Need), { 0, -12, 707, 42 }, { Size = 32 }).Name =
		"Count"
	local go = Kit.button(w, "Dim", { 281, 440, 225, 65 }, "Rebirth", 37)
	go.Name = "Rebirth"
	go.Words.TextColor3 = Color3.fromHex("8C968A")
	go:SetAttribute("Rebirth", false)
	Kit.words(win, R.Warning, { -100, 534, 987, 70 }, { Size = 28, Fill = { "FF2A1E", "E80A00" } }).Name = "Warning"
	return g
end

local function grid(parent: any, name: string, list: { any }, shown: boolean)
	local s = Kit.scroll(parent, { 3, 132, 781, 392 }, math.ceil(#list / 5) * 151 + 8)
	s.Name, s.Visible = "Page" .. name, shown
	local found = 0
	for _, i in list do
		found += if i[2] then 1 else 0
	end
	s:SetAttribute("Found", if name == "Fruits" then Demo.Found else found)
	s:SetAttribute("All", if name == "Fruits" then Demo.All else #list)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 5) }, s)
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(136, 136),
		CellPadding = UDim2.fromOffset(17.5, 14.5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, s)
	for n, i in list do
		local tile = Kit.hit(s, i[1], { 0, 0, 136, 136 }, {
			LayoutOrder = n,
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.72,
		})
		tile:SetAttribute("Group", i[3])
		tile:SetAttribute("Press", true)
		tile:SetAttribute("Appear", true)
		tile:SetAttribute("Found", i[2] ~= nil)
		Kit.round(tile, 5)
		Kit.line(tile, 2)
		Kit.picture(tile, i[1], { 6, 4, 124, 124 }, {
			Name = "Picture",
			ImageColor3 = if i[2] then Color3.new(1, 1, 1) else BLACK,
		})
		if i[2] then
			Kit.words(tile, if name == "Fruits" then "Best Size" else "You have", { 11, 79, 110, 24 }, {
				Size = 17.5,
				Align = "Left",
				Fill = T.Rainbow,
				Turn = 0,
				Thick = 1.6,
			}).Name =
				"Best"
			Kit.words(tile, i[2], { 11, 98, 120, 30 }, { Size = 27, Align = "Left", Thick = 1.8 }).Name = "Size"
		end
	end
end

function Screens.Index(): any
	local g, win = middle("Index", 1080, 690, 0, { 1200, 1039, 720 }, 1)
	local w = Kit.window(win, "Index", { 114, 4, 787, 527 }, {
		Icon = "Book",
		IconAt = { 7, -2, 76, 76 },
		Title = { 91, 2, 400, 70 },
		Size = 54,
		Close = { 706, 14, 68, 48 },
	})
	for n, name in { "All", "Main", "Night", "Event" } do
		local tab = Kit.button(w, name, { 110 + (n - 1) * 145.3, 82, 132, 40 }, name, 26, F.Bold)
		tab.UIStroke:Destroy()
		Kit.choice(tab, "Tab", name, n == 1)
	end
	for n, i in { { "Fruits", "Pile" }, { "Gnomes", "Gnomes" }, { "Pets", "Pets" } } do
		grid(w, i[1], (Demo :: any)[i[1]], n == 1)
		local side = Kit.hit(win, i[1], { 4, 149 + (n - 1) * 102, 90, 90 }, {
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.68,
		})
		Kit.round(side, 5)
		Kit.choice(side, "Page", i[1], n == 1, 2.5)
		Kit.picture(side, i[2], { 9, -2, 72, 72 }, { Name = "Picture" })
		Kit.words(side, i[1], { -8, 63, 106, 28 }, { Size = 20, Font = F.Bold, Thick = 2 })
	end

	local shades = Kit.scroll(win, { 922, 4, 158, 524 }, #Demo.Shades * 37.9 + 16, 6)
	shades.Name = "Shades"
	shades.ScrollBarImageTransparency = 0.6
	for n, i in Demo.Shades :: { any } do
		local hit = Kit.hit(shades, i[1], { 6, 6 + (n - 1) * 38 + (if n > 4 then 6 else 0), 130, 33 }, {
			BackgroundColor3 = Color3.fromHex(i[3]):Lerp(BLACK, 0.55),
			BackgroundTransparency = 0.62,
		})
		Kit.round(hit, 3)
		Kit.choice(hit, "Shade", i[3], n == 1, 2)
		Kit.words(hit, i[1], { 0, 0, 130, 32 }, { Size = 26, Fill = i[2], Turn = if #i[2] > 2 then 0 else 90 })
	end

	local found = Kit.row(win, { 114, 536, 787, 40 }, 8, "Center")
	found.Name = "Found"
	Kit.fit(Kit.words(found, `Fruits Discovered:  {Demo.Found}/{Demo.All}`, { 0, 0, 0, 40 }, { Size = 30.5 }))
	local part = Demo.Found / Demo.All
	local percent = Kit.words(found, `({math.floor(part * 100)}%)`, { 0, 0, 0, 40 }, {
		Size = 29,
		Fill = { "7CA42A", "6C921E" },
	})
	percent.Name = "Percent"
	Kit.fit(percent).LayoutOrder = 1
	local bar = Kit.box(win, { 118, 620, 726, 16 }, {
		Name = "Way",
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromHex("20261A"),
	})
	local full = Kit.box(bar, { 0, -3, 0, 22 }, {
		Name = "Full",
		BackgroundTransparency = 0,
		Size = UDim2.new(part, 0, 0, 22),
	})
	Kit.round(full, 11)
	Kit.gradient(full, { "3CB4FF", "1478F0" })
	Kit.line(full, 2)
	for n, i in Demo.Steps :: { any } do
		local x = ({ 188, 374, 560, 696 })[n]
		local step = Kit.appear(Kit.box(win, { 84 + x, 584, 66, 66 }, {
			Name = "Step" .. i[1],
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromHex("303030"),
			ZIndex = 4,
		}))
		Kit.round(step, 4)
		Kit.line(step, 2)
		local size = ({ 42, 37, 29, 24 })[n]
		Kit.words(step, string.rep("$", n), { 0, 2, 66, 62 }, { Size = size, Fill = T.Gold, Thick = 1.6 })
		Kit.words(step, i[2], { 10, -8, 80, 30 }, { Size = 24, Fill = { "8CF03A", "5CD01E" }, Thick = 1.8 })
		Kit.words(win, i[1] .. "%", { 84 + x + (if n == 4 then 40 else -10), 654, 88, 34 }, { Size = 28 })
	end
	Kit.words(win, "+", { 847, 598, 20, 40 }, { Size = 26, Font = F.Black, Thick = 2 })
	local prize =
		Kit.appear(Kit.box(win, { 868, 578, 78, 78 }, { Name = "Prize", BackgroundTransparency = 0, ZIndex = 4 }))
	Kit.round(prize, 4)
	Kit.gradient(prize, { "FF3C1E", "FFF03C", "3CF05A", "3CE0FF", "C83CFF" }, 45)
	Kit.line(prize, 2)
	Kit.picture(prize, "Unicorn", { 8, 7, 62, 62 }, { ImageColor3 = BLACK }):SetAttribute("Rock", 1)
	return g
end

function Screens.Clans(): any
	local g, win = middle("Clans", 1390, 711, 0, { 1460, 1039, 740 }, 1)
	local w = Kit.window(win, "Clans", { 0, 0, 1273, 711 }, {
		Head = 82,
		Icon = "Clans",
		IconAt = { 65, 3, 78, 78 },
		Title = { 203, 4, 500, 78 },
		Size = 52,
		Close = { 1115, 14, 84, 56 },
		Clear = { 0.2, 0.06 },
	})
	local function list(name: string, over: string, rows: { { string } }, shown: boolean)
		local page = Kit.box(w, { 0, 82, 1273, 629 }, { Name = "Page" .. name, Visible = shown, ZIndex = 2 })
		Kit.words(page, over, { 280, 30, 700, 42 }, { Size = 35, Align = "Left" })
		local s = Kit.scroll(page, { 40, 72, 1192, 455 }, #rows * 105 - 12)
		for n, i in rows do
			local row = Kit.appear(Kit.box(s, { 0, (n - 1) * 105, 1182, 93 }, {
				Name = i[1],
				BackgroundTransparency = 0.55,
				BackgroundColor3 = BLACK,
			}))
			Kit.line(row, 2, "0A0A0A", true)
			local rank = ({ T.Gold, { "D8D8D8", "9A9A9A" }, { "F07A1E", "C8500A" } })[n]
			Kit.words(row, tostring(n), { 12, 2, 70, 90 }, { Size = 46, Fill = rank })
			Kit.words(row, i[1], { 179, 5, 640, 44 }, { Size = 38.5, Align = "Left" })
			Kit.words(row, i[2], { 179, 48, 640, 38 }, { Size = 33.5, Align = "Left" })
			Kit.words(row, i[3], { 755, 5, 400, 44 }, { Size = 38.5, Align = "Right", Fill = T.Gold })
			Kit.words(row, i[4], { 755, 48, 400, 38 }, { Size = 33.5, Align = "Right" })
		end
	end
	list("Ranks", Demo.Season, Demo.Clans, true)
	list("Clan", "Your clan: Leaf Legends", Demo.Members, false)
	for n, i in { { "Ranks", "Ranks" }, { "Clan", "Clan" } } do
		local tab = Kit.hit(win, i[1], { 1279, 276 + (n - 1) * 83, 108, 74 }, {
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.3,
		})
		Kit.round(tab, 7)
		Kit.choice(tab, "Page", i[1], n == 1, 3)
		Kit.words(tab, i[2], { 0, 0, 108, 72 }, { Size = 31 })
	end
	return g
end

local RARE = { Rare = { "2AB4FF", "1E90F0" }, Epic = { "D06CFF", "A03CF0" } }

function Screens.Items(): any
	local g, win = middle("Items", 788, 527, 0, { 1000, 1039, 640 }, 1)
	local w = Kit.window(win, "Item Shop", { 0, 0, 788, 527 }, {
		Head = 72,
		Title = { 20, 2, 500, 70 },
		Size = 53,
		Clear = { 0.45, 0.4 },
	})
	local re = Kit.button(w, "Orange", { 541, 12, 158, 49 }, "Restock", 31.5)
	re:SetAttribute("Price", Demo.Restock.Price)
	Kit.box(w, { 2, 71, 784, 5 }, {
		Name = "Rule",
		BackgroundTransparency = 0.1,
		BackgroundColor3 = Color3.fromHex("9A9A9A"),
	})
	local s = Kit.scroll(w, { 2, 78, 784, 447 }, #Demo.Items * 190)
	for n, i in Demo.Items :: { any } do
		local row = Kit.hit(s, i[1], { 0, (n - 1) * 190, 772, 184 }, {
			BackgroundColor3 = Color3.fromHex("101010"),
			BackgroundTransparency = 0.6,
		})
		row:SetAttribute("Appear", true)
		row:SetAttribute("Item", i[7])
		row:SetAttribute("Stock", i[6])
		local line = Kit.box(s, { 0, n * 190 - 5, 784, 4 }, { Name = "Rule", BackgroundTransparency = 0 })
		Kit.gradient(line, if n % 2 == 1 then { "6A5A3A", "E8C87A", "6A5A3A" } else { "5A6A3A", "C8E07A", "5A6A3A" }, 0)
		Kit.picture(row, i[8], { 14, 12, 156, 156 }, { Name = "Picture" })
		Kit.words(row, i[1], { 216, 6, 420, 52 }, { Size = 44, Align = "Left" })
		local text = Kit.row(row, { 216, 56, 400, 34 }, 8, "Left")
		Kit.fit(Kit.words(text, i[2], { 0, 0, 0, 34 }, { Size = 30.5, Fill = { "FFFF3C", "F0F01E" } }))
		Kit.fit(Kit.words(text, i[3], { 0, 0, 0, 34 }, { Size = 30.5 })).LayoutOrder = 1
		Kit.words(row, i[4], { 216, 90, 400, 34 }, { Size = 30.5, Align = "Left" })
		Kit.words(row, i[5], { 560, 10, 200, 44 }, { Size = 38, Align = "Right", Fill = (RARE :: any)[i[5]] })
		Kit.words(row, i[6] .. " in stock", { 460, 52, 300, 44 }, { Size = 37, Align = "Right" }).Name = "Left"
		Kit.words(row, comma(i[7]) .. "$", { 400, 108, 359, 62 }, { Size = 57, Align = "Right", Fill = T.Gold }).Name =
			"Cost"
	end
	Kit.words(win, "Restocks in: 02:44", { 0, 534, 788, 44 }, { Size = 30.5 }).Name = "Left"
	return g
end

Screens.Order = { "Hud", "Shop", "Upgrades", "Rebirth", "Index", "Clans", "Items" }

-- For Studio's command bar: puts all screens into StarterGui, so you can move and recolor them by hand.
function Screens.edit()
	local StarterGui = game:GetService("StarterGui")
	local old = StarterGui:FindFirstChild("SunnyPatch")
	if old then
		old:Destroy()
	end
	local holder = Kit.new("ScreenGui", { Name = "SunnyPatch", ResetOnSpawn = false }, StarterGui)
	for _, name in Screens.Order do
		(Screens :: any)[name]().Parent = holder
	end
end

return Screens
