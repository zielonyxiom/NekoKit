--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives gems, heroes or pets for real: your server decides, then you call the functions below.
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Demo = require(script.Parent.Demo)
local Fight = require(script.Parent.Fight)
local Images = require(script.Parent.Images)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)
local Screens = require(script.Parent.Screens)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open", "Close" or "No".
-- Without a function the example acts as if the server said yes.
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Go = nil :: ((string) -> ())?, -- buttons without a screen here: Shop, Summon, Event, Rewards, Gems, Gear, Crest ...
	LevelUp = nil :: ((string) -> ())?, -- the hero. Then call Live.level(hero, level)
	Awaken = nil :: ((string) -> ())?,
	Team = nil :: (({ string }) -> ())?, -- the new team
	Hatch = nil :: ((number) -> ())?, -- the egg. Then call Live.hatched(egg, pet): the server picks the pet
	Use = nil :: ((string) -> ())?, -- an item of the bag
	Guild = nil :: ((string, string, string, string) -> ())?, -- name, banner color, emblem, emblem color
	Request = nil :: ((string) -> ())?, -- wants to join this guild
	Setting = nil :: ((string, string) -> ())?,
}

local holder: any
local open: any = nil -- the window that is open
local loops: { [any]: { Tween } } = {} -- the endless motions of each screen
local home: { [any]: UDim2 } = {}
local layer: any -- on top of everything: messages and things that fly
local hovered: (() -> ())? = nil -- lets go of the button under the mouse
local gems = Demo.Player.Gems
local shown = Demo.Team[4] -- the hero whose numbers are shown
local form = "Base"
local set = "1"
local teams: { [string]: { string } } = {}
local pets: { string } = {}
local guild = { Banner = Look.Paint[1], Emblem = "Spider", Color = Look.Paint[9] }
local boss = { Always = false, Never = false, Left = 0 }
local sorts = { Heroes = 1, Bag = 1, Class = 1, Type = 1 }
local to = Motion.to
local comma = Screens.comma
local T = Look.Text
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection

local function sound(name: string)
	if Live.on.Sound then
		Live.on.Sound(name)
	end
end

local function rest(i: any): UDim2
	home[i] = home[i] or i.Position
	return home[i]
end

local function find(i: Instance, name: string): any
	return i:FindFirstChild(name, true)
end

local function win(name: string): any
	return holder[name].Root.Window
end

local function no(b: any)
	sound("No")
	Motion.shake(b)
end

