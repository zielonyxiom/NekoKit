--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Screens: every screen of the style, built from Kit and filled with Demo. Each function gives back one ScreenGui.
-- Attributes tell Live what a thing does: Open = "Bag", Close, Press, Choice, Hero, Item, Do. Motion.Loops has the endless ones.
local Demo = require(script.Parent.Demo)
local Images = require(script.Parent.Images)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Screens = {}
local T, say = Look.Text, Kit.say
type Box = { number }

local function comma(n: number): string
	local s = string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,")))
	return (string.gsub(s, "^,", ""))
end

local function hero(picture: string): Demo.Hero
	for _, h in Demo.Heroes do
		if h.Picture == picture then
			return h
		end
	end
	return Demo.Heroes[1]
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

-- A window in the middle of its own screen, or hanging at the right edge below its button.
local function window(name: string, b: Box, fits: { number }, side: boolean?): (any, any)
	local g, root = gui(name, 40, false, fits)
	g:SetAttribute("Window", true)
	g:SetAttribute("Dark", if side then 0.62 else 0.35)
	local dim = Kit.new("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromHex("0A0614"),
		BackgroundTransparency = 0.35,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, g)
	dim:SetAttribute("Close", true)
	local win = Kit.box(root, { 0, 0, b[3], b[4] }, {
		Name = "Window",
		AnchorPoint = Vector2.new(if side then 1 else 0.5, if side then 0 else 0.5),
		Position = if side then UDim2.new(1, b[1], 0, b[2]) else UDim2.new(0.5, b[1], 0.5, b[2]),
	})
	Kit.new("UIScale", { Name = "Pop" }, win)
	Kit.box(win, { 0, 0, b[3], b[4] }, { Name = "Solid", Active = true, ZIndex = 0 })
	return g, win
end

-- The big window that nearly all screens use: golden frame, ribbon, cross
local function big(name: string, title: string): (any, any)
	local g, win = window(name, { 0, 14, 1594, 942 }, { 1720, 1048, 1030 })
	Kit.frame(win, "Frame", { 0, 0, 1594, 942 }, true)
	Kit.ribbon(win, title, { 455, -46, 684, 85 }, 28)
	Kit.close(win, { 1519, -26, 88, 88 })
	return g, win
end

-- Hangs a box on an edge of the screen. ax, ay: 0 left or top, 1 right or bottom.
local function hang(parent: any, name: string, ax: number, ay: number, b: Box): any
	return Kit.box(parent, { 0, 0, b[3], b[4] }, {
		Name = name,
		AnchorPoint = Vector2.new(ax, ay),
		Position = UDim2.new(ax, b[1], ay, b[2]),
	})
end

-- The village and everybody who fights in it. Live lets them jump, hit and fall.
function Screens.Stage(): any
	local g, root = gui("Stage", 1, true, { 1500, 1048, 1048 })
	Kit.picture(g, "Village", { 0, 0, 0, 0 }, {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 0,
	})
	local field = Kit.box(root, { 0, 0, 1500, 500 }, {
		Name = "Field",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 60),
		ZIndex = 2,
	})
	for i, p in Demo.Team do
		local h, at = hero(p), Screens.Places.Hero[i]
		Screens.stand(field, "Hero" .. i, p, at[1], at[2], h.Health, h.Energy, false)
	end
	for i, e in Demo.Enemies do
		local at = Screens.Places.Foe[i]
		Screens.stand(field, "Foe" .. i, e[1], at[1], at[2], e[2], 0, true)
	end
	return g
end

