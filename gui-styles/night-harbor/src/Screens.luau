--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Screens: every screen of the style, built from Kit and filled with Demo. Each function gives back one ScreenGui.
-- Attributes tell Live what a thing does: Open = "Store", Close, Press, Claim, Jump, Take, Slot, Price, Gift. Motion.Loops has the endless ones: Spin, Pulse, Bob, Swing ...
local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Screens = {}
local T, F, E = Look.Text, Look.Font, Look.Event

local function comma(n: number): string
	local s = string.reverse(string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,"))
	return (string.gsub(s, "^,", ""))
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

-- A window in the middle of its own screen, with a dark layer behind it
local function middle(name: string, wide: number, tall: number, down: number, fits: { number }): (any, any)
	local g, root = gui(name, 40, false, fits)
	g:SetAttribute("Window", true)
	local dim = Kit.new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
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
	local g, root = gui("Hud", 30, true, { 1400, 1031, 760 }, true)

	local toast = hang(root, "Toast", 0.5, 0, { 0, 78, 649, 40 })
	toast.BackgroundTransparency, toast.BackgroundColor3 = 0.5, Color3.fromHex("0FA8AC")
	Kit.round(toast, 5)
	Kit.line(toast, 2, "1BE0DC", true)
	Kit.line(toast, 1.5, "062A30")
	Kit.words(toast, Demo.Toast, { 0, 0, 649, 38 }, { Size = 29, Fill = { "3CFBF4", "20E4E4" }, Line = "05343A" })

	local basket = hang(root, "Basket", 0.5, 0, { 0, 8, 58, 58 })
	local shop = Kit.hit(basket, "Store", { 0, 0, 58, 58 }, {
		BackgroundColor3 = Color3.fromHex("15171A"),
		BackgroundTransparency = 0.35,
	})
	shop:SetAttribute("Open", "Store")
	shop:SetAttribute("Press", true)
	Kit.round(shop, 29)
	Kit.picture(shop, "Basket", { 4, 3, 50, 50 }, { Name = "Picture" })
	Kit.badge(shop, 49, 6, "1")

	-- quests
	local quest = hang(root, "Quest", 1, 0, { -8, 390, 420, 132 })
	local head = Kit.row(quest, { 0, 0, 414, 32 }, 8, "Right")
	local help = Kit.box(head, { 0, 0, 22, 22 }, {
		Name = "Key",
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromHex("0C0D0F"),
	})
	Kit.round(help, 5)
	Kit.words(help, "?", { 0, 0, 22, 21 }, { Size = 15, Thick = 0.5 })
	Kit.picture(head, "Star", { 0, 0, 24, 24 }, { LayoutOrder = 1 }):SetAttribute("Pulse", true)
	local title = Kit.fit(Kit.words(head, Demo.Quest.Title, { 0, 0, 0, 32 }, { Size = 22 }))
	title.LayoutOrder = 2
	local rule = Kit.box(quest, { 60, 36, 360, 2 }, { Name = "Rule", BackgroundTransparency = 0 })
	Kit.gradient(rule, nil, 0, { 1, 0.3, 0 })
	for n, q in ipairs(Demo.Quest :: any) do
		local y = 46 + (n - 1) * 27 + (if n > 1 then 8 else 0)
		local line = Kit.box(quest, { 0, y, 420, 24 }, { Name = "Quest" .. n })
		local dot = Kit.box(line, { 402, 12, 13, 13 }, {
			Name = "Dot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromHex("0C0D0F"),
		})
		Kit.line(dot, 2, "FFFFFF")
		local row = Kit.row(line, { 0, 0, 384, 24 }, 6, "Right")
		Kit.fit(Kit.words(row, q.Text, { 0, 0, 0, 24 }, { Size = 16.5 }))
		if q.Item then
			local item = Kit.fit(Kit.words(row, q.Item, { 0, 0, 0, 24 }, { Size = 16.5, Fill = T.Boost }))
			item.LayoutOrder = 1
		end
		if q.Need then
			local bar = Kit.box(line, { 128, 24, 256, 7 }, {
				Name = "Bar",
				BackgroundTransparency = 0.45,
				BackgroundColor3 = Color3.new(0, 0, 0),
			})
			Kit.round(bar, 4)
			local full = Kit.box(bar, { 0, 0, 0, 0 }, {
				Name = "Full",
				Size = UDim2.fromScale(q.Have / q.Need, 1),
				BackgroundTransparency = 0,
			})
			Kit.round(full, 4)
			Kit.gradient(full, { "3CFF9C", "18E070" })
			Kit.words(bar, q.Have .. " / " .. q.Need, { 124, -8, 60, 22 }, { Size = 13.5 }).Name = "Count"
		end
	end

	-- the event
	local event = hang(root, "Event", 1, 0, { -22, 618, 184, 108 })
	local sign = Kit.hit(event, "Sign", { 0, 0, 184, 108 }, { BackgroundTransparency = 1 })
	sign:SetAttribute("Open", "Event")
	sign:SetAttribute("Press", true)
	Kit.picture(sign, "Sign", { 0, 0, 184, 108 }, { Name = "Board" })
	Kit.words(sign, "Frosty\nEvent", { 26, 30, 116, 48 }, { Size = 23, Font = F.Party, Line = "5A0A1C", Thick = 2.5 })
	Kit.spark(sign, 20, 16, 26)

	-- place, time, coins
	local info = hang(root, "Info", 0, 1, { 10, -4, 330, 178 })
	local x = 0
	for _, w in Demo.Weather do
		local i = Kit.picture(info, w[1], { x, 0, 40, 40 })
		i:SetAttribute("Bob", x)
		local tip = Kit.words(info, w[2], { x - 10, -20, 60, 18 }, { Size = 10.5 })
		tip.Name, tip.Visible = "Tip", false
		x += 44
	end
	for _, w in { { "Ship", "Bundle", "Store" }, { "Chest", "Daily", "Login" } } do
		local hit = Kit.hit(info, w[1], { x, 0, 40, 40 }, { BackgroundTransparency = 1 })
		hit:SetAttribute("Open", w[3])
		hit:SetAttribute("Press", true)
		Kit.picture(hit, w[1], { 0, 0, 40, 40 }, { Name = "Picture" })
		local tip = Kit.words(info, w[2], { x - 10, -20, 60, 18 }, { Size = 10.5 })
		tip.Name, tip.Visible = "Tip", false
		x += 45
	end
	Kit.button(info, "More", { 1, 44, 62, 25 }, "More", 17):SetAttribute("More", true)
	Kit.picture(info, "Coin", { 1, 75, 38, 38 }, { Name = "Icon" })
	Kit.words(
		info,
		comma(Demo.Coins),
		{ 48, 75, 200, 38 },
		{ Size = 28, Fill = T.Coin, Align = "Left", Line = "2E1E08" }
	).Name =
		"Coins"
	Kit.words(info, Demo.Place, { 1, 116, 330, 32 }, { Size = 25, Align = "Left" })
	Kit.picture(info, "Clock", { 2, 151, 24, 24 })
	Kit.words(info, Demo.Clock, { 34, 151, 200, 24 }, { Size = 20, Align = "Left" }).Name = "Time"

	-- three slots
	local bar = hang(root, "Bar", 0.5, 1, { 0, -5, 259, 83 })
	for n, s in Demo.Slots do
		local hit = Kit.hit(bar, tostring(n), { (n - 1) * 88, 0, 83, 83 }, {
			BackgroundColor3 = Color3.fromHex("17191C"),
			BackgroundTransparency = 0.2,
		})
		hit:SetAttribute("Slot", n)
		hit:SetAttribute("Press", true)
		Kit.round(hit, 7)
		Kit.line(hit, 2, "0A0B0C")
		local rim = Kit.box(hit, { 0, 0, 83, 83 }, { Name = "Edge", ZIndex = 4 })
		Kit.round(rim, 7)
		Kit.line(rim, 2, "43474C", true)
		Kit.picture(hit, s[2], { 8, 5, 67, 67 }, {
			Name = "Picture",
			ImageTransparency = if n == 1 then 0 else 0.35,
			ImageColor3 = if n == 1 then Color3.new(1, 1, 1) else Color3.fromHex("5A6066"),
		})
		local key = Kit.box(hit, { 4, 4, 20, 20 }, {
			Name = "Key",
			BackgroundTransparency = 0.15,
			BackgroundColor3 = Color3.fromHex("0C0D0F"),
			ZIndex = 5,
		})
		Kit.round(key, 4)
		Kit.line(key, 1.5, "5A5E63", true)
		Kit.words(key, tostring(n), { 0, 0, 20, 19 }, { Size = 13, Thick = 0.5 })
		if n == 1 then
			Kit.words(hit, s[1], { 0, 50, 83, 31 }, { Size = 13.5 })
		else
			Kit.words(hit, s[1], { 0, 46, 83, 28 }, { Size = 22, Fill = (T :: any)[s[3]] })
		end
	end
	Kit.badge(bar["3"], 79, 3, "1")
	local arrow = Kit.picture(bar, "ArrowDown", { 2, -112, 80, 92 }, { Name = "Arrow", ZIndex = 6 })
	arrow:SetAttribute("Drop", true)
	Kit.picture(bar, "Glow", { -68, -176, 220, 220 }, {
		Name = "Heat",
		ImageColor3 = Color3.fromHex("FF2A2A"),
		ImageTransparency = 0.45,
		ZIndex = 0,
	})
	return g
end

function Screens.Login(): any
	local g, win = middle("Login", 1576, 488, -4, { 1760, 1032, 720 })
	local glass = Kit.glass(win, "Daily Login", { 0, 0, 1576, 488 }, {
		Round = 3,
		Head = { 16, 18, 1544, 104 },
		Title = { 62, 22, 700, 100 },
		Size = 72,
	})
	local streak = Kit.words(win, "Your Streak: " .. Demo.Streak, { 900, -56, 610, 54 }, {
		Size = 43,
		Fill = T.Streak,
		Align = "Right",
	})
	streak.Name = "Streak"

	-- the bar with one stop below each card
	local at = { 0.0595, 0.1995, 0.3395, 0.479, 0.614, 0.754, 0.9185 }
	local bar = Kit.box(glass, { 28, 413, 1522, 40 }, {
		Name = "Bar",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex("292A2B"),
	})
	Kit.round(bar, 20)
	Kit.line(bar, 4, "050505")
	Kit.line(bar, 3, "48494A", true)
	local full = Kit.box(bar, { 0, 0, 0, 0 }, {
		Name = "Full",
		Size = UDim2.fromScale(at[Demo.Streak] or 0, 1),
		BackgroundTransparency = 0,
	})
	Kit.round(full, 20)
	Kit.gradient(full, { "24CC48", "3CF460" })
	Kit.line(full, 3, "7CFF94", true)
	for n, d in Demo.Days :: any do
		local last = n == #Demo.Days
		local b = if last then { 1294, 67, 259, 314 } else { 23 + (n - 1) * 211.8, 153, 187, 228 }
		local card = Kit.card(glass, "Day" .. n, b, {
			Kind = d[3],
			Picture = d[1],
			Zoom = if last then 0.6 elseif d[1] == "Coins" then 0.84 elseif d[1] == "Coin" then 0.6 else 0.74,
			Edge = if last then 7 else 5,
			Pill = 0.53,
			Round = if last then 10 else 8,
		})
		local ink = if n == 1 then "6A6666" else Look.Ink
		Kit.words(card, "Day " .. n, { 0, if last then 12 else 8, b[3], if last then 60 else 46 }, {
			Size = if last then 57 else 40,
			Line = ink,
		})
		Kit.words(card, d[2], { 0, b[4] - (if last then 78 else 56), b[3], if last then 60 else 46 }, {
			Size = if last then 52 else 39,
		}).Name =
			"Amount"
		local here = n <= Demo.Streak
		local stop = Kit.box(bar, { 0, 0, 44, 44 }, {
			Name = "Stop" .. n,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(at[n], 0.5),
			BackgroundTransparency = 0,
			ZIndex = 3,
		})
		Kit.round(stop, 22)
		Kit.gradient(stop, if here then { "38E85C", "22C044" } else { "363738", "2C2D2E" })
		Kit.line(stop, 4, "050505")
		Kit.line(stop, 3, if here then "8CFFA0" else "525354", true).Name = "Rim"
		Kit.picture(stop, "Check", { 8, 8, 28, 28 }, { Visible = here, ZIndex = 4 })
	end
	local claim = Kit.button(win, "Green", { 20, 507, 197, 70 }, "Claim", 39)
	claim:SetAttribute("Claim", Demo.Streak)
	return g
end

local RARE = { Rare = "5C9CFF", Epic = "B468F0", Legendary = "FFC23A", Mythic = "FF5A5A" }

function Screens.Event(): any
	local g, win = middle("Event", 1163, 836, 40, { 1290, 991, 960 })
	-- golden frame: rust line, gold, dark line, inside
	local function frame(b: { number }, fill: { string }, round: number, z: number): any
		local out = Kit.box(win, b, { Name = "Frame", BackgroundTransparency = 0, ZIndex = z, Active = true })
		Kit.round(out, round)
		Kit.gradient(out, E.Frame)
		Kit.line(out, 3, E.Rust)
		local dark = Kit.box(out, { 9, 9, b[3] - 18, b[4] - 18 }, {
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromHex(E.Dark),
		})
		Kit.round(dark, round * 0.5)
		Kit.line(dark, 1.5, "9A5210")
		local inside = Kit.box(dark, { 5, 5, b[3] - 28, b[4] - 28 }, { Name = "Inside", BackgroundTransparency = 0 })
		Kit.round(inside, 3)
		Kit.gradient(inside, fill)
		return inside
	end
	local body = frame({ 0, 96, 1163, 740 }, E.Body, 14, 1)
	Kit.shade(body.Parent.Parent, { Blur = 34, Clear = 0.4, Down = 8, Grow = 3 })
	frame({ 4, 4, 1155, 108 }, E.Head, 8, 2)

	Kit.picture(win, "Crest", { 166, -84, 832, 114 }, { ZIndex = 5 })
	Kit.picture(win, "CornerL", { -42, -76, 226, 226 }, { ZIndex = 6 })
	Kit.picture(win, "CornerR", { 974, -76, 226, 226 }, { ZIndex = 6 })
	Kit.words(win, "Frosty Event", { 330, 32, 500, 64 }, {
		Size = 50,
		Font = F.Party,
		Fill = { "FFE79A", "FFB640" },
		Line = "4A0A14",
		Thick = 4,
	}).ZIndex =
		7
	local skip = Kit.button(win, "Gold", { 108, 32, 160, 58 })
	skip.Name = "Skip"
	skip.ZIndex = 7
	skip:SetAttribute("Price", Demo.Skip)
	Kit.words(skip, "SKIP ALL", { 0, 5, 160, 24 }, { Size = 21, Font = F.Plain, Line = "8A3E10", Thick = 2.5 })
	Kit.words(skip, utf8.char(0xE002) .. Demo.Skip, { 0, 28, 160, 21 }, {
		Size = 18,
		Font = F.Plain,
		Line = "8A3E10",
		Thick = 2,
	})
	Kit.candy(skip, 154, 8, 46)
	local purse = Kit.box(win, { 846, 28, 222, 62 }, {
		Name = "Purse",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex("4A0818"),
		ZIndex = 5,
	})
	Kit.round(purse, 5)
	Kit.line(purse, 2, E.Rust)
	Kit.gradient(Kit.line(purse, 3, "FFFFFF", true), E.Frame)
	Kit.picture(purse, "Ornament", { 18, 7, 48, 48 }, { Name = "Icon" })
	Kit.words(purse, comma(Demo.Ornaments), { 60, 0, 116, 60 }, { Size = 29, Line = "2A0410" }).Name = "Count"

	local close = Kit.hit(win, "Close", { 1066, -62, 104, 104 }, { BackgroundTransparency = 1, ZIndex = 20 })
	close:SetAttribute("Close", true)
	close:SetAttribute("Press", true)
	Kit.picture(close, "OrnamentX", { 0, 0, 104, 104 }, { Name = "Picture" })

	Kit.words(win, "Collect Ornaments from fishing and spend for the battlepass!", { 60, 114, 1043, 42 }, {
		Size = 32,
		Font = F.Party,
		Line = "3E0614",
	})

	-- the cards
	local well = Kit.box(win, { 24, 166, 1112, 522 }, {
		Name = "Well",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex(E.Well),
		ZIndex = 3,
	})
	Kit.round(well, 12)
	Kit.line(well, 5, "3A0512", true)
	Kit.shade(well, { Blur = 16, Clear = 0.35, Down = 4, Inside = true })
	local scroll = Kit.scroll(well, { 5, 5, 1102, 512 }, #Demo.Pass * 342 + 22, {
		Side = true,
		Bar = "1E020A",
		Thick = 13,
		Clear = 0,
	})
	for n, p in Demo.Pass :: any do
		local card = Kit.appear(Kit.box(scroll, { 16 + (n - 1) * 342, 10, 328, 486 }, {
			Name = "Reward" .. n,
			BackgroundTransparency = 0,
		}))
		card:SetAttribute("Reward", n)
		Kit.round(card, 12)
		Kit.gradient(card, E.Frame)
		Kit.line(card, 2, E.Rust)
		local face = Kit.box(card, { 9, 9, 310, 468 }, {
			Name = "Face",
			BackgroundTransparency = 0,
			ClipsDescendants = true,
		})
		Kit.round(face, 5)
		Kit.gradient(face, E.Card)
		Kit.line(face, 3, "6A0C22", true)
		Kit.picture(face, "Shine", { 12, 0, 330, 380 }, { ImageTransparency = 0.76 })
		Kit.words(card, p[1], { 12, 34, 304, 34 }, { Size = 28, Font = F.Plain, Line = "5A0A1C", Thick = 3 })
		Kit.words(card, p[2], { 12, 72, 304, 28 }, {
			Size = 22,
			Font = F.Plain,
			Fill = { RARE[p[2]], RARE[p[2]] },
			Line = "4A0A2A",
			Thick = 2.5,
		})
		Kit.picture(card, "Glow", { 54, 106, 220, 220 }, {
			ImageColor3 = Color3.fromHex("FFB0A0"),
			ImageTransparency = 0.72,
			ZIndex = 2,
		})
		Kit.picture(card, p[3], { 79, 132, 170, 170 }, { Name = "Picture", ZIndex = 3 }):SetAttribute("Bob", n)
		local take = Kit.button(card, "Gold", { 40, 363, 247, 78 }, comma(p[4]), 34, F.Plain)
		take.Name = "Take"
		take:SetAttribute("Take", p[4])
		Kit.candy(take, 226, 8, 56)
		local veil = Kit.box(card, { 9, 9, 310, 468 }, {
			Name = "Veil",
			BackgroundTransparency = 0.24,
			BackgroundColor3 = Color3.fromHex("52081A"),
			ZIndex = 8,
			Visible = n > 1,
			Active = true,
		})
		Kit.round(veil, 5)
		Kit.words(veil, "LOCKED", { 0, 204, 310, 60 }, {
			Size = 49,
			Font = F.Plain,
			Fill = { "FFF6E0", "FFF0D0" },
			Line = "3A0512",
			Thick = 5,
		})
		-- a locked card shows its name over the veil
		if n > 1 then
			Kit.words(veil, p[1], { 3, 25, 304, 34 }, { Size = 28, Font = F.Plain, Line = "3A0512", Thick = 3 })
			Kit.words(veil, p[2], { 3, 63, 304, 28 }, {
				Size = 22,
				Font = F.Plain,
				Fill = { RARE[p[2]], RARE[p[2]] },
				Line = "3A0512",
				Thick = 2.5,
			})
		end
		Kit.spark(card, 278, 12, 34)
		Kit.spark(card, 314, 26, 48)
		Kit.spark(card, 14, 468, 40)
	end

	-- the green banner
	local green = Kit.box(win, { 24, 700, 1112, 114 }, {
		Name = "Green",
		BackgroundTransparency = 0,
		ZIndex = 3,
		ClipsDescendants = true,
	})
	Kit.gradient(green, E.Green)
	Kit.picture(green, "Shine", { 40, 0, 400, 114 }, { ImageTransparency = 0.8 })
	Kit.picture(green, "Shine", { 790, 0, 260, 114 }, { ImageTransparency = 0.8 })
	Kit.line(green, 4, "2A0A14", true)
	Kit.words(green, "Frosty Spin", { 20, 12, 460, 54 }, { Size = 48, Font = F.Party, Line = "16361E", Thick = 4 })
	Kit.words(green, "Win the grand prize!", { 20, 63, 460, 38 }, {
		Size = 31,
		Font = F.Plain,
		Fill = { "FFE79A", "FFB640" },
		Line = "5A1410",
		Thick = 3,
	})
	local spin = Kit.button(win, "Gold", { 767, 715, 270, 84 }, "SPIN", 40, F.Plain)
	spin.Name = "SpinNow"
	spin:SetAttribute("Open", "Store")
	spin:SetAttribute("Jump", 464)
	Kit.candy(spin, 6, 54, 62, -20)
	Kit.picture(win, "Holly", { -40, 732, 88, 88 }, { ZIndex = 7 })
	Kit.picture(win, "Holly", { 1088, 732, 88, 88 }, { ZIndex = 7 }, true)
	return g