local function write(label: any, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

-- A short message at the top that goes away by itself
local note: any = nil
function Live.say(text: string, hex: string?)
	if note then
		note:Destroy()
	end
	local lines = #string.split(text, "\n")
	local long = 0
	for _, l in string.split(text, "\n") do
		long = math.max(long, #l)
	end
	local s = holder.Hud.Root.Fit.Scale
	local wide, high = math.max(long * 16 + 70, 300), lines * 30 + 44
	local n = Kit.hit(layer, "Note", { 0, 0, wide, high }, { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 50 })
	note = n
	Kit.new("UIScale", { Scale = s }, n)
	Kit.frame(n, "Frame", { 0, 0, wide, high })
	local t = Kit.say(n, text, wide / 2, high / 2 + 2, 16, hex or T.Gold)
	t.Size, t.LineHeight = UDim2.fromOffset(wide, high), 1.8
	n.Position = UDim2.new(0.5, 0, 0, -high * s)
	to(n, 0.3, { Position = UDim2.new(0.5, 0, 0, 240 * s) }, Ease.Back)
	local function away()
		if note == n then
			note = nil
			to(n, 0.2, { Position = UDim2.new(0.5, 0, 0, -high * s) }, Ease.Quad, Way.In).Completed:Once(function()
				n:Destroy()
			end)
		end
	end
	n.Activated:Connect(away)
	task.delay(1.6 + #text * 0.03, away)
end

local function seen(i: any, top: Instance): boolean
	while i ~= top do
		if i:IsA("GuiObject") and not i.Visible then
			return false
		end
		i = i.Parent
	end
	return true
end

-- What pops in when this opens: only things that are on the screen right now
local function parts(i: Instance): { any }
	local list = {}
	for _, d in i:GetDescendants() do
		if d:GetAttribute("Appear") and seen(d, i) then
			local g = d :: any
			local scroll = g:FindFirstAncestorWhichIsA("ScrollingFrame") :: any
			local at = g.AbsolutePosition
			if not scroll or at.Y < scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y then
				table.insert(list, g)
			end
		end
	end
	return list
end

-- A closed screen stands still and costs nothing
local function wake(g: any)
	for _, t in loops[g] or {} do
		if g.Enabled then
			t:Play()
		else
			t:Pause()
		end
	end
end

-- Every screen says how wide and high it has to be. Phones get bigger parts, or fingers miss them.
local function fit()
	local camera = workspace.CurrentCamera
	local v = if camera then camera.ViewportSize else Vector2.new(1861, 1048)
	for _, g in holder:GetChildren() do
		local root = g:FindFirstChild("Root") :: any
		if root and g:GetAttribute("Wide") then
			local high = g:GetAttribute(if v.Y < 520 then "Tall" else "High")
			local s = math.min(v.X / g:GetAttribute("Wide"), v.Y / high)
			root.Fit.Scale = s
			root.Size = UDim2.fromScale(1 / s, 1 / s)
		end
	end
end

local function awake(h: Demo.Hero): number
	return if form == "Awakened" then 1.2 else 1
end

-- Shows this hero in the side panel of the list and in his own window
function Live.hero(picture: string)
	shown = picture
	local h = Screens.hero(picture)
	local more = awake(h)
	local class = ({ Fist = "FIGHTER", Aim = "SHOOTER", Plus = "HEALER" } :: any)[h.Class]
	local kind = ({ Spark = "LIGHT", Fire = "FIRE", Water = "WATER", Leaf = "LEAF" } :: any)[h.Kind]

	local side = win("Heroes").PageTeam.Side
	write(side.Title, h.Name)
	Images.set(side.Class, h.Class)
	Images.set(side.Hole.Clip.Picture, picture)
	Images.set(side.Kind.Picture, h.Class)
	write(side.Kind.Words, class)
	write(side.Level, "Lv." .. h.Level)
	side.HP.Now.Text, side.ATK.Now.Text, side.PWR.Now.Text = comma(h.Health), comma(h.Attack), comma(h.Power)
	side.Passive.Text, side.Special.Text = "PASSIVE: " .. h.Passive[1], "SPECIAL: " .. h.Special[1]
	side.NeedLevel.Words.Text = `LEVEL {h.Level}/60`
	side.Stars:Destroy()
	Kit.stars(side, 15, 284, h.Stars, 21)
	local inside = table.find(teams[set], picture) ~= nil
	Kit.paint(side.Remove, if inside then "Red" else "Green")
	side.Remove.Face.Words.Text = if inside then "REMOVE" else "EQUIP"

	local w = win("Hero")
	write(w.Ribbon.Title, if form == "Awakened" then "AWAKENED " .. h.Name else h.Name)
	w.Ribbon.Title.TextSize = if form == "Awakened" then 22 else 28
	Images.set(w.Stage.Clip.Picture, picture)
	w.Stage.Clip.Picture.ImageColor3 = if form == "Awakened" then Color3.fromHex("FFE79A") else Color3.new(1, 1, 1)
	Images.set(w.Stage.Kind, h.Kind)
	w.Stage.KindName.Text = kind
	Images.set(w.Stage.Class.Picture, h.Class)
	w.Stage.Class.Title.Text = class .. " - BALANCED"
	w.Stars:Destroy()
	Kit.stars(w, 40, 494, h.Stars, 27)
	w.Power.Text = comma(math.round(h.Power * more))
	w.Level.Now.Text = h.Level .. "/60"
	w.Passive.Title.Text = "PASSIVE: " .. h.Passive[1]
	w.Passive.Text.Text = `{h.Passive[2]}<font color="#FFD246"><u>{h.Passive[3]}</u></font>{h.Passive[4]}`
	for name, text in
		{
			HP = comma(math.round(h.Health * more)),
			ATK = comma(math.round(h.Attack * more)),
			SPEED = string.format("%.2f", h.Speed),
			CRIT = "5%",
			ENERGY = "+25",
			SPECIAL = "100%",
			LIFESTEAL = "0%",
			GRADE = if h.Shiny then "+1" else "+0",
			DEFENSE = "0%",
			DODGE = "0%",
		} :: { [string]: string }
	do
		w["Stat" .. name].Now.Text = text
	end
	local a = w.Attack.Scroll
	a.Damage.Text = "BASE DMG " .. math.round(h.Attack * 0.92 * more)
	a.Move.Text = `{h.Move[1]}: {h.Move[2]}`
	a.Special.Text = "SPECIAL: " .. h.Special[1]
	a.Hard.Text = `BASE DMG {math.round(h.Attack * 1.86 * more)} TO ONE ENEMY`
	a.Story.Text = h.Special[2]
	Kit.paint(w.Remove, if inside then "Red" else "Green")
	w.Remove.Face.Words.Text = if inside then "REMOVE FROM TEAM" else "PUT INTO TEAM"
	w.NeedLevel.Text = `LV {h.Level}/60`
end

local CLASS = { "ALL", "Fist", "Aim", "Plus" }
local CLASSES = { "ALL", "FIGHTER", "SHOOTER", "HEALER" }
local KIND = { "ALL", "Fire", "Water", "Leaf", "Spark" }
local KINDS = { "ALL", "FIRE", "WATER", "LEAF", "LIGHT" }
local SORT = { "RAREST FIRST", "LEVEL", "POWER" }

-- Which heroes the list shows, and in which order
local function filter()
	local page = win("Heroes").PageTeam
	local text = string.upper(page.Search.Input.Text)
	page.Class.Face.Words.Text = "CLASS: " .. CLASSES[sorts.Class]
	page.Type.Face.Words.Text = "TYPE: " .. KINDS[sorts.Type]
	page.Sort.Face.Words.Text = "SORT: " .. SORT[sorts.Heroes]
	for i, h in Demo.Heroes do
		local c = page.List:FindFirstChild(h.Picture)
		if c then
			c.Visible = (sorts.Class == 1 or h.Class == CLASS[sorts.Class])
				and (sorts.Type == 1 or h.Kind == KIND[sorts.Type])
				and (text == "" or string.find(h.Name, text, 1, true) ~= nil)
			c.LayoutOrder = if sorts.Heroes == 1
				then i - h.Stars * 100
				elseif sorts.Heroes == 2 then i - h.Level * 100
				else -h.Power
		end
	end
end

-- Everything that shows the team is built again
local function draw(fight: boolean)
	local list = teams[set]
	local page = win("Heroes").PageTeam
	local count, power = 0, 0
	for i = 1, 4 do
		local p = list[i]
		page.Equipped["Slot" .. i]:Destroy()
		Screens.slot(page.Equipped, i, if p ~= "" then p else nil)
		if p ~= "" then
			count += 1
			power += Screens.hero(p).Power
		end
	end
	for _, c in page.List:GetChildren() do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
	for _, h in Demo.Heroes do
		Screens.card(page.List, h, table.find(list, h.Picture) ~= nil)
	end
	filter()
	page.Equipped.Power.Text = comma(power)
	page.Count.Text = `TAP A HERO, THEN A SLOT  -  TEAM {count}/4  -  OWNED {#Demo.Heroes}/{Demo.All}`
	holder.Hud.Root.Top.Wave.Power.Text = comma(power)
	if fight then
		local cards = holder.Hud.Root.Team
		cards:ClearAllChildren()
		local rows = win("Stats").List
		rows:ClearAllChildren()
		Fight.Total = {}
		for i = 1, 4 do
			local p = list[5 - i]
			if p ~= "" then
				Screens.fighter(cards, i, p)
				Screens.dealer(rows, #rows:GetChildren() + 1, p)
			end
		end
		Fight.heroes(list)
	end
	Live.hero(shown)
end

-- Another team: back left, back right, front right, front left. "" is a free place.
function Live.team(list: { string })
	teams[set] = list
	draw(true)
	if Live.on.Team then
		Live.on.Team(list)
	end
end

local function equip(picture: string, slot: number?)
	local list = table.clone(teams[set])
	local at = table.find(list, picture)
	if slot then
		if at then -- two heroes change places
			list[at] = list[slot]
		end
		list[slot] = picture
	elseif at then
		local count = 0
		for _, p in list do
			count += if p ~= "" then 1 else 0
		end
		if count == 1 then
			Live.say("SOMEBODY HAS TO FIGHT!", T.Red)
			return
		end
		list[at] = ""
	else
		local free = table.find(list, "")
		if not free then
			Live.say("THE TEAM IS FULL: TAP A SLOT", T.Red)
			return
		end
		list[free] = picture
	end
	Live.team(list)
end

function Live.gems(amount: number)
	gems = amount
	Motion.count(holder.Hud.Root.Top.Purse.Gems, amount, comma)
	win("Hero").NeedGems.Text = `GEMS {comma(amount)}/5,000`
end

-- false when there are not enough
local function pay(b: any, price: number): boolean
	if gems < price then
		no(b)
		Live.say("NOT ENOUGH GEMS", T.Red)
		return false
	end
	Live.gems(gems - price)
	return true
end

-- The server says: this hero has this level now
function Live.level(picture: string, level: number)
	local h = Screens.hero(picture)
	local more = 1.04 ^ (level - h.Level)
	h.Level = level
	h.Health, h.Attack, h.Power = math.round(h.Health * more), math.round(h.Attack * more), math.round(h.Power * more)
	draw(false)
	local card = holder.Hud.Root.Team:FindFirstChild(picture)
	if card then
		card.Level.Text = "LV" .. level
	end
	for _, u in Fight.Units do
		if u.Who == picture then
			u.Full, u.Attack = h.Health, h.Attack
		end
	end
	local w = win("Hero")
	Motion.bump(w.Level.Now, 1.5)
	Motion.bump(w.StatHP.Now, 1.4)
	Motion.bump(w.StatATK.Now, 1.4)
	Motion.bump(win("Heroes").PageTeam.Side.Level, 1.4)
	Motion.flash(w.Stage)
end

-- The server says: this pet came out of that egg
function Live.hatched(egg: number, pet: string)
	local card = win("Pets").PageEggs[Demo.Eggs[egg][1]]
	local p = card.Picture
	for n = 1, 6 do -- it wants to open
		to(p, 0.07, { Rotation = if n % 2 == 0 then 12 else -12 }, Ease.Sine, Way.InOut, n * 0.08)
	end
	task.delay(0.62, function()
		p.Rotation = 0
		Images.set(p, pet)
		Motion.flash(card)
		Motion.bump(p, 1.6)
		Live.say(`YOU GOT {string.upper(pet)}!`, T.Green)
	end)
	task.delay(2.4, function()
		Images.set(p, Demo.Eggs[egg][1])
	end)
	table.insert(pets, pet)
	local page = win("Pets").PagePets
	page.None.Visible, page.List.Visible = false, true
	page.Count.Text = `PET STORAGE  {#pets} / {Demo.Pets.Room}`
	local s = Kit.slot(page.List, pet, { 0, 0, 190, 190 }, pet, "Rare", true)
	s.LayoutOrder = -#pets
	s.Picture.Position = UDim2.fromOffset(27, 14)
	Kit.say(s, string.upper(pet), 95, 158, 13)
end

function Live.close()
	local g = open
	if not g then
		return
	end
	open = nil
	sound("Close")
	local w = g.Root.Window
	to(g.Dim, 0.16, { BackgroundTransparency = 1 })
	to(w, 0.16, { Position = rest(w) + UDim2.fromOffset(0, 40) }, Ease.Quad, Way.In)
	to(w.Pop, 0.16, { Scale = 0.7 }, Ease.Back, Way.In).Completed:Once(function()
		if open ~= g then
			g.Enabled = false
		end
	end)
	GuiService.SelectedObject = nil
	if g.Name == "Boss" and boss.Left > 0 then -- closed without an answer
		boss.Left = 0
		Fight.start(Fight.Wave + 1)
	end
end

local function bag()
	local w = win("Bag")
	local kind, text = w:GetAttribute("Kind") or "All", string.upper(w.Search.Input.Text)
	w.Sort.Face.Words.Text = if sorts.Bag == 1 then "RAREST FIRST" else "NAME A - Z"
	local rare = { Secret = 1, Mythic = 2, Legend = 3, Epic = 4, Rare = 5, Common = 6 } :: any
	for _, s in w.List:GetChildren() do
		local n = s:GetAttribute("Item")
		if n then
			local t = Demo.Items[n]
			s.Visible = (kind == "All" or t[8] == kind) and (text == "" or string.find(t[2], text, 1, true) ~= nil)
			s.LayoutOrder = if sorts.Bag == 1 then rare[t[4]] else string.byte(t[2]) * 256 + string.byte(t[2], 2)
		end
	end
end

local function item(n: number)
	local t, side = Demo.Items[n], win("Bag").Side
	side:SetAttribute("Item", n)
	side.Slot:Destroy()
	Kit.slot(side, "Slot", { 217, 13, 190, 190 }, t[1], t[4]).ZIndex = 3
	Motion.bump(side.Slot, 1.12)
	local hex = Color3.fromHex((Look.Rare :: any)[t[4]])
	side.Title.Text, side.Title.TextColor3 = t[2], hex
	side.Rare.Text, side.Rare.TextColor3 = string.upper(t[4]), hex
	side.Owned.Text, side.Text.Text, side.Found.From.Text = "OWNED: " .. t[3], t[5], t[6]
	side.Use.Face.Words.Text = t[7]
end

-- What happens when another one of a set is picked
local picked: { [string]: (any, string) -> () } = {
	Page = function(w, value)
		for _, p in w:GetChildren() do
			if string.sub(p.Name, 1, 4) == "Page" then
				p.Visible = p.Name == "Page" .. value
			end
		end
		Motion.cascade(parts(w["Page" .. value]), 0)
	end,
	Kind = function(w, value)
		w:SetAttribute("Kind", value)
		bag()
	end,
	Form = function(w, value)
		form = value
		Live.hero(shown)
		Motion.bump(w.Stage.Clip.Picture, 1.15)
		Motion.flash(w.Stage)
	end,
	Set = function(_, value)
		set = value
		draw(true)
		Motion.cascade(parts(win("Heroes").PageTeam.Equipped), 0)
	end,
}

local function choose(hit: any)
	local name = hit:GetAttribute("Choice")
	for _, other in hit.Parent:GetChildren() do
		if other:GetAttribute("Choice") == name then
			local on = other == hit
			Kit.paint(other, if on then "Gold" else "Grey")
			other.Face.Words.TextColor3 = if on then Color3.new(1, 1, 1) else Color3.fromHex(T.Dim)
		end
	end
	picked[name](hit:FindFirstAncestor("Window"), hit:GetAttribute("Value"))
end

function Live.page(name: string, value: string)
	local tab = win(name):FindFirstChild(value)
	if tab then
		choose(tab)
	end
end

-- page: which tab, for example Live.open("Pets", "Eggs")
function Live.open(name: string, page: string?)
	local g = holder:FindFirstChild(name) :: any
	if not g or not g:GetAttribute("Window") then
		return
	end
	if page then
		Live.page(name, page)
	end
	if open == g then
		if not page then
			Live.close() -- the same button closes it again
		end
		return
	end
	if open then
		open.Enabled = false
	end
	open = g
	if hovered then
		hovered() -- the window covers the button, so it never hears that the mouse left
	end
	sound("Open")
	g.Enabled = true
	local w = g.Root.Window
	w.Pop.Scale = 1
	local list = parts(w)
	w.Pop.Scale = 0.7
	w.Position = rest(w) + UDim2.fromOffset(0, 50)
	g.Dim.BackgroundTransparency = 1
	to(g.Dim, 0.2, { BackgroundTransparency = g:GetAttribute("Dark") })
	to(w, 0.24, { Position = rest(w) }, Ease.Quint)
	to(w.Pop, 0.28, { Scale = 1 }, Ease.Back)
	Motion.cascade(list, 0.08)
	local ribbon, close = w:FindFirstChild("Ribbon"), w:FindFirstChild("Close")
	if ribbon then
		Motion.pop(ribbon, 0.1, 0.5)
	end
	if close then
		Motion.pop(close, 0.16)
	end
	if w:GetAttribute("Bang") then
		Motion.bump(w.Stage.Picture, 1.6)
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = close or w:FindFirstChildWhichIsA("TextButton")
	end
end

-- The secret boss asks if you want to fight. After some seconds he goes away.
function Live.boss()
	if boss.Never then
		Fight.start(Fight.Wave + 1)
		return
	elseif boss.Always then
		Fight.boss()
		return
	end
	while open do -- the player looks at something, the boss waits
		task.wait(0.2)
	end
	boss.Left = Demo.Boss.Wait
	Live.open("Boss")
	while boss.Left > 0 do
		win("Boss").Ignore.Face.Words.Text = `IGNORE ({boss.Left})`
		task.wait(1)
		boss.Left -= 1
		if boss.Left == 0 and open == holder.Boss then
			Live.close()
			Fight.start(Fight.Wave + 1)
		end
	end
end

local function sign()
	local w = win("Guild").Found
	w.Sign.Body.BackgroundColor3 = Kit.tone(guild.Banner, 0.35)
	Images.set(w.Sign.Picture, guild.Emblem)
	to(w.Sign.Picture, 0.15, { ImageColor3 = Color3.fromHex(guild.Color) })
	Motion.bump(w.Sign.Picture, 1.2)
end

local function setting(b: any)
	local answers = string.split(b:GetAttribute("Answers"), "|")
	local words = b.Face.Words
	local at = table.find(answers, words.Text) or 1
	local new = answers[at % #answers + 1]
	local name = b:GetAttribute("Setting")
	words.Text = new
	Kit.paint(b, if new == "OFF" then "Grey" else "Green")
	Motion.bump(words, 1.25)
	if name == "BATTLE SPEED" then
		Fight.Speed = tonumber(string.sub(new, 1, 1)) or 1
		holder.Hud.Root.Play.Speed.Face.Words.Text = new
	elseif name == "SCREEN SHAKE" then
		Fight.Shake = new == "ON"
	elseif name == "DAMAGE NUMBERS" then
		Fight.Numbers = new == "ON"
	elseif name == "EFFECTS" then
		Fight.Effects = new == "ON"
	end
	if Live.on.Setting then
		Live.on.Setting(name, new)
	end
end

local function answer(b: any, fight: boolean)
	boss.Left = 0
	Live.close()
	if fight then
		Fight.boss()
	else
		Fight.start(Fight.Wave + 1)
	end
end

local function another(key: string, many: number)
	(sorts :: any)[key] = (sorts :: any)[key] % many + 1
end

-- What the buttons with the attribute Do do. A name that is not here goes to Live.on.Go.
local does: { [string]: (any) -> () } = {
	Pause = function(b)
		Fight.Paused = not Fight.Paused
		b.Face.Words.Text = if Fight.Paused then "RESUME" else "PAUSE"
		Kit.paint(b, if Fight.Paused then "Gold" else "Purple")
	end,
	Speed = function(b)
		Fight.Speed = Fight.Speed % 3 + 1
		b.Face.Words.Text = Fight.Speed .. "x"
		local other = find(win("Settings").PageGame["BATTLE SPEED"], "Answer")
		other.Face.Words.Text = Fight.Speed .. "x"
	end,
	Auto = function(b)
		Fight.Specials = not Fight.Specials
		Kit.paint(b, if Fight.Specials then "Green" else "Grey")
		if not Fight.Specials then
			Live.say("TAP A HERO WHEN THE BLUE BAR IS FULL")
		end
	end,
	PLAY = function()
		Live.say("NEW RUN - WAVE 1")
		Fight.start(1)
	end,
	Locked = function(b)
		no(b)
		Live.say("TRADING OPENS AT LEVEL 50", T.Red)
	end,
	Rewards = function(b)
		if Live.on.Go then
			Live.on.Go("Rewards")
		else
			local goal = gems + 100
			Motion.fly(layer, b, holder.Hud.Root.Top.Purse.Gem, "GemBlue", 8, function()
				Live.gems(goal)
			end)
		end
	end,
	-- the boss
	Fight = function(b)
		answer(b, true)
	end,
	Ignore = function(b)
		answer(b, false)
	end,
	Always = function(b)
		boss.Always = true
		answer(b, true)
	end,
	Never = function(b)
		boss.Never = true
		answer(b, false)
	end,
	Info = function()
		Live.say("HE HITS THE WHOLE TEAM EVERY FEW SECONDS.\nBRING A HEALER AND A MOSS KNIGHT.")
	end,
	-- heroes
	StatsHelp = function()
		Live.say("THE GREY NUMBER IS THE HIGHEST A HERO CAN REACH.\nGEAR AND CRESTS MAKE THE WHITE ONE GROW.")
	end,
	LevelUp = function(b)
		if Live.on.LevelUp then
			Live.on.LevelUp(shown)
		elseif pay(b, 100) then
			Live.level(shown, Screens.hero(shown).Level + 1)
		end
	end,
	Remove = function()
		equip(shown)
	end,
	Awaken = function(b)
		if Live.on.Awaken then
			Live.on.Awaken(shown)
		else
			no(b)
			Live.say("NEEDS LEVEL 60 AND 5,000 GEMS", T.Red)
		end
	end,
	TeamUp = function()
		Live.say("FIGHT BESIDE BONE PIRATE:\nBOTH GET +10% ATK")
	end,
	Swap = function(b)
		local p = win("Hero").Stage.Clip.Picture
		p:SetAttribute("Turned", not p:GetAttribute("Turned"))
		Images.set(p, shown, p:GetAttribute("Turned"))
		Motion.bump(p, 1.08)
	end,
	Class = function()
		another("Class", #CLASS)
		filter()
	end,
	Type = function()
		another("Type", #KIND)
		filter()
	end,
	Best = function()
		local list = table.clone(Demo.Heroes)
		table.sort(list, function(a: any, b: any)
			return a.Power > b.Power
		end)
		local best = { "", "", "", "" }
		for i = 1, 4 do -- shooters and healers like to stand behind
			local h = list[i]
			local first, second = if h.Class == "Fist" then 4 else 1, if h.Class == "Fist" then 3 else 2
			local at = if best[first] == "" then first elseif best[second] == "" then second else table.find(best, "")
			best[at or 1] = h.Picture
		end
		Live.team(best)
		Motion.cascade(parts(win("Heroes").PageTeam.Equipped), 0)
	end,
	Sort = function()
		if open == holder.Heroes then
			another("Heroes", #SORT)
			filter()
		elseif open == holder.Bag then
			another("Bag", 2)
			bag()
		end
	end,
	-- bag
	Use = function()
		local t = Demo.Items[win("Bag").Side:GetAttribute("Item") or 1]
		if Live.on.Use then
			Live.on.Use(t[1])
		elseif t[7] == "OPEN CRESTS" then
			Live.open("Heroes", "Crests")
		elseif t[7] == "GO TO GEAR" then
			Live.open("Heroes", "Gear")
		elseif t[7] == "HATCH" then
			Live.open("Pets", "Eggs")
		else
			Live.say(t[2] .. " USED", T.Green)
		end
	end,
	-- guild
	Create = function(b)
		local name = win("Guild").Found.Called.Input.Text
		if #name < 3 or #name > 18 then
			no(b)
			Live.say("THE NAME NEEDS 3 TO 18 LETTERS", T.Red)
		elseif Live.on.Guild then
			Live.on.Guild(name, guild.Banner, guild.Emblem, guild.Color)
		elseif pay(b, Demo.Guild.Price) then
			Live.say("YOUR GUILD IS READY!", T.Green)
		end
	end,
	Look = function()
		local join = win("Guild").Join
		local text, n = string.upper(join.Search.Input.Text), 0
		for _, row in join.List:GetChildren() do
			local name = row:GetAttribute("Name")
			if name then
				row.Visible = string.find(name, text, 1, true) ~= nil
				if row.Visible then
					row.Position = UDim2.fromOffset(row.Position.X.Offset, n * 109 + 49.5)
					n += 1
				end
			end
		end
		join.List.CanvasSize = UDim2.fromOffset(0, n * 109)
		Motion.cascade(parts(join.List), 0)
		if n == 0 then
			Live.say("NO GUILD WITH THIS NAME", T.Red)
		end
	end,
	Inspect = function(b)
		Live.say(b.Parent.Name .. "\n9 OF 10 MEMBERS")
	end,
	Request = function(b)
		if b.Face.Words.Text ~= "SENT" then
			b.Face.Words.Text = "SENT"
			Kit.paint(b, "Grey")
			if Live.on.Request then
				Live.on.Request(b.Parent.Name)
			end
		end
	end,
}

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Close") then
		Live.close()
	elseif get("Choice") then
		choose(b)
	elseif get("Slot") then -- a place in the team
		local slot = get("Slot")
		if table.find(teams[set], shown) or not teams[set][slot] then
			if teams[set][slot] ~= "" then
				Live.hero(teams[set][slot])
			end
		else
			equip(shown, slot)
		end
	elseif get("Hero") then
		local picture = get("Hero")
		if b.Parent == holder.Hud.Root.Team then
			local at = table.find(teams[set], picture)
			if not Fight.Specials and at and Fight.ready("Hero" .. at) then
				Fight.special("Hero" .. at)
				return
			end
			Live.hero(picture)
			Live.open("Hero")
		else
			Live.hero(picture)
			Motion.bump(win("Heroes").PageTeam.Side.Hole.Clip.Picture, 1.15)
		end
	elseif get("Open") then
		Live.open(get("Open"))
	elseif get("Page") then
		Live.page(open.Name, get("Page"))
	elseif get("Setting") then
		setting(b)
	elseif get("Item") then
		item(get("Item"))
	elseif get("Treasure") then
		local t = Demo.Boss.Treasures[get("Treasure")]
		Live.say(`{t[3]}\n{t[4]}`)
	elseif get("Egg") then
		local e = Demo.Eggs[get("Egg")]
		if Live.on.Hatch then
			Live.on.Hatch(get("Egg"))
		elseif pay(b, e[3]) then
			local luck = math.random() * 100
			for _, o in e[5] do
				luck -= o[2]
				if luck <= 0 then
					Live.hatched(get("Egg"), o[1])
					break
				end
			end
		end
	elseif get("Paint") then
		local which = get("Paint");
		(guild :: any)[which] = get("Hex")
		for _, o in b.Parent:GetChildren() do
			if o:GetAttribute("Paint") == which then
				o.Face.Picture.Visible = o == b
			end
		end
		sign()
	elseif get("Emblem") then
		guild.Emblem = get("Emblem")
		for _, o in b.Parent:GetChildren() do
			if o:GetAttribute("Emblem") then
				o.BackgroundColor3 = Color3.fromHex(if o == b then "9A7A1E" else "57506C")
			end
		end
		sign()
	elseif get("Love") then
		local on = not get("On")
		b:SetAttribute("On", on)
		Kit.paint(b, if on then "Gold" else "Grey")
		Motion.bump(b.Face.Picture, 1.5)
	elseif get("Do") then
		local name = get("Do")
		if does[name] then
			does[name](b)
		elseif Live.on.Go then
			Live.on.Go(name)
		else
			Live.say(string.upper(name) .. ": YOUR OWN SCREEN OPENS HERE")
		end
	end
end

-- Makes one thing work. Called for everything on the screens, also for things added later.
local function wire(i: any)
	local g = i:FindFirstAncestorWhichIsA("ScreenGui")
	if not g then
		return
	end
	for name, make in Motion.Loops do
		local how = i:GetAttribute(name)
		if how and not GuiService.ReducedMotionEnabled then
			local t = make(i, how)
			loops[g] = loops[g] or {}
			table.insert(loops[g], t)
			i.Destroying:Once(function()
				t:Destroy()
				local at = table.find(loops[g], t)
				if at then
					table.remove(loops[g], at)
				end
			end)
			if g.Enabled then
				t:Play()
			end
		end
	end
	if not i:IsA("TextButton") or i:GetAttribute("Wired") then
		return
	end
	i:SetAttribute("Wired", true)
	if i:GetAttribute("Press") then
		local scale = Motion.scale(i)
		local face = i:FindFirstChild("Face")
		local picture = i:FindFirstChild("Picture") or face and face:FindFirstChild("Picture")
		local over = false
		local leave: () -> ()
		local function enter()
			over, hovered = true, leave
			sound("Hover")
			to(scale, 0.12, { Scale = 1.04 }, Ease.Back)
			if picture then
				Motion.bump(picture, 1.18)
			end
		end
		function leave()
			over = false
			if hovered == leave then
				hovered = nil
			end
			to(scale, 0.12, { Scale = 1 })
		end
		i.MouseEnter:Connect(enter)
		i.MouseLeave:Connect(leave)
		i.SelectionGained:Connect(enter)
		i.SelectionLost:Connect(leave)
		i.MouseButton1Down:Connect(function() -- the face goes down one pixel, like a real key
			to(scale, 0.05, { Scale = 0.95 })
			if face then
				face.Position = UDim2.fromOffset(0, Kit.Pixel)
			end
		end)
		local function up()
			to(scale, 0.2, { Scale = if over then 1.04 else 1 }, Ease.Back)
			if face then
				face.Position = UDim2.new()
			end
		end
		i.MouseButton1Up:Connect(up)
		i.MouseLeave:Connect(up)
	end
	i.Activated:Connect(function()
		if i:GetAttribute("Press") then
			sound("Click")
			Motion.flash(i)
		end
		act(i)
	end)
end

-- The bars of the battle stats follow the fight
local function stats()
	local w = win("Stats")
	local last, peak = 0, 0
	while holder.Parent do
		task.wait(0.5)
		local sum = { Dealt = 0, Taken = 0, Healed = 0 } :: any
		local most = 1
		for _, t in Fight.Total do
			for k, v in t :: any do
				sum[k] += v
				most = math.max(most, v)
			end
		end
		local dps = math.max(math.round((sum.Dealt - last) * 2), 0)
		last, peak = sum.Dealt, math.max(peak, dps)
		if holder.Stats.Enabled then
			w.Dps.Text, w.Peak.Text = "DPS " .. comma(dps), "PEAK " .. comma(peak)
			for k, v in sum do
				w[string.upper(k)].Text = `{string.upper(k)} {comma(math.round(v))}`
			end
			for who, t in Fight.Total do
				local row = w.List:FindFirstChild(who)
				if row then
					for k, v in t :: any do
						to(row[k].Full, 0.4, { Size = UDim2.fromScale(v / most, 1) })
						row[k .. "Now"].Text = comma(math.round(v))
					end
				end
			end
		end
	end
end

-- The HUD comes in from the edges when the game starts
local function arrive()
	for name, from in
		{
			Top = Vector2.new(0, -180),
			Play = Vector2.new(0, -260),
			Who = Vector2.new(500, 0),
			Menu = Vector2.new(-180, 0),
			Event = Vector2.new(260, 0),
			Team = Vector2.new(0, 190),
		} :: { [string]: Vector2 }
	do
		local group = holder.Hud.Root[name]
		local at = rest(group)
		group.Position = at + UDim2.fromOffset(from.X, from.Y)
		to(group, 0.55, { Position = at }, Ease.Back, Way.Out, 0.2)
	end
end

function Live.start(where: Instance)
	holder = where
	for _, name in { "1", "2", "3", "4", "PVP" } do
		teams[name] = table.clone(Demo.Team)
	end
	layer = Kit.new(
		"ScreenGui",
		{ Name = "Flying", DisplayOrder = 60, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None },
		where
	)
	fit()
	for _, g in where:GetChildren() do
		if g:IsA("ScreenGui") and g:FindFirstChild("Root") then
			for _, i in g:GetDescendants() do
				wire(i)
			end
			if g.Name ~= "Stage" then
				g.DescendantAdded:Connect(function(i)
					task.defer(wire, i)
				end)
			end
			g:GetPropertyChangedSignal("Enabled"):Connect(function()
				wake(g)
			end)
		end
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	win("Heroes").PageTeam.Search.Input:GetPropertyChangedSignal("Text"):Connect(filter)
	win("Bag").Search.Input:GetPropertyChangedSignal("Text"):Connect(bag)
	Live.hero(shown)
	Live.gems(gems)
	bag()
	arrive()

	local wave = holder.Hud.Root.Top.Wave
	local best = Demo.Wave.Best
	Fight.on.Wave = function(n: number)
		wave.Now.Text = "WAVE " .. n
		Motion.bump(wave.Now, 1.3)
		best = math.max(best, n - 1)
		wave.Best.Text = "BEST " .. best
		local left = Demo.Wave.Boss - n % Demo.Wave.Boss
		wave.Boss.Text = if left == Demo.Wave.Boss then "BOSS!" else "BOSS IN " .. left
	end
	Fight.on.Boss = Live.boss
	Fight.on.Won = function()
		Live.say("THE BOSS IS DOWN! +500 GEMS", T.Green)
		Live.gems(gems + 500)
	end
	Fight.on.Change = function(u: Fight.Unit)
		local card = holder.Hud.Root.Team:FindFirstChild(u.Who)
		if card then
			to(card.Health.Room.Full, 0.15, { Size = UDim2.fromScale(u.Health / u.Full, 1) })
			to(card.Energy.Room.Full, 0.15, { Size = UDim2.fromScale(u.Energy, 1) })
			write(card.Health.Words, `{math.ceil(u.Health)} / {u.Full}`)
			write(card.Energy.Words, if u.Energy >= 1 then "READY" else "")
		end
	end
	local stage = where:FindFirstChild("Stage") :: any
	if stage then
		task.spawn(Fight.run, stage.Root.Field)
	end
	task.spawn(stats)
	-- a prompt in the world with the attribute Open = "Bag" opens that window
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local name = prompt:GetAttribute("Open") :: any
		if name then
			Live.open(name)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, busy)
		if not busy and input.KeyCode == Enum.KeyCode.ButtonB then
			Live.close()
		end
	end)
end

return Live