-- Somebody who fights. x, y: where the feet are on the field. The boss is wider than the others.
function Screens.stand(
	field: any,
	name: string,
	picture: string,
	x: number,
	y: number,
	full: number,
	energy: number,
	foe: boolean
): any
	local s = Kit.box(field, { x, y, 200, 200 }, { Name = name, AnchorPoint = Vector2.new(0.5, 1), ZIndex = y // 10 })
	Kit.box(
		s,
		{ 48, 178, 104, 14 },
		{ Name = "Shadow", BackgroundTransparency = 0.55, BackgroundColor3 = Color3.new(0, 0, 0) }
	)
	local wide = if picture == "Boss" then 340 else 100
	local size = if picture == "Boss" then { 100, 192, 430, 352 } else { 100, 190, 200, 200 }
	Kit.picture(s, picture, size, { Name = "Body", AnchorPoint = Vector2.new(0.5, 1) }, foe and picture ~= "Boss")
	local bar = Kit.box(s, { 100 - wide / 2, if picture == "Boss" then -200 else -18, wide, 28 }, {
		Name = "Life",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex(Look.Ink),
		ZIndex = 6,
	})
	Kit.full(Kit.box(bar, { 2, 2, wide - 4, 15 }, { Name = "Health" }), Look.Bar.Health, 1)
	Kit.full(Kit.box(bar, { 2, 19, wide - 4, 7 }, { Name = "Energy" }), Look.Bar.Energy, energy)
	say(bar, tostring(full), wide / 2, 11, 10)
	return s
end

Screens.Places = { -- where the feet are: back left, back right, front right, front left, and the enemies
	Hero = { { 180, 330 }, { 300, 225 }, { 520, 225 }, { 420, 330 } },
	Foe = { { 1330, 330 }, { 1210, 225 }, { 1110, 330 } },
	Boss = { { 1190, 340 } },
}

-- The card of one fighter at the bottom of the HUD
function Screens.fighter(team: any, i: number, p: string): any
	local h = hero(p)
	local c = Kit.hit(team, p, { (i - 1) * 354.5, 0, 339, 146 })
	c:SetAttribute("Press", true)
	c:SetAttribute("Hero", p)
	c:SetAttribute("Open", "Hero")
	Kit.panel(c, "Panel", { 0, 0, 339, 146 })
	local rim = Kit.box(c, { 4, 4, 331, 138 }, { Name = "Edge", ZIndex = 3 })
	Kit.rim(rim, (Look.Rare :: any)[h.Rare], 4)
	local hole = Kit.well(c, "Hole", { 12, 12, 122, 122 }, "191230")
	local clip = Kit.box(hole, { 5, 5, 112, 112 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 3 })
	Kit.picture(clip, p, { -30, -2, 186, 186 }, { Name = "Picture" })
	say(c, h.Name, 142, 28, 12, nil, "Left").Name = "Title"
	Kit.picture(c, h.Class, { 144, 42, 22, 22 })
	Kit.picture(c, h.Kind, { 171, 42, 22, 22 })
	Kit.stars(c, 200, 41, h.Stars, 23)
	say(c, "LV" .. h.Level, 326, 57, 12, T.Gold, "Right").Name = "Level"
	Kit.bar(c, "Health", { 141, 67, 186, 34 }, Look.Bar.Health, 1, `{h.Health} / {h.Health}`, 12)
	Kit.bar(c, "Energy", { 141, 101, 186, 34 }, Look.Bar.Energy, h.Energy, "", 12)
	return c
end

function Screens.Hud(): any
	local g, root = gui("Hud", 30, true, { 1790, 1048, 960 }, true)
	local P = Demo.Player

	local top = hang(root, "Top", 0.5, 0, { 106, 18, 1621, 134 })
	local lv = Kit.frame(top, "Level", { 0, 3, 258, 54 })
	say(lv, "LV", 17, 30, 13, T.Gold, "Left")
	say(lv, tostring(P.Level), 66, 29, 18, T.Gold).Name = "Now"
	Kit.bar(lv, "Xp", { 90, 12, 154, 31 }, Look.Bar.Level, P.Xp / P.Need, `PLAYER XP {P.Xp}/{P.Need}`, 9)
	local ranks = Kit.button(top, "Ranks", { 272, 3, 95, 78 }, "Sand", nil, nil, 13)
	Kit.picture(ranks.Face, "Ranks", { 24, 3, 48, 48 }, { Name = "Picture" })
	say(ranks.Face, "RANKS", 48, 62, 11.5)
	ranks:SetAttribute("Open", "Players")

	local wave = Kit.frame(top, "Wave", { 378, 0, 526, 130 }, true)
	say(wave, "WAVE " .. Demo.Wave.Now, 263, 52, 31, T.Gold).Name = "Now"
	say(wave, "BEST " .. Demo.Wave.Best, 24, 100, 12.8, T.Dim, "Left").Name = "Best"
	say(wave, "BOSS IN 2", 242, 100, 12.8, T.Red).Name = "Boss"
	Kit.picture(wave, "Fire", { 320, 78, 32, 32 }, { ZIndex = 5 })
	say(wave, "2,367", 502, 99, 15.4, T.Orange, "Right").Name = "Power"

	local gifts = Kit.button(top, "Rewards", { 915, 3, 95, 78 }, "Mint", nil, nil, 13)
	Kit.picture(gifts.Face, "Rewards", { 24, 3, 48, 48 }, { Name = "Picture" })
	say(gifts.Face, "REWARDS", 48, 62, 11.5)
	gifts:SetAttribute("Do", "Rewards")

	local purse = Kit.frame(top, "Purse", { 1024, 3, 504, 76 })
	Kit.picture(purse, "GemPink", { 16, 16, 42, 42 })
	say(purse, comma(P.Rubies), 66, 39, 19, T.Pink, "Left").Name = "Rubies"
	Kit.picture(purse, "GemBlue", { 167, 16, 42, 42 }, { Name = "Gem" })
	say(purse, comma(P.Gems), 219, 39, 20, T.Aqua, "Left").Name = "Gems"
	Kit.button(purse, "More", { 437, 11, 55, 57 }, "Green", "+", 17):SetAttribute("Do", "Gems")
	local gear = Kit.button(top, "Gear", { 1541, 3, 78, 78 }, "Silver")
	Kit.picture(gear.Face, "Gear", { 13, 10, 52, 52 }, { Name = "Picture" })
	gear:SetAttribute("Open", "Settings")

	local play = hang(root, "Play", 0.5, 0, { -60, 157, 684, 64 })
	Kit.button(play, "Pause", { 0, 0, 218, 63 }, "Purple", "PAUSE", 16.6):SetAttribute("Do", "Pause")
	local fast = Kit.button(play, "Speed", { 234, 0, 215, 63 }, "Blue", "1x", 16.6)
	Kit.picture(fast.Face, "Fast", { 9, 7, 40, 40 }, { Name = "Picture" })
	fast.Face.Words.Position += UDim2.fromOffset(20, 0)
	fast:SetAttribute("Do", "Speed")
	Kit.button(play, "Auto", { 463, 0, 218, 63 }, "Green", "AUTO", 16.6):SetAttribute("Do", "Auto")

	local who = hang(root, "Who", 1, 0, { -15, 128, 438, 70 })
	local players = Kit.button(who, "Players", { 0, 0, 349, 68 }, "Purple", nil, nil, 18)
	Kit.picture(players.Face, "Players", { 9, 6, 48, 48 }, { Name = "Picture" })
	say(players.Face, "PLAYERS", 164, 23, 16)
	say(players.Face, `+{P.Boost}% FRIEND BOOST`, 164, 49, 11.5, T.Green)
	local many = Kit.button(players.Face, "Many", { 273, 6, 66, 46 }, "Gold", tostring(#Demo.Players), 15, 8)
	many.Interactable = false
	players:SetAttribute("Open", "Players")
	local stats = Kit.hit(who, "Stats", { 361, 0, 76, 68 })
	stats:SetAttribute("Press", true)
	stats:SetAttribute("Open", "Stats")
	Kit.panel(stats, "Panel", { 0, 0, 76, 68 })
	for i, w in { 38, 27, 15 } do
		Kit.box(stats, { 20, 7 + i * 13, w, 9 }, {
			Name = "Line",
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromHex(({ "F04650", "50AAFF", "5ADC6E" })[i]),
			ZIndex = 4,
		})
	end

	local menu = hang(root, "Menu", 0, 0.5, { 20, 17, 114, 830 })
	for i, m in Demo.Menu do
		local shop = m[1] == "SHOP"
		local b =
			Kit.button(menu, m[1], { 0, (i - 1) * 116.6 + (if shop then 18 else 0), 113, 110 }, m[3], nil, nil, 17)
		Kit.picture(b.Face, m[2], { 27, 8, 58, 58 }, { Name = "Picture" })
		say(b.Face, m[1], 56, 83, 11.8)
		if m[3] == "Locked" then
			say(b.Face, "LV. 50", 56, 66, 14.5, T.Gold).Name = "Need"
			b:SetAttribute("Do", "Locked")
		elseif m[1] == "PLAY" or shop then
			b:SetAttribute("Do", m[1])
		else
			b:SetAttribute("Open", string.sub(m[1], 1, 1) .. string.lower(string.sub(m[1], 2)))
		end
		if m[1] == "HEROES" then
			Kit.dot(b, 104, 8)
		end
		if shop then
			local light = Kit.box(b, { -5, -5, 123, 120 }, { Name = "Light", ZIndex = 0 })
			Kit.rim(light, "FF6ACB", 8)
			light.Rim.Transparency = 0.7
			light:SetAttribute("Breathe", true)
		end
	end

	local event = hang(root, "Event", 1, 1, { -8, -15, 200, 360 })
	local winter = Kit.button(event, "Winter", { 0, 15, 198, 146 }, "Event", nil, nil, 22)
	Kit.picture(winter.Face, "Winter", { 60, 8, 78, 78 }, { Name = "Picture" })
	say(winter.Face, "FROSTFEST", 99, 107, 18.4)
	winter:SetAttribute("Do", "Event")
	Kit.dot(winter, 190, 12)
	say(event, "7D LEFT", 86, 10, 18, T.Gold)
	local tag = Kit.panel(
		event,
		"Tag",
		{ 16, 169, 166, 42 },
		{ Body = "3A0D2F", Light = "6A194C", Shade = "2C0A25", Dark = "240820" }
	)
	say(tag, "LIMITED!", 83, 21, 13.7)
	local summon = Kit.button(event, "Summon", { 0, 215, 198, 145 }, "Summon", nil, nil, 22)
	local orb = Kit.picture(summon.Face, "Orb", { 61, 9, 76, 76 }, { Name = "Picture" })
	orb:SetAttribute("Bob", 2)
	say(summon.Face, "SUMMON", 99, 107, 21.3)
	summon:SetAttribute("Do", "Summon")

	local team = hang(root, "Team", 0.5, 1, { 6, -15, 1400, 146 })
	for i = 1, 4 do
		Screens.fighter(team, i, Demo.Team[5 - i])
	end
	return g
end

function Screens.Boss(): any
	local B = Demo.Boss
	local g, win = window("Boss", { 0, 0, 1448, 898 }, { 1560, 1048, 940 })
	win:SetAttribute("Bang", true)
	Kit.frame(win, "Frame", { 0, 0, 1448, 898 }, true)
	say(win, "A SECRET BOSS APPEARED!", 716, 64, 32, T.Mint).Name = "Title"
	local stage = Kit.well(win, "Stage", { 34, 108, 680, 550 }, "1B1433")
	local glow = Kit.box(stage, { 40, 30, 600, 490 }, { Name = "Rays", ZIndex = 2, ClipsDescendants = true })
	for i = 0, 5 do -- a sun of blocks behind him
		local r = Kit.box(glow, { 300, 245, 1000, 26 + i % 2 * 12 }, {
			Name = "Ray",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0.9,
			BackgroundColor3 = Color3.fromHex(T.Gold),
			Rotation = i * 30,
		})
		r:SetAttribute("Spin", 8)
	end
	Kit.picture(stage, "Boss", { 340, 284, 616, 504 }, { AnchorPoint = Vector2.new(0.5, 0.5), Name = "Picture" })
		:SetAttribute("Bob", 1)

	say(win, B.Name, 1077, 139, 25, T.Gold).Name = "Boss"
	say(win, B.Power, 745, 193, 16.5, T.Gold, "Left")
	say(win, B.Loot, 745, 238, 13.7, T.Green, "Left")
	Kit.button(win, "Info", { 745, 274, 275, 65 }, "Blue", "MORE INFO", 15):SetAttribute("Do", "Info")
	say(win, "HIS TREASURES (TAP FOR STATS)", 745, 380, 13, T.Gold, "Left").Name = "Treasure"
	for i, t in B.Treasures do
		local x, y = 745 + (i - 1) % 6 * 110, 396 + (i - 1) // 6 * 110
		local s = Kit.appear(Kit.slot(win, t[1], { x, y, 96, 98 }, t[1], t[2], true))
		s:SetAttribute("Treasure", i)
	end
	say(win, "ULTRA RARE: THE LAST THREE", 1086, 532, 13.7, T.Pink, "Left", 320)

	Kit.button(win, "Always", { 214, 630, 434, 58 }, "Red", "ALWAYS FIGHT HIM (AUTO)", 12.6)
		:SetAttribute("Do", "Always")
	Kit.button(win, "Never", { 794, 630, 434, 58 }, "Grey", "NEVER SHOW HIM AGAIN", 12.6):SetAttribute("Do", "Never")
	Kit.button(win, "Fight", { 214, 701, 434, 116 }, "Red", "FIGHT!", 27):SetAttribute("Do", "Fight")
	Kit.button(win, "Ignore", { 794, 701, 434, 116 }, "Grey", `IGNORE ({B.Wait})`, 23.5):SetAttribute("Do", "Ignore")
	return g
end

-- Tabs that share a row
local function tabs(
	win: any,
	set: string,
	list: { string },
	x: number,
	y: number,
	wide: number,
	gap: number,
	size: number,
	high: number
)
	for i, name in list do
		Kit.tab(win, set, name, { x + (i - 1) * (wide + gap), y, wide, high }, string.upper(name), size, i == 1)
	end
end

function Screens.Settings(): any
	local g, win = big("Settings", "SETTINGS")
	tabs(win, "Page", { "Game", "Audio", "Help" }, 42, 66, 496, 8, 15, 68)
	Kit.picture(win.Game.Face, "Gear", { 12, 13, 38, 38 }, { Name = "Picture" })
	for _, page in { "Game", "Audio", "Help" } do
		local rows = Demo.Settings[page]
		local s = Kit.scroll(win, "Page" .. page, { 42, 152, 1534, 748 }, #rows * 127.6)
		s.Visible = page == "Game"
		for i, r in rows do
			local row = Kit.appear(Kit.panel(s, r[2], { 0, (i - 1) * 127.6, 1506, 118 }))
			Kit.picture(row, r[1], { 24, 24, 68, 68 }, { Name = "Picture" })
			say(row, r[2], 115, 37, 18, nil, "Left")
			local two = string.find(r[3], "\n") ~= nil
			local sub = say(row, r[3], 115, if two then 80 else 71, 11.5, T.Dim, "Left")
			sub.Size = UDim2.fromOffset(1000, 44)
			sub.LineHeight = 1.7
			if r[4] then
				local on = r[4][1]
				local b = Kit.button(
					row,
					"Answer",
					{ 1238, 10, 248, 92 },
					if on == "OFF" then "Grey" else "Green",
					on,
					18,
					18
				)
				b:SetAttribute("Setting", r[2])
				b:SetAttribute("Answers", table.concat(r[4], "|"))
			end
		end
	end
	return g
end

-- Two columns of numbers on the page of a hero
local STATS = {
	{ "Heart", "HP" },
	{ "Sword", "ATK" },
	{ "Fast", "SPEED", "1.15" },
	{ "Crit", "CRIT", "60%" },
	{ "Bolt", "ENERGY", "40" },
	{ "Burst", "SPECIAL" },
	{ "Drop", "LIFESTEAL", "15%" },
	{ "Star", "GRADE", "+5" },
	{ "Shield", "DEFENSE", "75%" },
	{ "Fast", "DODGE", "40%" },
}

function Screens.Hero(): any
	local g, win = window("Hero", { 0, 14, 1464, 898 }, { 1600, 1048, 990 })
	Kit.frame(win, "Frame", { 0, 0, 1464, 898 }, true)
	Kit.ribbon(win, "CORAL BOXER", { 391, -46, 684, 85 }, 28)
	Kit.close(win, { 1391, -26, 88, 88 })
	Kit.button(win, "Help", { 1114, -2, 276, 67 }, "Blue", "STATS HELP", 18):SetAttribute("Do", "StatsHelp")

	Kit.tab(win, "Form", "Base", { 39, 63, 260, 62 }, "BASE FORM", 15, true)
	Kit.tab(win, "Form", "Awakened", { 307, 63, 262, 62 }, "AWAKENED", 15, false)
	local hole = Kit.well(win, "Stage", { 39, 128, 534, 358 }, "191230")
	local clip = Kit.box(hole, { 6, 6, 522, 346 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
	Kit.picture(clip, "CoralBoxer", { 262, 356, 370, 370 }, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 1) })
	local crest = Kit.hit(hole, "Crest", { 14, 14, 106, 106 })
	crest:SetAttribute("Press", true)
	crest:SetAttribute("Do", "Crest")
	Kit.well(crest, "Well", { 0, 0, 106, 106 })
	say(crest, "+", 53, 42, 13, T.Dim)
	say(crest, "CREST", 53, 67, 13, T.Dim)
	Kit.picture(hole, "Spark", { 16, 134, 42, 42 }, { Name = "Kind" })
	say(hole, "LIGHT", 70, 156, 14, T.Gold, "Left").Name = "KindName"
	local bond = Kit.panel(hole, "Bond", { 14, 208, 170, 58 })
	bond.ZIndex = 4
	Kit.picture(bond, "Players", { 9, 11, 36, 36 })
	say(bond, "BOND LV 1", 51, 21, 11.5, T.Pink, "Left")
	Kit.bar(bond, "Bar", { 50, 32, 112, 19 }, "FF8CDC", 0.1)
	local class = Kit.panel(hole, "Class", { 14, 280, 252, 62 })
	class.ZIndex = 4
	Kit.picture(class, "Fist", { 9, 10, 40, 40 }, { Name = "Picture" })
	say(class, "FIGHTER - BALANCED", 58, 22, 9.8, T.Red, "Left").Name = "Title"
	say(class, "HP x1  ATK x1", 58, 44, 11, T.Dim, "Left")
	local up = Kit.hit(hole, "TeamUp", { 306, 8, 218, 66 })
	up:SetAttribute("Press", true)
	up:SetAttribute("Do", "TeamUp")
	Kit.panel(up, "Panel", { 0, 0, 218, 66 })
	local upclip = Kit.box(up, { 6, 6, 58, 52 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 3 })
	Kit.picture(upclip, "BonePirate", { -14, -2, 84, 84 }, { Name = "Picture" })
	say(up, "TEAM UP", 69, 23, 12.6, T.Gold, "Left")
	say(up, "TAP FOR INFO", 69, 46, 11.2, T.Dim, "Left")
	local swap = Kit.button(hole, "Swap", { 456, 80, 64, 64 }, "Purple", nil, nil, 12)
	Kit.picture(swap.Face, "Swap", { 11, 6, 42, 42 }, { Name = "Picture" })
	swap:SetAttribute("Do", "Swap")
	swap.ZIndex = 5
	local love = Kit.button(hole, "Love", { 456, 148, 64, 64 }, "Grey", nil, nil, 12)
	Kit.picture(love.Face, "Heart", { 13, 7, 38, 38 }, { Name = "Picture" })
	love:SetAttribute("Love", true)
	love.ZIndex = 5

	Kit.stars(win, 40, 494, 4, 27)
	Kit.picture(win, "Fire", { 376, 490, 32, 32 })
	say(win, "616", 573, 512, 18, T.Orange, "Right").Name = "Power"
	local level = Kit.panel(win, "Level", { 39, 533, 534, 82 })
	say(level, "LEVEL", 14, 23, 11.5, T.Dim, "Left")
	say(level, "2/60", 14, 55, 17.5, T.Gold, "Left").Name = "Now"
	Kit.bar(level, "Xp", { 140, 21, 214, 38 }, Look.Bar.Level, 4 / 42, "4 / 42 XP", 12)
	Kit.button(level, "Up", { 361, 8, 164, 64 }, "Green", "LEVEL UP", 12.6):SetAttribute("Do", "LevelUp")
	local passive = Kit.panel(win, "Passive", { 39, 621, 534, 212 })
	Kit.picture(passive, "SparkWhite", { 12, 13, 34, 34 })
	say(passive, "PASSIVE: GOLDEN GLOVES", 56, 32, 13.6, T.Gold, "Left").Name = "Title"
	local words = say(passive, "20% chance on hit: STUN (0.8s).", 16, 62, 15.5, nil, "Left", 500)
	words.Name, words.RichText = "Text", true
	say(passive, "AWAKENED: SECOND FORM (MUCH STRONGER)", 14, 188, 11.5, T.Dim, "Left")

	for i, s in STATS do
		local x, y = 608 + (i - 1) % 2 * 420, 68 + (i - 1) // 2 * 52
		local w = Kit.well(win, "Stat" .. s[2], { x, y, 407, 48 })
		Kit.picture(w, s[1], { 9, 7, 32, 32 })
		say(w, s[2], 49, 25, 12.6, T.Dim, "Left")
		say(w, "0", if s[3] then 250 else 326, 25, 15, nil, "Right").Name = "Now"
		if s[3] then
			say(w, "/ " .. s[3], 258, 26, 12.6, T.Dim, "Left")
		end
	end

	local hits = Kit.panel(win, "Attack", { 608, 331, 827, 226 })
	local list = Kit.scroll(hits, "Scroll", { 9, 9, 808, 204 }, 310)
	say(list, "ATTACK", 14, 26, 15.8, T.Aqua, "Left")
	say(list, "BASE DMG 58", 776, 26, 14, T.Red, "Right").Name = "Damage"
	say(list, "Coral Combo", 10, 50, 17, nil, "Left", 760).Name = "Move"
	Kit.picture(list, "Burst", { 14, 124, 28, 28 })
	say(list, "SPECIAL: SUNRISE PUNCH", 52, 138, 15.8, T.Gold, "Left").Name = "Special"
	say(list, "SINGLE TARGET", 776, 138, 14, T.Orange, "Right")
	say(list, "BASE DMG 117 TO ONE ENEMY", 14, 176, 14, T.Red, "Left").Name = "Hard"
	say(list, "", 10, 202, 17, nil, "Left", 760).Name = "Story"

	say(win, "GEAR", 607, 581, 14, T.Aqua, "Left")
	for i = 1, 2 do
		local x = 608 + (i - 1) * 420
		local slot = Kit.hit(win, "Gear" .. i, { x, 600, 110, 110 })
		slot:SetAttribute("Press", true)
		slot:SetAttribute("Do", "Gear")
		Kit.well(slot, "Well", { 0, 0, 110, 110 })
		say(slot, "+", 55, 56, 26, T.Dim)
		say(win, "EMPTY SLOT - TAP TO EQUIP", x + 121, 640, 12.6, T.Dim, "Left", 270)
	end
	Kit.button(win, "Remove", { 608, 742, 390, 88 }, "Red", "REMOVE FROM TEAM", 16.5):SetAttribute("Do", "Remove")
	local wake = Kit.button(win, "Awaken", { 1014, 742, 420, 88 }, "Brown", "AWAKEN AT LV 60", 16.5)
	wake.Face.Words.Position -= UDim2.fromOffset(40, 0)
	Kit.picture(wake.Face, "GemBlue", { 344, 11, 52, 52 }, { Name = "Picture" })
	wake:SetAttribute("Do", "Awaken")
	say(win, "LV 2/60", 1074, 848, 11.5, T.Red, "Left").Name = "NeedLevel"
	say(win, "GEMS 3,516/5,000", 1188, 848, 11.5, T.Red, "Left").Name = "NeedGems"
	return g
end

-- One hero in the list. on: in the team
function Screens.card(parent: any, h: Demo.Hero, on: boolean): any
	local c = Kit.hit(parent, h.Picture, { 0, 0, 116, 154 })
	c:SetAttribute("Press", true)
	c:SetAttribute("Hero", h.Picture)
	c:SetAttribute("Name", h.Name)
	Kit.box(
		c,
		{ 0, 0, 116, 154 },
		{ Name = "Back", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex(Look.Ink), ZIndex = 0 }
	)
	local body = Kit.box(c, { 2, 2, 112, 150 }, {
		Name = "Skin",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex(if on then "272E50" else "33285F"),
	})
	Kit.rim(body, if on then T.Green else (Look.Rare :: any)[h.Rare], 4)
	local clip = Kit.box(c, { 6, 6, 104, 108 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
	Kit.picture(clip, h.Picture, { -14, 4, 142, 142 }, { Name = "Picture" })
	Kit.picture(c, h.Class, { 7, 7, 23, 23 }, { ZIndex = 5 })
	Kit.picture(c, h.Kind, { 7, 38, 21, 21 }, { ZIndex = 5 })
	Kit.picture(c, "Check", { 86, 5, 23, 23 }, { ZIndex = 5, Visible = on })
	if h.Shiny then
		say(c, "+1", 108, 47, 12.6, T.Green, "Right")
	end
	say(c, "Lv." .. h.Level, 109, 106, 12.6, nil, "Right").Name = "Level"
	Kit.stars(c, 58 - h.Stars * 7, 122, h.Stars, 18)
	return c
end

local PLACE = { "BACK L", "BACK R", "FRONT R", "FRONT L" }

-- Another page that has nothing in it yet
local function empty(win: any, name: string, picture: string, title: string, text: string)
	local p = Kit.box(win, { 26, 124, 1542, 790 }, { Name = "Page" .. name, Visible = false })
	local panel = Kit.appear(Kit.panel(p, "Panel", { 291, 190, 960, 390 }))
	Kit.picture(panel, picture, { 424, 60, 112, 112 }, { Name = "Picture" }):SetAttribute("Bob", 1)
	say(panel, title, 480, 224, 20, T.Gold)
	say(panel, text, 480, 274, 13, T.Dim)
end

-- One of the four places in a team. No picture: the place is free.
function Screens.slot(team: any, i: number, p: string?): any
	local c = Kit.appear(Kit.hit(team, "Slot" .. i, { 15 + (i - 1) * 268.6, 50, 257, 204 }))
	c:SetAttribute("Press", true)
	c:SetAttribute("Slot", i)
	Kit.panel(c, "Panel", { 0, 0, 257, 204 })
	if not p then
		say(c, PLACE[i], 9, 20, 12, T.Dim, "Left")
		say(c, "+", 128, 100, 30, T.Dim)
		return c
	end
	local h = hero(p)
	local rim = Kit.box(c, { 1, 1, 255, 202 }, { Name = "Edge", ZIndex = 3 })
	Kit.rim(rim, (Look.Rare :: any)[h.Rare], 4)
	local clip = Kit.box(c, { 8, 8, 241, 138 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
	Kit.picture(clip, p, { 34, 0, 180, 180 }, { Name = "Picture" })
	say(c, PLACE[i], 9, 20, 12, if i < 3 then T.Blue else T.Red, "Left")
	say(c, "Lv." .. h.Level, 246, 128, 14.5, nil, "Right").Name = "Level"
	Kit.stars(c, 128 - h.Stars * 8.2, 145, h.Stars, 21)
	say(c, h.Name, 128, 184, 12.4).Name = "Title"
	return c
end

function Screens.Heroes(): any
	local g, win = big("Heroes", "HEROES")
	tabs(win, "Page", { "Team", "Gear", "Crests", "Awaken" }, 26, 58, 378, 8, 15, 66)
	local page = Kit.box(win, { 0, 0, 1594, 942 }, { Name = "PageTeam" })
	local team = Kit.well(page, "Equipped", { 24, 130, 1094, 264 }, "1A1336")
	say(team, "EQUIPPED TEAM", 19, 29, 16.6, nil, "Left")
	for i, n in { "1", "2", "3", "4", "PVP" } do
		local b = Kit.tab(team, "Set", n, { 278 + (i - 1) * 82, 1, 76, 48 }, n, 12.6, i == 1)
		b.Name = "Set" .. n
	end
	Kit.picture(team, "Fire", { 747, 10, 30, 30 })
	say(team, "TEAM POWER", 784, 29, 12.8, T.Dim, "Left")
	say(team, "2,367", 1075, 27, 18, T.Orange, "Right").Name = "Power"
	for i, p in Demo.Team do
		Screens.slot(team, i, p)
	end

	Kit.field(page, "Search", { 24, 404, 290, 50 }, "SEARCH HERO...", 13)
	for _, f in
		{
			{ "Class", 318, 245, "CLASS: ALL" },
			{ "Type", 569, 245, "TYPE: ALL" },
			{ "Sort", 820, 294, "SORT: RAREST FIRST" },
		} :: { { any } }
	do
		Kit.button(page, f[1], { f[2], 402, f[3], 52 }, "Blue", f[4], 13):SetAttribute("Do", f[1])
	end
	say(page, `TAP A HERO, THEN A SLOT  -  TEAM 4/4  -  OWNED {#Demo.Heroes}/{Demo.All}`, 24, 482, 13, T.Dim, "Left").Name =
		"Count"
	Kit.button(page, "Best", { 878, 463, 239, 44 }, "Green", "EQUIP BEST 4", 12.6):SetAttribute("Do", "Best")
	local list = Kit.scroll(page, "List", { 24, 512, 1094, 398 }, 400, 10)
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(116, 154),
		CellPadding = UDim2.fromOffset(19, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 4) }, list)
	for i, h in Demo.Heroes do
		Screens.card(list, h, table.find(Demo.Team, h.Picture) ~= nil).LayoutOrder = i
	end

	local side = Kit.panel(page, "Side", { 1130, 128, 434, 778 })
	Kit.picture(side, "Fist", { 15, 14, 34, 34 }, { Name = "Class" })
	say(side, "CORAL BOXER", 58, 34, 17.6, T.Purple, "Left").Name = "Title"
	local hole = Kit.well(side, "Hole", { 13, 62, 202, 216 }, "191230")
	local clip = Kit.box(hole, { 5, 5, 192, 206 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
	Kit.picture(clip, "CoralBoxer", { -5, 4, 202, 202 }, { Name = "Picture" })
	local love = Kit.button(hole, "Love", { 7, 7, 44, 44 }, "Grey", nil, nil, 8)
	Kit.picture(love.Face, "Heart", { 9, 6, 26, 26 }, { Name = "Picture" })
	love:SetAttribute("Love", true)
	love.ZIndex = 4
	say(side, "Lv.2", 226, 84, 20.6, T.Gold, "Left").Name = "Level"
	say(side, "/ 60", 398, 88, 12.6, T.Dim, "Right")
	local kind = Kit.well(side, "Kind", { 225, 108, 192, 42 })
	Kit.picture(kind, "Fist", { 9, 7, 28, 28 }, { Name = "Picture" })
	say(kind, "FIGHTER", 45, 22, 12.6, T.Red, "Left")
	for i, s in { { "Heart", "HP" }, { "Sword", "ATK" }, { "Fire", "PWR" } } do
		local w = Kit.well(side, s[2], { 225, 152 + (i - 1) * 43.4, 192, 40 })
		Kit.picture(w, s[1], { 8, 7, 26, 26 })
		say(w, s[2], 38, 22, 11.8, T.Dim, "Left")
		say(w, "0", 180, 22, 12.6, T.Green, "Right").Name = "Now"
	end
	Kit.stars(side, 15, 284, 4, 21)
	Kit.button(side, "Remove", { 13, 321, 255, 72 }, "Red", "REMOVE", 16.6):SetAttribute("Do", "Remove")
	local up = Kit.button(side, "Upgrade", { 278, 321, 142, 72 }, "Blue", "UPGRADE", 14.8)
	up:SetAttribute("Open", "Hero")
	say(side, "PASSIVE: GOLDEN GLOVES", 10, 440, 11.5, T.Aqua, "Left").Name = "Passive"
	say(side, "SPECIAL: SUNRISE PUNCH", 10, 464, 11.5, T.Orange, "Left").Name = "Special"
	Kit.box(
		side,
		{ 10, 483, 410, 3 },
		{ Name = "Line", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("6A5AB0"), ZIndex = 3 }
	)
	say(side, "AWAKENING", 10, 512, 15.8, nil, "Left")
	say(Kit.well(side, "NeedLevel", { 10, 532, 412, 38 }), "LEVEL 2/60", 12, 21, 12.6, T.Red, "Left")
	local gems = Kit.well(side, "NeedGems", { 10, 572, 412, 38 })
	say(gems, "GEMS 5,000", 12, 21, 12.6, T.Red, "Left")
	Kit.picture(gems, "GemBlue", { 374, 6, 26, 26 })
	say(side, "PREVIEW:  HP & ATK x1.2   LEVEL CAP 80", 10, 632, 9.6, T.Green, "Left")
	Kit.button(side, "Awaken", { 13, 682, 196, 74 }, "Grey", "AWAKEN", 16.4):SetAttribute("Do", "Awaken")
	Kit.button(side, "Up", { 218, 682, 202, 74 }, "Green", "LEVEL UP", 14.6):SetAttribute("Do", "LevelUp")

	empty(win, "Gear", "Glove", "NO GEAR YET", "BOSSES DROP IT. THE BETTER THE WAVE, THE BETTER THE GEAR.")
	empty(win, "Crests", "Token", "1 CREST TOKEN", "PICK A HERO FIRST, THEN ROLL A CREST FOR IT.")
	empty(win, "Awaken", "Orb", "NOBODY IS READY", "A HERO AWAKENS AT LEVEL 60.")
	return g
end

function Screens.Bag(): any
	local g, win = big("Bag", "BAG")
	for i, name in Demo.Bag do
		local text = if name == "Eggs" then "EGGS & BAGS" else string.upper(name)
		Kit.tab(win, "Kind", name, { 30 + (i - 1) * 255.4, 72, 247, 62 }, text, 13.6, i == 1)
	end
	Kit.field(win, "Search", { 30, 146, 580, 56 }, "SEARCH ITEMS...", 14)
	Kit.button(win, "Sort", { 621, 146, 288, 54 }, "Purple", "RAREST FIRST", 13):SetAttribute("Do", "Sort")
	local list = Kit.scroll(win, "List", { 26, 212, 890, 700 }, 700, 10)
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(190, 190),
		CellPadding = UDim2.fromOffset(23, 18),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6) }, list)
	for i, t in Demo.Items do
		local s = Kit.slot(list, t[1], { 0, 0, 190, 190 }, t[1], t[4], true)
		s.LayoutOrder = i
		s:SetAttribute("Item", i)
		s:SetAttribute("Kind", t[8])
		s:SetAttribute("Name", t[2])
		s.Picture.Position, s.Picture.Size = UDim2.fromOffset(47, 26), UDim2.fromOffset(96, 96)
		say(s, t[2], 95, 151, 11.5)
		local many = Kit.box(
			s,
			{ 108, 4, 78, 32 },
			{ Name = "Many", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("0E0819"), ZIndex = 4 }
		)
		say(many, "x" .. t[3], 39, 17, 13)
	end

	local side = Kit.panel(win, "Side", { 936, 146, 628, 748 })
	local first = Demo.Items[1]
	local slot = Kit.slot(side, "Slot", { 217, 13, 190, 190 }, first[1], first[4])
	slot.ZIndex = 3
	say(side, first[2], 311, 234, 21.4, T.Purple).Name = "Title"
	say(side, string.upper(first[4]), 311, 267, 14, T.Purple).Name = "Rare"
	say(side, "OWNED: " .. first[3], 311, 300, 14.6).Name = "Owned"
	say(side, first[5], 311, 390, 14.8, T.Dim).Name = "Text"
	local found = Kit.well(side, "Found", { 22, 468, 582, 86 })
	say(found, "FOUND IN:", 13, 24, 11.5, T.Gold, "Left")
	local from = say(found, first[6], 156, 42, 11.5, nil, "Left")
	from.Name, from.LineHeight, from.Size = "From", 1.7, UDim2.fromOffset(420, 60)
	Kit.button(side, "Use", { 22, 570, 582, 82 }, "Blue", first[7], 17):SetAttribute("Do", "Use")
	return g
end

function Screens.Pets(): any
	local g, win = big("Pets", "PETS")
	tabs(win, "Page", { "Pets", "Eggs", "Charms", "Capsule" }, 57, 62, 361, 8, 15, 64)
	win.Capsule.Face.Words.Text = "CHARM CAPSULE"
	local page = Kit.box(win, { 0, 0, 1594, 942 }, { Name = "PagePets" })
	say(page, "PET STORAGE  0 / " .. Demo.Pets.Room, 63, 158, 15.4, nil, "Left").Name = "Count"
	Kit.button(page, "Sort", { 594, 128, 206, 58 }, "Blue", "SORT: RARITY", 11.8):SetAttribute("Do", "Sort")
	Kit.button(page, "Shiny", { 808, 128, 206, 58 }, "Purple", "SHINY: ALL", 11.8):SetAttribute("Do", "Shiny")
	local more = Kit.button(page, "More", { 1284, 128, 246, 58 }, "Green", "MORE STORAGE", 12.8)
	more.Face.Words.Position += UDim2.fromOffset(20, 0)
	Kit.picture(more.Face, "Bag", { 13, 7, 34, 34 }, { Name = "Picture" })
	more:SetAttribute("Do", "Storage")

	local none = Kit.box(page, { 0, 200, 1594, 720 }, { Name = "None" })
	say(none, "NO PETS YET - HATCH AN EGG!", 790, 143, 16.4, T.Dim)
	Kit.button(none, "Go", { 619, 173, 347, 72 }, "Green", "GO TO EGGS", 15):SetAttribute("Page", "Eggs")
	local panel = Kit.appear(Kit.panel(none, "Panel", { 303, 298, 980, 406 }))
	say(panel, "HATCH AN EGG TO GET YOUR FIRST PET!", 490, 180, 18, T.Gold)
	local list = Kit.scroll(page, "List", { 57, 206, 1480, 700 }, 700, 10)
	list.Visible = false
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(190, 190),
		CellPadding = UDim2.fromOffset(21, 18),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)

	local eggs = Kit.box(win, { 0, 0, 1594, 942 }, { Name = "PageEggs", Visible = false })
	for i, e in Demo.Eggs do
		local c = Kit.appear(Kit.panel(eggs, e[1], { 57 + (i - 1) * 500, 152, 480, 740 }))
		Kit.picture(c, e[1], { 130, 40, 220, 220 }, { Name = "Picture" }):SetAttribute("Bob", i)
		say(c, e[2], 240, 296, 22, T.Gold)
		say(c, "WHAT CAN COME OUT", 240, 340, 12, T.Dim)
		for n, o in e[5] do
			local w = Kit.well(c, o[1], { 36, 364 + (n - 1) * 94, 408, 84 })
			Kit.picture(w, o[1], { 14, 8, 66, 66 })
			say(w, string.upper(o[1]), 96, 43, 13.6, nil, "Left")
			say(w, o[2] .. "%", 392, 43, 15, T.Green, "Right") -- the chance stays visible, always
		end
		local b = Kit.button(c, "Hatch", { 36, 618, 408, 88 }, e[4], comma(e[3]), 19)
		Kit.picture(b.Face, "GemBlue", { 80, 12, 48, 48 }, { Name = "Picture" })
		b:SetAttribute("Egg", i)
	end
	empty(win, "Charms", "Beads", "NO CHARMS YET", "A CHARM MAKES ONE PET STRONGER.")
	empty(win, "Capsule", "Orb", "THE CAPSULE IS SLEEPING", "IT OPENS WHEN YOU HAVE 3 PETS.")
	return g
end

-- A guild sign: a dark ground and the sign in its color
local function sign(parent: any, name: string, b: Box, ground: string, color: string): any
	local w = Kit.well(parent, "Sign", b, ground)
	local s = b[3] * 0.84
	Kit.picture(
		w,
		name,
		{ (b[3] - s) / 2, (b[4] - s) / 2, s, s },
		{ Name = "Picture", ImageColor3 = Color3.fromHex(color) }
	)
	return w
end

function Screens.Guild(): any
	local g, win = big("Guild", "GUILD")
	local left = Kit.well(win, "Found", { 134, 86, 600, 726 })
	say(left, "FOUND A GUILD", 20, 34, 19.2, T.Gold, "Left")
	say(
		left,
		"LEAD YOUR OWN: INVITE PLAYERS, SET WHO CAN JOIN, RANK YOUR MEMBERS UP.",
		20,
		56,
		11.4,
		T.Dim,
		"Left",
		562
	)
	sign(left, "Spider", { 20, 108, 130, 130 }, "320919", "EDEDF4")
	say(left, "GUILD NAME (3-18 LETTERS)", 166, 127, 11.4, T.Dim, "Left")
	Kit.field(left, "Called", { 163, 142, 414, 66 }, "NAME", 17)
	for _, set in { { "BANNER COLOUR", 276, "Banner", 1 }, { "EMBLEM COLOUR", 488, "Color", 9 } } :: { { any } } do
		say(left, set[1], 20, set[2], 12.5, T.Dim, "Left")
		for i, hex in Look.Paint do
			local b = Kit.button(left, set[3] .. i, { 20 + (i - 1) * 55.7, set[2] + 15, 50, 50 }, hex, nil, nil, 10)
			b:SetAttribute("Paint", set[3])
			b:SetAttribute("Hex", hex)
			Kit.picture(b.Face, "Check", { 11, 6, 28, 28 }, { Name = "Picture", Visible = i == set[4] })
		end
	end
	say(left, "EMBLEM", 20, 361, 12.5, T.Dim, "Left")
	local n = 0
	for name in string.gmatch(Images.Emblems, "%S+") do
		local b = Kit.hit(left, name, { 21 + n % 12 * 47.8, 377 + n // 12 * 48, 44, 44 }, {
			BackgroundTransparency = 0,
			BackgroundColor3 = if n == 0 then Color3.fromHex("9A7A1E") else Color3.fromHex("57506C"),
		})
		Kit.rim(b, Look.Ink, 3)
		Kit.picture(b, name, { 5, 5, 34, 34 }, { Name = "Picture" })
		b:SetAttribute("Press", true)
		b:SetAttribute("Emblem", name)
		n += 1
	end
	local make = Kit.button(left, "Create", { 20, 571, 560, 78 }, "Green", "CREATE GUILD", 23, 18)
	make.Face.Words.Position = UDim2.fromOffset(152, 35)
	say(make.Face, comma(Demo.Guild.Price), 472, 35, 23, nil, "Right")
	Kit.picture(make.Face, "GemBlue", { 486, 8, 48, 48 }, { Name = "Picture" })
	make:SetAttribute("Do", "Create")
	say(
		left,
		"NAMES GO THROUGH ROBLOX'S TEXT FILTER. A NAME CAN'T BE CHANGED LATER.",
		20,
		668,
		11.4,
		T.Dim,
		"Left",
		562
	)

	local right = Kit.well(win, "Join", { 750, 86, 702, 726 })
	say(right, "JOIN A GUILD  -  OPEN SPOTS FIRST", 21, 34, 19, T.Gold, "Left")
	Kit.field(right, "Search", { 21, 59, 450, 58 }, "A GUILD'S EXACT NAME", 13)
	Kit.button(right, "Look", { 482, 57, 196, 60 }, "Blue", "SEARCH", 14.8):SetAttribute("Do", "Look")
	local list = Kit.scroll(right, "List", { 28, 136, 664, 582 }, #Demo.Guilds * 109)
	for i, d in Demo.Guilds do
		local row = Kit.appear(Kit.panel(list, d[1], { 0, (i - 1) * 109, 632, 99 }))
		row:SetAttribute("Name", d[1])
		sign(row, d[2], { 6, 6, 84, 84 }, d[3], d[4])
		say(row, d[1], 101, 26, if #d[1] > 12 then 12.4 else 16.4, T.Gold, "Left")
		say(row, "1 SPOT OPEN", 101, 54, 12.8, T.Green, "Left")
		say(row, d[5], 101, 81, 12.8, if string.find(d[5], "ANY") then T.Aqua else T.Orange, "Left")
		Kit.button(row, "Inspect", { 343, 14, 120, 60 }, "Purple", "INSPECT", 11.5):SetAttribute("Do", "Inspect")
		Kit.button(row, "Request", { 470, 14, 148, 60 }, "Blue", "REQUEST", 13):SetAttribute("Do", "Request")
	end
	return g
end

-- One bar in the battle stats
local function line(parent: any, name: string, y: number, hex: string)
	local b = Kit.box(
		parent,
		{ 92, y, 388, 12 },
		{ Name = name, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("120C26"), ZIndex = 3 }
	)
	Kit.new("Frame", { Name = "Full", BackgroundColor3 = Color3.fromHex(hex), Size = UDim2.fromScale(0, 1) }, b)
	say(parent, "0", 490, y + 6, 13, hex, "Left").Name = name .. "Now"
end

-- What one hero did in this fight
function Screens.dealer(list: any, i: number, p: string): any
	local h = hero(p)
	local row = Kit.appear(Kit.panel(list, p, { 0, (i - 1) * 101.6, 600, 92 }))
	local hole = Kit.well(row, "Hole", { 6, 6, 78, 78 }, "191230")
	local clip = Kit.box(hole, { 4, 4, 70, 70 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
	Kit.picture(clip, p, { -18, -2, 114, 114 }, { Name = "Picture" })
	say(row, h.Name, 92, 19, 13.2, nil, "Left")
	line(row, "Dealt", 36, "F04650")
	line(row, "Taken", 54, "50AAFF")
	line(row, "Healed", 72, "5ADC6E")
	return row
end

function Screens.Stats(): any
	local g, win = window("Stats", { -14, 205, 676, 546 }, { 1100, 1048, 780 }, true)
	Kit.frame(win, "Frame", { 0, 0, 676, 546 }, true)
	say(win, "BATTLE STATS", 24, 41, 16.4, T.Gold, "Left")
	say(win, "DPS 0", 24, 69, 11.6, "FFE8C8", "Left").Name = "Dps"
	say(win, "PEAK 0", 162, 69, 11.6, "FFE8C8", "Left").Name = "Peak"
	for i, t in { { "DEALT", T.Red }, { "TAKEN", T.Blue }, { "HEALED", T.Green } } do
		say(win, t[1] .. " 0", 128 + (i - 1) * 208, 104, 12.8, t[2]).Name = t[1]
	end
	Kit.close(win, { 602, 8, 66, 62 })
	local list = Kit.scroll(win, "List", { 29, 135, 636, 394 }, 4 * 101.6)
	for i = 1, 4 do
		Screens.dealer(list, i, Demo.Team[5 - i])
	end
	return g
end

function Screens.Players(): any
	local g, win = window("Players", { -14, 205, 672, 676 }, { 1100, 1048, 900 }, true)
	Kit.frame(win, "Frame", { 0, 0, 672, 676 }, true)
	say(win, `IN THIS SERVER ({#Demo.Players})`, 27, 40, 16.2, T.Gold, "Left")
	say(win, "FRIEND BOOST: +5% GEMS PER ROBLOX FRIEND HERE (MAX +20%)", 26, 68, 9.8, T.Dim, "Left")
	Kit.close(win, { 602, 8, 64, 62 })
	local list = Kit.scroll(win, "List", { 30, 93, 634, 565 }, #Demo.Players * 113.2)
	for i, p in Demo.Players do
		local vip = p[6] > 0
		local row = Kit.appear(
			Kit.panel(
				list,
				p[2],
				{ 0, (i - 1) * 113.2, 600, 101 },
				if i == 1 then Look.You elseif vip then Look.Star else nil
			)
		)
		local hole = Kit.well(row, "Hole", { 7, 7, 87, 87 }, "191230")
		local clip = Kit.box(hole, { 4, 4, 79, 79 }, { Name = "Clip", ClipsDescendants = true, ZIndex = 2 })
		Kit.picture(clip, p[5], { -20, -2, 128, 128 }, { Name = "Picture" })
		local name = if p[1] == "" then p[2] else `[{p[1]}] {p[2]}`
		say(row, name, 104, 33, if vip then 11.6 else 15, nil, "Left")
		say(row, `LV {p[3]}   POWER {p[4]}`, 104, 71, 12.6, T.Dim, "Left")
		if vip then
			Kit.box(
				row,
				{ 499, 12, 3, 77 },
				{ Name = "Line", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("DE74FF"), ZIndex = 3 }
			)
			Kit.picture(row, "GemPink", { 522, 8, 52, 52 })
			say(row, "VIP " .. p[6], 548, 76, 14, "FFE6FF")
			row:SetAttribute("Glint", true)
		end
	end
	return g
end

Screens.hero = hero
Screens.comma = comma
Screens.Order = { "Stage", "Hud", "Boss", "Settings", "Hero", "Heroes", "Bag", "Pets", "Guild", "Stats", "Players" }

-- For Studio's command bar: puts all screens into StarterGui, to move and recolor them by hand.
function Screens.edit()
	local StarterGui = game:GetService("StarterGui")
	local old = StarterGui:FindFirstChild("PixelKeep")
	if old then
		old:Destroy()
	end
	local holder = Kit.new("ScreenGui", { Name = "PixelKeep", ResetOnSpawn = false }, StarterGui)
	for _, name in Screens.Order do
		(Screens :: any)[name]().Parent = holder
	end
end

return Screens