end

-- "BOOST Server Luck" is in the store and in the machine. s: 1 is the size of the store.
local function boost(parent: any, b: { number }, s: number, thin: boolean?): any
	local wide, high = b[3], b[4]
	local banner, inside = Kit.banner(parent, "Boost", b, "Luck")
	local c = wide / 2
	Kit.rays(inside, { 0, 0, wide, high }, c, high * 0.55, wide * 1.15, 0.35)
	Kit.picture(inside, "Glow", { c - 60 * s, high * 0.62 - 220 * s, 440 * s, 440 * s }, {
		ImageColor3 = Color3.fromHex("8CE8FF"),
		ImageTransparency = 0.35,
	})
	Kit.picture(banner, "Clover", { -8 * s, -14 * s, 240 * s, 240 * s }, { Name = "Picture", ZIndex = 5 })
		:SetAttribute("Swing", 4)
	Kit.words(
		banner,
		"BOOST",
		{ c - 232 * s, 12 * s, 200 * s, 58 * s },
		{ Size = 49 * s, Fill = T.Boost, Line = "0A0F08" }
	)
	Kit.words(banner, "Server Luck", { c - 30 * s, 12 * s, 270 * s, 58 * s }, { Size = 42 * s, Line = "0A0F08" })
	Kit.words(banner, Demo.Luck.From, { c - 140 * s, 82 * s, 100 * s, 96 * s }, {
		Size = 80 * s,
		Font = F.Heavy,
		Line = "0A0F08",
		Thick = 5 * s,
	})
	Kit.picture(banner, "ArrowRight", { c - 46 * s, 104 * s, 58 * s, 58 * s }, { Name = "Go", ZIndex = 5 })
		:SetAttribute("Nudge", true)
	local two = Kit.words(banner, Demo.Luck.To, { c + 8 * s, 78 * s, 130 * s, 104 * s }, {
		Size = 92 * s,
		Font = F.Heavy,
		Fill = T.Ice,
		Line = "3F6C86",
		Thick = 5 * s,
	})
	two:SetAttribute("Pulse", true)
	local small = Kit.words(banner, Demo.LuckText, { 0, 180 * s, wide, 22 * s }, {
		Size = 14.5 * s,
		Font = F.Small,
		Line = "0A0F08",
	})
	if thin then
		small.Position += UDim2.fromOffset(-34, 0)
	end
	Kit.gift(banner, { wide - 292 * s, 138 * s, 58 * s, 62 * s })
	Kit.price(banner, { wide - 226 * s, 105 * s, 212 * s, 92 * s }, Demo.Luck.Price, 46 * s)
	Kit.spark(banner, wide * 0.76, 22 * s, 52 * s, 20)
	Kit.spark(banner, wide * 0.898, 16 * s, 36 * s, 20)
	Kit.spark(banner, wide - 86 * s, 202 * s, 44 * s)
	return banner
end

function Screens.Luck(): any
	local g, win = middle("Luck", 938, 240, 0, { 1080, 760, 420 })
	local glass = Kit.glass(win, "Luck Machine", { 0, 0, 938, 240 }, {
		Head = { 17, 14, 904, 48 },
		Title = { 27, 12, 500, 48 },
		Size = 34,
		Close = 64,
	})
	boost(glass, { 17, 67, 904, 158 }, 0.72, true)
	return g
end

-- Red curtains, branches and lights around a stage
local function theatre(inside: any, wide: number, high: number, lights: { number })
	Kit.rays(inside, { 0, 0, wide, high }, lights[1] or wide / 2, high * 0.5, wide * 1.1, 0.86, "5C8CFF")
	for _, x in lights do
		local beam = Kit.picture(inside, "Beam", { x - 110, -8, 220, high * 0.92 }, { ImageTransparency = 0.25 })
		beam.ImageColor3 = Color3.fromHex("FFE6B0")
	end
	Kit.picture(inside, "Curtain", { 0, 0, high * 0.32, high }, { ZIndex = 2 })
	Kit.picture(inside, "Curtain", { wide - high * 0.32, 0, high * 0.32, high }, { ZIndex = 2 }, true)
	Kit.picture(inside, "Garland", { 186, -8, 300, 62 }, { ZIndex = 2, Rotation = -9 })
	Kit.picture(inside, "Garland", { wide - 486, -8, 300, 62 }, { ZIndex = 2, Rotation = 9 }, true)
	Kit.picture(inside, "Branch", { 0, -4, 236, 98 }, { ZIndex = 3 })
	Kit.picture(inside, "Branch", { wide - 236, -4, 236, 98 }, { ZIndex = 3 }, true)
	for n = 1, 9 do
		Kit.spark(inside, wide * (0.06 + n * 0.095), high * (0.24 + n * 7 % 5 * 0.13), 14, 0, "FFE9A8")
	end
end

local function banners(scroll: any): number
	boost(scroll, { 5, 5, 1328, 212 }, 1)

	-- the bundle
	local bundle, inside = Kit.banner(scroll, "Bundle", { 5, 240, 1328, 210 }, "Bundle")
	Kit.rays(inside, { 0, 0, 1328, 210 }, 664, 116, 1400, 0.86, "FF4A4A")
	Kit.picture(inside, "Branch", { 0, -6, 210, 88 }, { ZIndex = 2 })
	Kit.picture(inside, "Branch", { 1118, -6, 210, 88 }, { ZIndex = 2 }, true)
	Kit.picture(inside, "Poinsettia", { -20, 84, 150, 150 }, { ZIndex = 3 })
	Kit.picture(inside, "Poinsettia", { 1208, 24, 140, 140 }, { ZIndex = 1 }, true)
	Kit.picture(bundle, "OrnamentGold", { 24, 70, 62, 62 }, { ZIndex = 3 }):SetAttribute("Swing", 6)
	Kit.picture(bundle, "Medal", { 562, 0, 204, 50 }, { ZIndex = 5 })
	Kit.words(
		bundle,
		"Frosty Bundle",
		{ 15, 8, 500, 60 },
		{ Size = 48, Fill = T.Gold, Align = "Left", Line = "1C0A06" }
	)
	Kit.picture(bundle, "Clock", { 98, 68, 22, 22 }, { ZIndex = 5 })
	local ends = Kit.words(bundle, Demo.Ends, { 126, 66, 260, 26 }, {
		Size = 20,
		Fill = { "FF7A86", "F0485C" },
		Align = "Left",
	})
	ends.Name = "Ends"
	for n, i in ipairs(Demo.Bundle :: any) do
		local card = Kit.card(bundle, i[1], { 390 + (n - 1) * 142, 72, 122, 122 }, {
			Kind = "Secret",
			Picture = i[2],
			Zoom = 0.86,
			Edge = 3.5,
			Round = 7,
		})
		Kit.words(card, i[1], { -30, -14, 182, 28 }, { Size = 20.5, Fill = { "3CF4FF", "20D4F0" } })
	end
	Kit.spark(bundle, 652, 86, 60)
	Kit.spark(bundle, 1094, 40, 32, 0, "FFE27A")
	Kit.spark(bundle, 220, 108, 30, 0, "FFE27A")
	Kit.limited(bundle, { 1156, 14, 160, 44 })
	Kit.words(bundle, Demo.Bundle.Left, { 920, 76, 278, 38 }, { Size = 28, Fill = T.Red, Align = "Right" }).Name =
		"Left"
	Kit.words(bundle, Demo.Bundle.All, { 1200, 78, 116, 38 }, { Size = 23, Align = "Left" })
	Kit.gift(bundle, { 1063, 143, 53, 56 })
	Kit.price(bundle, { 1123, 115, 192, 84 }, Demo.Bundle.Price, 45)

	-- the spins
	local spins, stage = Kit.banner(scroll, "Spins", { 5, 474, 1328, 296 }, "Show")
	theatre(stage, 1328, 296, { 500, 690, 880 })
	Kit.words(
		spins,
		"Frosty Spins",
		{ 32, 20, 420, 62 },
		{ Size = 51, Font = F.Party, Align = "Left", Line = "0A0F1E" }
	)
	local pill = Kit.box(spins, { 40, 84, 330, 50 }, { Name = "Time", BackgroundTransparency = 0, ZIndex = 5 })
	Kit.round(pill, 12)
	Kit.gradient(pill, { "FF2C44", "D0102C" })
	Kit.line(pill, 2.5, "3A0410")
	Kit.picture(pill, "Clock", { 14, 11, 28, 28 }, { ZIndex = 5 })
	Kit.words(pill, Demo.Ends, { 52, 0, 270, 48 }, { Size = 23, Align = "Left" }).Name = "Ends"
	Kit.words(
		spins,
		"Spin the wheel for\nlanterns, boats and pets!",
		{ 40, 148, 340, 60 },
		{ Size = 21, Align = "Left" }
	)
	for n, name in ipairs(Demo.Spins :: any) do
		local x = 310 + n * 190
		Kit.picture(spins, "Stage", { x - 92, 226, 184, 62 }, { ZIndex = 4 })
		Kit.picture(spins, name, { x - 84, 78, 168, 168 }, { ZIndex = 5 }):SetAttribute("Bob", n * 3)
	end
	Kit.limited(spins, { 1130, 20, 160, 46 })
	Kit.gift(spins, { 1046, 198, 56, 60 })
	Kit.price(spins, { 1112, 172, 194, 88 }, Demo.Spins.Price, 47)

	-- the crate
	local crate, purple = Kit.banner(scroll, "Crate", { 5, 794, 1328, 236 }, "Crate")
	Kit.rays(purple, { 0, 0, 1328, 236 }, 664, 130, 1400, 0.86, "D8B8FF")
	for n = 1, 16 do
		Kit.spark(purple, n * 81 - 24, 26 + n * 67 % 190, 13 + n % 3 * 6)
	end
	Kit.words(crate, "Skin Crate", { 364, 4, 600, 54 }, { Size = 42 })
	for n, i in Demo.Crate do
		local big = n == 4
		local s = if big then 158 elseif n == 1 or n == 7 then 118 else 132
		local x = 220 + (n - 1) * 142
		local p = Kit.picture(crate, i[2], { x - s / 2, 118 - s / 2, s, s }, {
			ZIndex = if big then 5 else 4,
			ImageTransparency = if n == 1 or n > 5 then 0.35 else 0,
		})
		p:SetAttribute("Bob", n)
		Kit.words(crate, i[1], { x - 80, 184, 160, 32 }, {
			Size = if big then 25 else 21,
			Fill = { "FFFFFF", i[3] },
			Line = "1E0E4A",
		})
	end
	local open = Kit.button(crate, "Robux", { 1140, 150, 172, 74 }, "Open", 40)
	open:SetAttribute("Crate", true)

	-- the egg
	local egg, night = Kit.banner(scroll, "Egg", { 7, 1054, 1314, 373 }, "Show")
	theatre(night, 1314, 373, { 232 })
	Kit.picture(night, "Holly", { -8, 288, 92, 92 }, { ZIndex = 4 })
	Kit.picture(night, "Holly", { 1230, 288, 92, 92 }, { ZIndex = 4 }, true)
	Kit.picture(night, "OrnamentGold", { 66, 66, 54, 54 }, { ZIndex = 3 }):SetAttribute("Swing", 6)
	Kit.picture(egg, "BellBow", { 1156, 0, 90, 90 }, { ZIndex = 3 }):SetAttribute("Swing", 5)
	Kit.picture(egg, "Stage", { 106, 270, 254, 86 }, { ZIndex = 4 })
	Kit.picture(egg, "Globe", { 118, 62, 230, 230 }, { Name = "Picture", ZIndex = 5 }):SetAttribute("Swing", 2)
	Kit.limited(egg, { 35, 26, 139, 41 })
	Kit.words(egg, "Frosty Egg", { 357, 8, 600, 54 }, { Size = 42 })
	local eye = Kit.hit(egg, "Eye", { 1258, 14, 38, 38 }, { BackgroundColor3 = Color3.fromHex("23202E"), ZIndex = 8 })
	eye:SetAttribute("Press", true)
	eye:SetAttribute("Look", true)
	Kit.round(eye, 19)
	Kit.picture(eye, "Eye", { 6, 6, 26, 26 }, { Name = "Picture" })
	local place = {
		{ 422, 81, 97 },
		{ 530, 77, 106 },
		{ 646, 77, 106 },
		{ 762, 73, 112 },
		{ 885, 66, 131 },
		{ 1026, 57, 149 },
	}
	for n, i in Demo.Egg do
		local p = place[n]
		local card = Kit.card(egg, i[2], { p[1], p[2], p[3], p[3] }, {
			Kind = i[4],
			Picture = i[3],
			Zoom = 0.84,
			Edge = 3,
			Round = 6,
			Pill = 0.5,
		})
		card.ZIndex = 4
		local size = p[3] * 0.165
		Kit.words(card, i[1], { 0, -size * 0.75, p[3], size * 1.3 }, { Size = size + 1 }).Name = "Chance"
		local row = Kit.row(card, { 0, p[3] - 24, p[3], 20 }, 2)
		Kit.picture(row, i[5], { 0, 0, p[3] * 0.12, p[3] * 0.12 })
		Kit.fit(Kit.words(row, i[2], { 0, 0, 0, 20 }, { Size = p[3] * 0.1 + 1 })).LayoutOrder = 1
	end
	for n, cost in Demo.EggPrices do
		local x = 400 + (n - 1) * 313
		local hit = Kit.price(egg, { x, 212, 226, 97 }, cost, 52)
		Kit.words(hit, "X" .. n * 2 - 1, { 63, -15, 100, 30 }, { Size = 25 })
		Kit.gift(egg, { x - 61, 256, 54, 56 })
	end
	local help = Kit.row(egg, { 260, 322, 800, 34 }, 12)
	for n, h in Demo.EggHelp do
		Kit.picture(help, h[1], { 0, 0, 28, 28 }, { LayoutOrder = n * 2 })
		Kit.fit(Kit.words(help, h[2], { 0, 0, 0, 34 }, { Size = 20 })).LayoutOrder = n * 2 + 1
	end

	-- coins
	Kit.words(scroll, "Popular Items", { 0, 1448, 1338, 60 }, { Size = 45 }).Name = "Popular"
	for n, c in Demo.Coinpacks :: any do
		local card = Kit.card(scroll, c[1], { 206 + (n - 1) * 320, 1530, 286, 230 }, {
			Kind = c[4],
			Picture = c[2],
			Zoom = 0.44,
			Pill = 0.4,
		})
		Kit.words(card, c[1], { 0, 104, 286, 48 }, { Size = 36, Fill = T.Coin, Line = "2E1E08" })
		Kit.price(card, { 48, 156, 190, 58 }, c[3], 34)
	end
	return 1784
end

function Screens.Store(): any
	local g, win = middle("Store", 1385, 696, 26, { 1500, 879, 850 })
	local glass = Kit.glass(win, "Exclusive Store", { 0, 0, 1385, 696 }, {
		Round = 14,
		Head = { 16, 16, 1352, 63 },
		Close = 96,
		Clear = 0.2,
	})
	Kit.words(glass, "Exclusive Store", { 340, 16, 290, 54 }, { Size = 34 }).Name = "Title"
	local chips = {
		{ "Skin Crate", "Crate", 635, 134, 784 },
		{ "Enchant", "Enchant", 782, 133 },
		{ "Coins", "Coins", 926, 114, 1448 },
	}
	for _, c in chips :: { any } do
		local hit = Kit.button(glass, c[2], { c[3], 25, c[4], 36 })
		hit.Name = c[1]
		hit.Face.UIGradient.Rotation = 0
		if c[5] then
			hit:SetAttribute("Jump", c[5])
		else
			hit:SetAttribute("Open", "Enchants")
		end
		local row = Kit.row(hit, { 0, 0, c[4], 32 }, 4)
		if c[1] ~= "Skin Crate" then
			Kit.picture(row, if c[1] == "Coins" then "Coin" else "StoneGrey", { 0, 0, 25, 25 })
		end
		Kit.fit(Kit.words(row, c[1], { 0, 0, 0, 32 }, { Size = 20.5, Line = Look.Button[c[2]].Ink, Thick = 2 })).LayoutOrder =
			1
	end
	local back = Kit.box(glass, { 16, 80, 1352, 600 }, {
		Name = "Back",
		BackgroundTransparency = 0.72,
		BackgroundColor3 = Color3.fromHex("6A6E78"),
	})
	Kit.round(back, 8)
	local scroll = Kit.scroll(glass, { 16, 80, 1350, 600 }, 1784)
	scroll.CanvasSize = UDim2.fromOffset(0, banners(scroll))

	local wheel = Kit.hit(win, "Wheel", { 88, -70, 144, 144 }, { BackgroundTransparency = 1, ZIndex = 12 })
	wheel:SetAttribute("Press", true)
	wheel:SetAttribute("Jump", 464)
	Kit.picture(wheel, "Wheel", { 0, 0, 144, 144 }):SetAttribute("Spin", 24)
	Kit.words(wheel, "Spin Wheel", { -10, 6, 150, 34 }, { Size = 23, Fill = T.Boost }).Rotation = -15
	return g
end

function Screens.Enchants(): any
	local g, win = middle("Enchants", 1472, 592, 0, { 1600, 860, 680 })
	local glass = Kit.glass(win, "Enchant Store", { 0, 0, 1028, 592 }, {
		Round = 12,
		Head = { 16, 19, 996, 56 },
		Title = { 27, 18, 600, 56 },
		Size = 46,
		Rocks = true,
		Close = 80,
	})
	for n, s in Demo.Stones :: any do
		local banner, inside = Kit.banner(glass, s.Name, { 16, 88 + (n - 1) * 229, 996, 219 }, s.Kind)
		Kit.tiles(inside, "Dots", { 0, 0, 996, 219 }, 48, 48, 0.9, "FFFFFF")
		Kit.rays(inside, { 0, 0, 996, 219 }, 726, 110, 1200, 0.7)
		if n == 1 then
			Kit.shade(banner, { Blur = 22, Hex = "FFC84A", Clear = 0.35, Grow = 2 })
			local ring = Kit.box(inside, { 561, -54, 330, 330 }, { Name = "Ring" })
			Kit.round(ring, 165)
			Kit.line(ring, 4, "FFC63A", true)
		end
		Kit.picture(banner, "Glow", { 586, -30, 280, 280 }, { ImageTransparency = 0.4, ZIndex = 3 })
		Kit.picture(banner, s.Picture, { 612, -3, 226, 226 }, { Name = "Picture", ZIndex = 5 })
			:SetAttribute("Bob", n * 2)
		Kit.words(banner, s.Name, { 17, 12, 580, 58 }, {
			Size = 46,
			Align = "Left",
			Fill = if n == 1 then T.Super else T.Stone,
			Turn = 0,
		}).Name =
			"Title"
		local box = Kit.box(banner, { 18, 91, 485, 115 }, {
			Name = "Chances",
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromHex(if n == 1 then "22384A" else "1E1430"),
			ZIndex = 5,
		})
		Kit.round(box, 6)
		Kit.line(box, 2, "0A0B10", true)
		local list = Kit.scroll(box, { 0, 14, 485, 99 }, math.ceil(#s / 2) * 20 + 4, { Thick = 8 })
		for k, c in ipairs(s) do
			Kit.words(list, c[1], { if k % 2 == 1 then 6 else 246, (k - 1) // 2 * 20, 232, 20 }, {
				Size = 17,
				Fill = { c[2], c[2] },
			})
		end
		Kit.words(banner, s.Text, { 18, 72, 485, 28 }, { Size = 18, Fill = { "FFFFFF", "D8FFD8" } }).ZIndex = 6
		Kit.price(banner, { 823, 142, 169, 72 }, s.Price, 39)
		Kit.spark(banner, 878, 92, 74, 14)
		Kit.spark(banner, if n == 1 then 628 else 782, 180, 52, 14)
		if n == 1 then
			Kit.spark(banner, 780, 54, 42, 14)
		end
	end

	local index = Kit.box(win, { 1048, 84, 424, 424 }, {
		Name = "Index",
		BackgroundTransparency = 0.14,
		BackgroundColor3 = Color3.fromHex(Look.Glass.Body),
		Active = true,
	})
	Kit.round(index, 9)
	Kit.line(index, 4, "000000")
	Kit.tiles(index, "Rocks", { 6, 6, 412, 412 }, 74, 74, 0.86)
	Kit.words(index, "Index", { 0, 8, 424, 76 }, { Size = 68, Fill = T.Index, Line = "0A0A0C" })
	local row = Kit.box(index, { 8, 87, 408, 39 }, {
		Name = "Stone",
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromHex("2A2C30"),
		ZIndex = 3,
	})
	local both = Kit.row(row, { 0, 0, 408, 39 }, 12)
	Kit.picture(both, Demo.IndexStone[2], { 0, 0, 34, 34 })
	local name = Kit.fit(Kit.words(both, Demo.IndexStone[1], { 0, 0, 0, 38 }, {
		Size = 21.5,
		Font = F.Plain,
		Fill = { "2CF09A", "20C4F0", "2A8CFF" },
		Turn = 0,
	}))
	name.LayoutOrder = 1
	local scroll = Kit.scroll(index, { 6, 130, 412, 288 }, #Demo.Index * 67 + 6, { Thick = 7 })
	for n, i in Demo.Index do
		local y = (n - 1) * 67
		local line = Kit.appear(Kit.box(scroll, { 0, y, 412, 64 }, { Name = i[1] }))
		Kit.words(line, i[1], { 0, 4, 412, 32 }, { Size = 27, Fill = { "FFFFFF", i[2] }, Line = "0A0A0C" }).UIGradient.Color =
			Kit.colors({ i[2], i[2] })
		Kit.words(line, i[3], { 0, 34, 412, 26 }, { Size = 19.5, Line = "0A0A0C" })
	end
	return g
end

Screens.Order = { "Hud", "Login", "Event", "Luck", "Store", "Enchants" }

-- For Studio's command bar: puts all screens into StarterGui, so you can move and recolor them by hand.
function Screens.edit()
	local StarterGui = game:GetService("StarterGui")
	local old = StarterGui:FindFirstChild("NightHarbor")
	if old then
		old:Destroy()
	end
	local holder = Kit.new("ScreenGui", { Name = "NightHarbor", ResetOnSpawn = false }, StarterGui)
	for _, name in Screens.Order do
		(Screens :: any)[name]().Parent = holder
	end
end

return Screens
