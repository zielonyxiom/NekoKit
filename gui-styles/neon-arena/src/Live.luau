--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives coins, gems, spins or things for real: your server decides, then you call the functions below.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Demo = require(script.Parent.Demo)
local Images = require(script.Parent.Images)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)
local Screens = require(script.Parent.Screens)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open", "Close", "No", "Tick", "Won" or "Score".
-- Without a function the example acts as if the server said yes.
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Go = nil :: ((string) -> ())?, -- buttons without a screen here: Invite, Rewards, Refresh, Season, BuyLucky
	Mode = nil :: ((string) -> ())?, -- Quick, Ranked or Private was clicked. Then call Live.play
	Sport = nil :: ((string) -> ())?, -- the player chose another sport. Then call Live.sport
	Spin = nil :: ((string, boolean) -> ())?, -- Abilities or Styles, lucky. Then call Live.spun
	Equip = nil :: ((string, string) -> ())?, -- Abilities or Styles, name
	Lock = nil :: ((string, boolean) -> ())?, -- a locked one can't be lost by a spin
	Use = nil :: ((string, string) -> ())?, -- a group like Balls and the Id, "" is nothing
	Buy = nil :: ((string) -> ())?, -- the Id of a bundle, a pass or a thing, or Gems2, Coins3. Then call Live.got(id)
	Gift = nil :: ((string) -> ())?,
	Redeem = nil :: ((string) -> ())?, -- a code. Then call Live.say
	Save = nil :: (({ [string]: any }) -> ())?, -- the profile: Titles, Cards and Number
	Join = nil :: ((string) -> ())?, -- the tag of a clan
	Create = nil :: (() -> ())?,
	Setting = nil :: ((string, any) -> ())?, -- Id, and true, false or 0 to 1
	-- a button of the match goes down or up: the Id of a move, Power or Aim. Your game reads keys and gamepad.
	Act = nil :: ((string, boolean) -> ())?,
	Continue = nil :: (() -> ())?, -- after the best player. Then call Live.lobby
}

local holder: any
local layer: any -- on top of everything: messages, things that fly, the bands between two screens
local blur: any
local open: any = nil -- the window or big screen that is open
local playing = false -- true while the match is shown
local busy = false -- the bands run over the screen
local loops: { [any]: { Tween } } = {}
local plates: { [any]: { any } } = {} -- the stretched frames of each screen
local home: { [any]: UDim2 } = {} -- never a weak table: it forgets things that are still on the screen
local hovered: (() -> ())? = nil
local you = Demo.Player
local count = table.clone(Demo.Spins) :: any
local pity = table.clone(Demo.Pity) :: any
local using = table.clone(Demo.Using) :: any
local shown = table.clone(Demo.Using) :: any -- which ability and style is looked at
local locked = { Abilities = false, Styles = false } :: any
local lucky = false -- the chances on the right are the lucky ones
local rolling = false
local wear = table.clone(Demo.Wear) :: any
local group = "Balls" -- of the inventory
local sorts = { "Rarity", "Name" }
local sorted = 1
local picked = "" -- the thing in the preview
local filter = "TOP" -- of the clans
local clan: any = nil
local mine = false -- the player has the ball
local match = { Home = Demo.Match.Home, Away = Demo.Match.Away, Left = Demo.Match.Left }
local profile = { Titles = Demo.Wear.Titles or "", Cards = Demo.Wear.Cards or "", Number = Demo.Player.Number } :: any
local to, tone = Motion.to, Kit.tone
local T = Look.Text
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection
local hex = Color3.fromHex
local RARE = Look.Rare :: any

local function sound(name: string)
	if Live.on.Sound then
		Live.on.Sound(name)
	end
end

local function rest(i: any): UDim2
	if not home[i] then
		home[i] = i.Position
		i.Destroying:Once(function()
			home[i] = nil
		end)
	end
	return home[i]
end

local function root(name: string): any
	return holder[name].Root
end

local function no(b: any)
	sound("No")
	Motion.shake(b)
end

-- A short message at the top that goes away by itself
local note: any = nil
function Live.say(text: string, color: string?)
	if note then
		note:Destroy()
	end
	local s = holder.Lobby.Root.Fit.Scale
	local wide = math.max(#text * 17 + 90, 320)
	local n = Kit.hit(layer, "Note", { 0, 0, wide, 72 }, { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 60 })
	note = n
	Kit.new("UIScale", { Scale = s }, n)
	local body = Kit.frame(n, "SlantDark", color or "Cyan", 72 / 208)
	body.SliceScale = 72 / 208 * s
	Kit.say(n, text, wide / 2, 36, 28, nil, nil, nil, "Lean")
	n.Position = UDim2.new(0.5, 0, 0, -100 * s)
	to(n, 0.3, { Position = UDim2.new(0.5, 0, 0, 128 * s) }, Ease.Back)
	local function away()
		if note == n then
			note = nil
			to(n, 0.2, { Position = UDim2.new(0.5, 0, 0, -100 * s) }, Ease.Quad, Way.In).Completed:Once(function()
				n:Destroy()
			end)
		end
	end
	n.Activated:Connect(away)
	task.delay(1.6 + #text * 0.03, away)
end

local function seen(i: any, top: any): boolean
	return i == top or (not (i:IsA("GuiObject") and not i.Visible) and seen((i :: any).Parent, top))
end

-- What pops in when this opens: only things that are on the screen right now
local function parts(i: Instance): { any }
	local list = {}
	for _, d in i:GetDescendants() do
		if d:GetAttribute("Appear") and seen(d, i) then
			local g = d :: any
			local scroll = g:FindFirstAncestorWhichIsA("ScrollingFrame") :: any
			if not scroll or g.AbsolutePosition.Y < scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y then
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

-- The corners of stretched plates don't follow a UIScale, so they get their size here
local function corner(g: any, i: any)
	i.SliceScale = i:GetAttribute("Slice") * math.max(g.Root.Fit.Scale, 0.05)
end

-- Every screen says how wide and high it has to be. Phones get bigger parts, or fingers miss them.
function Live.fit()
	local camera = workspace.CurrentCamera
	local v = if camera then camera.ViewportSize else Vector2.new(1861, 1048)
	-- a phone with a notch: the camera only knows the safe part, the screens go behind the notch too
	local left, right = 0, 0
	if layer and layer.AbsoluteSize.X > v.X + 1 then
		left = math.max(0, -layer.AbsolutePosition.X)
		right = math.max(0, layer.AbsoluteSize.X - v.X - left)
		v = Vector2.new(layer.AbsoluteSize.X, v.Y)
	end
	for _, g in holder:GetChildren() do
		if not g:GetAttribute("Wide") then
			continue
		end
		local r = g.Root
		local s = math.min(v.X / g:GetAttribute("Wide"), v.Y / g:GetAttribute(if v.Y < 520 then "Tall" else "High"))
		r.Fit.Scale = s
		r.Size = UDim2.fromScale(1 / s, 1 / s)
		-- what sits at a side moves out of the notch. The padding leaves the positions as they are
		for _, i in r:GetChildren() do
			local at = i:GetAttribute("Side")
			if at == 0 or at == 1 then
				local by = (if at == 0 then left else -right) / s
				i.Notch.PaddingLeft, i.Notch.PaddingRight = UDim.new(0, by), UDim.new(0, -by)
			end
		end
		for _, i in plates[g] or {} do
			corner(g, i)
		end
		if g.Name == "Lobby" then -- on a phone the right side moves up, so the season stays on the screen
			local side = r.Right
			local at =
				UDim2.new(1, -1861, 0.5, if v.Y >= 520 then -524 elseif right > 0 then -524 - 236 else -524 - 122)
			if not open and not playing then
				side.Position = at
			end
			rest(side)
			home[side] = at
		end
	end
end

-- ---------------------------------------------------------------- numbers

function Live.coins(amount: number)
	you.Coins = amount
	Motion.count(root("Lobby").Left.Coins.Face.Now, amount, Kit.short)
	for _, kind in { "Abilities", "Styles" } do
		Motion.count(root(kind).Low.Money.Now, amount, Kit.comma)
	end
end

function Live.gems(amount: number)
	you.Gems = amount
	Motion.count(root("Lobby").Left.Gems.Face.Now, amount, Kit.short)
	Motion.count(root("Shop").Window.Purse.Face.Now, amount, Kit.comma)
end

-- part: how much of the next level is done, 0 to 1
function Live.level(level: number, part: number)
	you.Level, you.Part = level, part
	local f = root("Lobby").Left.Level.Face
	f.Now.Text = "LVL " .. level
	to(f.Bar.Full, 0.4, { Size = UDim2.fromScale(part, 1) })
	Motion.bump(f.Now, 1.2)
end

-- How many level rewards wait
function Live.rewards(many: number)
	you.Rewards = many
	local b = root("Lobby").Left.Many
	b.Face.Now.Text = tostring(many)
	b.Visible = many > 0
	Motion.bump(b.Face.Now)
end

-- Task n of the list on the right
function Live.task(n: number, done: number)
	local t = Screens.sport().Tasks[n]
	local r = root("Lobby").Right.Tasks["Task" .. n]
	t[4] = math.min(done, t[5])
	local full = t[4] >= t[5]
	r.Now.Text = `{t[4]} / {t[5]}`
	r.Now.Visible = not full
	if full and not r.Done.Visible then
		Motion.pop(r.Done)
	end
	r.Done.Visible = full
	to(r.Bar.Full, 0.4, { Size = UDim2.fromScale(t[4] / t[5], 1) }, Ease.Quint)
end

local function tasks()
	for n, t in Screens.sport().Tasks do
		local r = root("Lobby").Right.Tasks:FindFirstChild("Task" .. n)
		if r then
			Images.set(r.Picture, t[1])
			r.Get.Text, r.Text.Text = tostring(t[2]), t[3]
			r.Text.TextSize = math.min(19, 400 / #t[3])
			Live.task(n, t[4])
		end
	end
end

-- ---------------------------------------------------------------- opening and closing

local function hud(show: boolean)
	local r = root(if playing then "Match" else "Lobby")
	if playing and not show then
		r.Call.Visible = false
	end
	for name, from in
		{
			Top = Vector2.new(0, -240),
			Low = Vector2.new(0, 420),
			Right = Vector2.new(460, 0),
			Left = Vector2.new(-460, 0),
			Corner = Vector2.new(300, 0),
		} :: { [string]: Vector2 }
	do
		local side = r:FindFirstChild(name)
		if side then
			local at = rest(side)
			to(
				side,
				if show then 0.4 else 0.22,
				{ Position = if show then at else at + UDim2.fromOffset(from.X, from.Y) },
				if show then Ease.Back else Ease.Quad,
				if show then Way.Out else Way.In
			)
		end
	end
end

local function deep(on: boolean) -- the world behind a window gets soft
	if blur then
		to(blur, 0.25, { Size = if on then 16 else 0 })
	end
end

local function focus(g: any)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		for _, b in g:GetDescendants() do
			if b:IsA("TextButton") and b:GetAttribute("Press") and seen(b, g) then
				GuiService.SelectedObject = b
				return
			end
		end
	end
end

local function shut(g: any) -- a window goes away
	local w = g.Root.Window
	to(g.Root.Dim, 0.16, { BackgroundTransparency = 1 })
	to(w, 0.16, { Position = rest(w) + UDim2.fromOffset(0, 40) }, Ease.Quad, Way.In)
	to(w.Pop, 0.16, { Scale = 0.75 }, Ease.Back, Way.In).Completed:Once(function()
		if open ~= g then
			g.Enabled = false
		end
	end)
end

local function rise(g: any) -- a window comes in
	g.Enabled = true
	local w = g.Root.Window
	w.Pop.Scale = 1
	local list = parts(w)
	w.Pop.Scale = 0.75
	w.Position = rest(w) + UDim2.fromOffset(0, 60)
	g.Root.Dim.BackgroundTransparency = 1
	to(g.Root.Dim, 0.2, { BackgroundTransparency = 0.42 })
	to(w, 0.24, { Position = rest(w) }, Ease.Quint)
	to(w.Pop, 0.28, { Scale = 1 }, Ease.Back)
	Motion.cascade(list, 0.08)
	if w:FindFirstChild("Close") then
		Motion.pop(w.Close, 0.16)
	end
	focus(g)
end

-- Runs the bands over the screen and changes everything behind them
local function change(half: () -> (), after: (() -> ())?)
	if busy then
		return
	end
	busy = true
	sound("Open")
	Motion.wipe(layer, function()
		half()
		busy = false
		if after then
			after()
		end
	end)
end

function Live.close()
	if busy or rolling then
		return
	end
	if hovered then
		hovered()
	end
	GuiService.SelectedObject = nil
	local g = open
	if not g or g.Name == "Mvp" then
		return
	end
	if g:GetAttribute("Cover") then
		change(function()
			g.Enabled = false
			open = nil
			hud(true)
		end)
	else
		open = nil
		sound("Close")
		shut(g)
		deep(false)
		hud(true)
	end
end

-- name: a screen of Screens.Order. what: a part of it, for example Live.open("Shop", "Gems")
function Live.open(name: string, what: string?)
	local g = holder:FindFirstChild(name) :: any
	if busy or rolling or not g or (g == open and not what) or (open and open.Name == "Mvp") then
		return
	end
	if note then
		note:Destroy()
		note = nil
	end
	if hovered then
		hovered() -- the window covers the button, so it never hears that the mouse left
	end
	if name == "Inventory" then
		Live.group(what or group)
	elseif name == "Career" then
		Live.page(what or "Home")
	elseif name == "Abilities" or name == "Styles" then
		Live.power(name, using[name])
	end
	if g == open then
		if name == "Shop" and what then
			Live.shelf(what)
		end
		return
	end
	local old = open
	if g:GetAttribute("Cover") then
		change(function()
			if old then
				old.Enabled = false
			end
			open = g
			g.Enabled = true
			deep(false)
			hud(false)
			Motion.cascade(parts(g), 0.1)
			if g.Root:FindFirstChild("Mid") then
				task.spawn(Live.body, g.Root.Mid.You)
			end
			focus(g)
		end)
		return
	end
	local function enter()
		if old then
			old.Enabled = false
		end
		open = g
		deep(true)
		hud(false)
		rise(g)
		if name == "Shop" then
			g.Root.Window.List.CanvasPosition = Vector2.zero
			if what then
				Live.shelf(what)
			end
		end
	end
	if old and old:GetAttribute("Cover") then
		change(enter)
	else
		sound("Open")
		enter()
	end
end

-- Shows the character of the player where the picture of the example is
function Live.body(label: any)
	local character = Players.LocalPlayer.Character :: any
	local old = label:FindFirstChild("Body")
	if old then
		old:Destroy()
	end
	if not character or not character:FindFirstChild("Humanoid") then
		return
	end
	character.Archivable = true
	local copy = character:Clone()
	for _, d in copy:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = d.Name == "HumanoidRootPart"
		end
	end
	local view = Kit.new("ViewportFrame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = Color3.fromRGB(170, 170, 190),
		LightColor = Color3.fromRGB(255, 244, 224),
		LightDirection = Vector3.new(-0.6, -0.8, 1),
		ZIndex = 3,
	}, label)
	local world = Kit.new("WorldModel", {}, view)
	copy:PivotTo(CFrame.Angles(0, math.rad(188), 0))
	copy.Parent = world
	local high = copy:GetExtentsSize().Y
	local middle = copy:GetBoundingBox().Position
	local camera = Kit.new("Camera", { FieldOfView = 28 }, view)
	camera.CFrame = CFrame.lookAt(middle + Vector3.new(0, high * 0.08, high * 2.25), middle)
	view.CurrentCamera = camera
	label.ImageTransparency = 1
	local person = copy.Humanoid
	person.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local idle = Instance.new("Animation")
	idle.AnimationId = if person.RigType == Enum.HumanoidRigType.R15
		then "rbxassetid://507766388"
		else "rbxassetid://180435571"
	local ok, track = pcall(function()
		return person:FindFirstChildOfClass("Animator"):LoadAnimation(idle)
	end)
	if ok and track then
		track.Looped = true
		track:Play()
	end
end

-- ---------------------------------------------------------------- styles and auras

-- Shows this style or aura in the middle of its screen
-- ---------------------------------------------------------------- the sport

-- The three cards at the bottom of the match show the moves of now
local function moves()
	local low = root("Match").Low
	local s = Screens.sport()
	local keys = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	for i, m in if mine then s.Mine else s.Free do
		local b = low["Move" .. i]
		local z = b.Size.X.Offset
		Images.set(b.Face.Pose, m.Pose)
		local at = m.Ball
		b.Face.Ball.Visible = at ~= nil
		if at then
			b.Face.Ball.Position = UDim2.fromOffset(at[1] * z, at[2] * z)
			b.Face.Ball.Size = UDim2.fromOffset(at[3] * z, at[3] * z)
		end
		b:FindFirstChild("Name").Text = m.Name
		b:FindFirstChild("Name").TextSize = math.min(if i == 3 then 27 else 32, z * 1.45 / #m.Name)
		b.KeyRoom:ClearAllChildren()
		Kit.key(b.KeyRoom, m.Key, 0, 0, if i == 3 then 26 else 34)
		b.KeyRoom.Visible = keys
	end
end

-- Changes the ball, the icons, the moves, the tasks and all words to another sport of Demo.Sports
function Live.sport(id: string)
	assert(Demo.Sports[id], "There is no sport called " .. id)
	Demo.Sport = id
	local s = Screens.sport()
	for _, g in holder:GetChildren() do
		for _, i in g:GetDescendants() do
			if i:GetAttribute("SportIcon") then
				Images.set(i, "Flat" .. s.Ball)
			elseif i:GetAttribute("SportBall") then
				Images.set(i, (if i:GetAttribute("SportBall") == "White" then "White" else "") .. s.Ball)
			elseif i:GetAttribute("Sport") and i:FindFirstChild("Body") then
				local on = i:GetAttribute("Sport") == id
				i.Body.ImageColor3 = tone(if on then "Lime" else "Cyan", 1)
				i.Words.TextColor3 = tone(if on then "Lime" else "White", 1)
			end
		end
	end
	for _, b in root("Styles").Left.Shelf.List:GetChildren() do
		local name = b:GetAttribute("Power")
		if name then
			b:FindFirstChild("Name").Text = Screens.called("Styles", name)
		end
	end
	for i, line in s.Stats do
		local r = root("Career").Window.PageStats:FindFirstChild("Stat" .. i)
		if r then
			r.What.Text, r.Now.Text = line[1], line[2]
		end
	end
	tasks()
	moves()
	Live.power("Styles", shown.Styles)
end

-- ---------------------------------------------------------------- abilities and styles

local function find(kind: string, name: string): Demo.Power
	for _, p in Screens.powers(kind) do
		if p.Name == name then
			return p
		end
	end
	return Screens.powers(kind)[1]
end

-- The chances of now, in percent. What the player reads and what the example rolls comes from here.
function Live.chances(kind: string, luck: boolean): { [string]: number }
	local all = table.clone(if luck then Demo.Odds.Lucky or {} else Demo.Odds.Normal)
	if not luck and kind == "Abilities" and you.Level >= Demo.Odds.SecretLevel then
		all.Common -= Demo.Odds.Secret
		all.Secret = Demo.Odds.Secret
	end
	return all
end

local function members(kind: string, rare: string): { string }
	local all = {}
	for _, p in Screens.powers(kind) do
		if p.Rare == rare then
			table.insert(all, p.Name)
		end
	end
	return all
end

local function percent(n: number): string
	return (string.gsub(string.gsub(string.format("%.2f", n), "0+$", ""), "%.$", "")) .. "%"
end

local function odds(kind: string)
	local right = root(kind).Right
	local all = Live.chances(kind, lucky)
	for _, r in Look.Order do
		local b = right[r]
		b.Visible = #members(kind, r) > 0
		local closed = r == "Secret" and you.Level < Demo.Odds.SecretLevel
		b.Face.Now.Text = if closed
			then `UNLOCKS AT LVL {Demo.Odds.SecretLevel}`
			else `{string.upper(r)} ({percent(all[r] or 0)})`
		b.Face.Now.TextSize = if closed then 18 else 21
		b.Face.Now.TextColor3 = if closed then tone(RARE.Secret, 1.3) else Color3.new(1, 1, 1)
	end
	for _, n in { "Normal", "Lucky" } do
		right[n].SlantDark.ImageTransparency = if (n == "Lucky") == lucky then 0 else 0.45
	end
end

-- The small list next to the chances: what is in there, or how the free help works
local function each(kind: string, what: string)
	local r = root(kind).Right
	local e = r.Each
	local same = e.Visible and e:GetAttribute("What") == what
	e:SetAttribute("What", what)
	for _, c in e:GetChildren() do
		if c:IsA("TextLabel") then
			c:Destroy()
		end
	end
	if same then
		e.Visible = false
		return
	end
	local color = "FFFFFF"
	local high
	if what == "Info" then
		local text = string.format(Demo.PityText[1], Demo.Pity.Goal)
		if Demo.Odds.Lucky then
			text ..= "\n" .. string.format(Demo.PityText[2], Demo.Pity.Lucky) .. ", lucky ones"
		end
		text ..= "\nWithin one rarity every name has the same chance."
		Kit.say(e, text, 161, 14, 19, nil, nil, 296, "Thin")
		high = 150
		e.Position = UDim2.fromOffset(1236, 76)
	else
		color = RARE[what]
		local names = members(kind, what)
		local chance = (Live.chances(kind, lucky)[what] or 0) / math.max(#names, 1)
		for i, n in names do
			Kit.say(e, Screens.called(kind, n), 16, 26 + (i - 1) * 34, 20, nil, "Left")
			Kit.say(e, percent(chance), 306, 26 + (i - 1) * 34, 20, nil, "Right").TextColor3 = tone(color, 1.3)
		end
		high = 18 + #names * 34
		e.Position = UDim2.fromOffset(1236, r[what].Position.Y.Offset - 27)
	end
	e.Size = UDim2.fromOffset(322, high)
	e.Line.ImageColor3 = tone(color, 1)
	e.Visible = true
	Motion.pop(e, 0, 0.8)
end

local function owned(kind: string)
	for _, b in root(kind).Left.Shelf.List:GetChildren() do
		local name = b:GetAttribute("Power")
		if name then
			local p = find(kind, name)
			b.Closed.Visible = not p.Has
			local on = using[kind] == name
			b.State.Now.Text = if on then "EQUIPPED" elseif p.Has then "EQUIP" else "NOT YET"
			b.State.Now.TextColor3 = if on
				then tone(T.Green, 1)
				elseif p.Has then Color3.new(1, 1, 1)
				else tone(T.Dim, 1)
			b.Card.ImageTransparency = if p.Has then 0 else 0.45
		end
	end
end

-- Shows this ability or style in the middle of its screen, the whole room gets its color
function Live.power(kind: string, name: string)
	shown[kind] = name
	local p = find(kind, name)
	local color = RARE[p.Rare]
	local r = root(kind)
	for _, i in r:GetDescendants() do
		local much = i:GetAttribute("Tint")
		if much then
			to(i, 0.35, { [if i:IsA("ImageLabel") then "ImageColor3" else "BackgroundColor3"] = tone(color, much) })
		end
	end
	local words = Screens.called(kind, name)
	local now = r.Top.Now
	now.Text = words
	now.TextSize = math.min(72, 860 / #words)
	Kit.fade(now, { tone(color, 1.35), tone(color, 0.85) })
	r.Top.What.Text.Text = p.Text
	r.Top.Small.Text =
		`{if using[kind] == name then "Current" else "Looking at"} {if kind == "Styles" then "Style" else "Ability"}:`
	owned(kind)
end

function Live.equip(kind: string, name: string)
	using[kind] = name
	if kind == "Abilities" then
		local now = root("Match").Low.Power.Face.Now
		now.Text = string.upper(name)
		now.TextSize = math.min(19, 230 / #name)
	end
	Live.power(kind, name)
end

-- The player has this one now
function Live.learn(kind: string, name: string)
	find(kind, name).Has = true
	owned(kind)
end

-- How many spins are left. kind: Abilities, Styles or Lucky
function Live.spins(kind: string, amount: number)
	count[kind] = amount
	for _, name in { "Abilities", "Styles" } do
		local low = root(name).Low
		low.Spins.Text = `Spins Left - {count[name]}`
		low.Lucky.Face.Words.Text = if count.Lucky > 0 then `LUCKY SPIN ({count.Lucky})` else "BUY LUCKY SPINS"
		low.Lucky.Face.Words.TextSize = if count.Lucky > 0 then 23 else 20
		root("Lobby").Low[name].Dot.Visible = count[name] > 0
	end
end

-- How many spins since the last Legendary, and how many lucky ones since the last Godly
function Live.pity(kind: string, done: number, luck: number)
	pity[kind], pity[kind .. "Lucky"] = done, luck
	local f = root(kind).Facts
	f.Pity.Text = `Pity {done}/{Demo.Pity.Goal}`
	f.LuckyPity.Text = `LUCKY PITY: {luck}/{Demo.Pity.Lucky}`
	f.LuckyPity.Visible = root(kind).Low.Lucky.Visible
end

-- Some countries don't allow random things for Robux. false hides everything about lucky spins.
function Live.paid(allowed: boolean)
	for _, kind in { "Abilities", "Styles" } do
		local r = root(kind)
		for _, i in { r.Low.Lucky, r.Low.LuckyMore, r.Right.Lucky } do
			i.Visible = allowed and Demo.Odds.Lucky ~= nil
		end
		lucky = lucky and allowed
		Live.pity(kind, pity[kind], pity[kind .. "Lucky"])
		odds(kind)
	end
end

local function roll(kind: string, luck: boolean): string
	local all = Live.chances(kind, luck)
	-- the help after many spins: only the best ones are left in the list
	if luck and pity[kind .. "Lucky"] + 1 >= Demo.Pity.Lucky then
		all = { Godly = 100 }
	elseif not luck and pity[kind] + 1 >= Demo.Pity.Goal then
		all.Common, all.Rare = nil :: any, nil :: any
	end
	local sum = 0
	for r, n in all do
		sum += if #members(kind, r) > 0 then n else 0
	end
	local at = math.random() * sum
	for _, r in Look.Order do
		local names = members(kind, r)
		local n = if #names > 0 then all[r] or 0 else 0
		if n > 0 and at <= n then
			return names[math.random(#names)]
		end
		at -= n
	end
	return Screens.powers(kind)[1].Name
end

-- Runs the reel until it stops at this name, and shows it. The player owns and uses it afterwards.
function Live.spun(kind: string, name: string)
	local r = root(kind)
	if rolling or open ~= holder[kind] then
		Live.learn(kind, name)
		Live.equip(kind, name)
		return
	end
	rolling = true
	r.Right.Each.Visible = false
	local reel = r.Mid.Reel
	reel:ClearAllChildren()
	reel.Visible = true
	local band = Kit.flat(reel, { 0, 0, 900, 240 }, "05040A", 0, nil, { ZIndex = 1 })
	Kit.vanish(band, { 0, 0.12, 0 }, 0)
	for i = 0, 1 do
		-- the names come out of the dark on one side and go into it on the other
		local side = Kit.flat(reel, { i * 740, 0, 160, 240 }, "05040A", 0, nil, { Name = "Side", ZIndex = 5 })
		Kit.vanish(side, if i == 0 then { 0, 0.15, 1 } else { 1, 0.15, 0 }, 0)
		Kit.line(reel, 0, 6 + i * 226, 900, "FFFFFF", 3)
	end
	local strip = Kit.box(reel, { 0, 0, 10, 240 }, { Name = "Strip", ZIndex = 2 })
	local last, step = if Motion.calm() then 3 else 28, 208
	for i = 0, last + 3 do
		local n = if i == last then name else roll(kind, lucky)
		local color = RARE[find(kind, n).Rare]
		local c = Kit.box(strip, { i * step, 26, 188, 188 }, { Name = "Card" .. i })
		Kit.fade(Kit.card(c, "Card", "FFFFFF", 14), { tone(color, 0.95), tone(color, 0.5) })
		Kit.picture(c, "Flat" .. Screens.sport().Ball, { 24, 14, 140, 140 }, { ImageColor3 = tone(color, 0.5) })
		Kit.card(c, "Line", color, 14, { ZIndex = 4 })
		local t = Kit.say(c, Screens.called(kind, n), 94, 128, 23, nil, nil, 176)
		t.TextYAlignment, t.Size = Enum.TextYAlignment.Center, UDim2.fromOffset(176, 56)
	end
	Kit.picture(reel, "Chevron", { 435, -6, 30, 30 }, { Rotation = 90, ImageColor3 = tone("Gold", 1), ZIndex = 6 })
	Kit.picture(reel, "Chevron", { 435, 216, 30, 30 }, { Rotation = -90, ImageColor3 = tone("Gold", 1), ZIndex = 6 })
	local seconds = if Motion.calm() then 0.6 else 3.1
	local start = 450 - 94
	strip.Position = UDim2.fromOffset(start, 0)
	local ticks = 0
	local moving = strip:GetPropertyChangedSignal("Position"):Connect(function()
		local n = (start - strip.Position.X.Offset) // step
		if n ~= ticks then
			ticks = n
			sound("Tick")
		end
	end)
	-- it stops a little beside the middle and then slides there
	to(strip, seconds, { Position = UDim2.fromOffset(start - last * step - 34, 0) }, Ease.Quint)
	task.wait(seconds)
	to(strip, 0.25, { Position = UDim2.fromOffset(start - last * step, 0) }, Ease.Sine, Way.InOut)
	task.wait(0.32)
	moving:Disconnect()
	Motion.bump(strip["Card" .. last], 1.18)
	task.wait(0.35)
	reel.Visible = false
	sound("Won")
	local flare = r.Mid.Flare
	flare.Visible, flare.ImageTransparency, flare.Rotation = true, 0, 0
	Motion.scale(flare).Scale = 0.2
	to(Motion.scale(flare), 0.55, { Scale = 1.7 }, Ease.Quint)
	to(flare, 0.55, { ImageTransparency = 1, Rotation = 50 }).Completed:Once(function()
		flare.Visible = false
	end)
	Live.learn(kind, name)
	Live.equip(kind, name)
	Motion.slam(r.Top.Now)
	Motion.bump(r.Mid.You, 1.12)
	rolling = false
end

local function spin(b: any, luck: boolean)
	local kind = open.Name
	local from = if luck then "Lucky" else kind
	if count[from] < 1 then
		if luck then
			Live.go("BuyLucky")
		else
			no(b)
			Live.say("NO SPINS LEFT", "Red")
		end
		return
	end
	if locked[kind] then
		no(b)
		Motion.shake(root(kind).Left.Lock)
		Live.say("UNLOCK IT FIRST", "Red")
		return
	end
	if Live.on.Spin then
		Live.on.Spin(kind, luck)
		return
	end
	local name = roll(kind, luck)
	Live.spins(from, count[from] - 1)
	local rare = find(kind, name).Rare
	local good = rare ~= "Common" and rare ~= "Rare"
	Live.spun(kind, name)
	if luck then
		Live.pity(kind, pity[kind], if rare == "Godly" then 0 else pity[kind .. "Lucky"] + 1)
	else
		Live.pity(kind, if good then 0 else pity[kind] + 1, pity[kind .. "Lucky"])
	end
end

local function lock(kind: string, on: boolean)
	locked[kind] = on
	local left = root(kind).Left
	left.Lock.Face.Words.Text = if on then "LOCKED" else "LOCK"
	Kit.fade(left.Lock.Slant, (Look.Button :: any)[if on then "Red" else "Green"])
	Images.set(left.Sign, if on then "Lock" else "Unlock")
	Motion.bump(left.Sign)
end

-- ---------------------------------------------------------------- inventory

local function paint(b: any, color: string)
	b.SlantDark.ImageColor3 = tone(color, 1)
end

-- Shows a thing big on the right side of the inventory
function Live.show(id: string)
	local v = Screens.thing(id)
	local p = root("Inventory").Window.Show
	picked = id
	for _, b in root("Inventory").Window.Room.List:GetChildren() do
		if b:GetAttribute("Thing") then
			local on = b:GetAttribute("Thing") == id
			b.Body.ImageColor3 = if on
				then Color3.new(1, 1, 1)
				else tone(RARE[(Screens.thing(b:GetAttribute("Thing")) :: any).Rare], 1)
		end
	end
	p.Room:ClearAllChildren()
	for _, n in { "Rare", "Use", "Glow", "Red" } do
		p[n].Visible = v ~= nil
	end
	p.Title.Text = if v then v.Name else ""
	if not v then
		return
	end
	local color = RARE[v.Rare]
	p.Title.TextSize = math.min(46, 460 / #v.Name)
	p.Glow.ImageColor3 = tone(color, 1)
	Motion.pop(Screens.draw(p.Room, v, { 0, 0, 170, 170 }), 0, 0.6)
	Kit.fade(p.Rare.Back, { tone(color, 0.75), "0C0B10", "0C0B10" }, 35)
	Kit.vanish(p.Rare.Line2, { 0, 0.8 }, 0)
	p.Rare.Line2.ImageColor3 = tone(color, 1)
	p.Rare.Star.ImageColor3 = tone(color, 1)
	p.Rare.Now.Text, p.Rare.Now.TextColor3 = v.Rare, tone(color, 1.2)
	p.Rare.Text.Text = v.Text
	local on = wear[v.Group] == id
	local b = p.Use
	b.Face.Words.Text = if on
		then "UNEQUIP"
		elseif v.Has then "EQUIP"
		elseif v.Price then Kit.comma(v.Price) .. " GEMS"
		else "NOT FOR SALE"
	b.Face.Words.TextSize = math.min(38, 380 / #b.Face.Words.Text)
	local use = if on then "Red" elseif v.Has then "Green" elseif v.Price then "Magenta" else "Grey"
	paint(b, use)
	b.Face.Words.TextColor3 = tone(use, 1.05)
	p.Red.Checks.ImageColor3 = tone(use, 1)
end

local function squares()
	local w = root("Inventory").Window
	local list = w.Room.List
	for _, b in list:GetChildren() do
		if b:IsA("GuiObject") then
			b:Destroy()
		end
	end
	local words = string.lower(w.Search.Input.Text)
	local all = {}
	for _, v in Demo.Things do
		if v.Group == group and (words == "" or string.find(string.lower(v.Name), words, 1, true)) then
			table.insert(all, v)
		end
	end
	local function worth(v: any): number
		return (if wear[v.Group] == v.Id then 200 else 0)
			+ (if v.Has then 100 else 0)
			+ (table.find(Look.Order, v.Rare) or 0)
	end
	table.sort(all, function(a: any, b: any)
		if sorts[sorted] == "Rarity" and worth(a) ~= worth(b) then
			return worth(a) > worth(b)
		end
		return a.Name < b.Name
	end)
	for n, v in all do
		local b = Screens.square(list, v, 14 + (n - 1) % 5 * 106, 8 + (n - 1) // 5 * 106)
		b.On.Visible = wear[group] == v.Id
	end
	list.CanvasSize = UDim2.fromOffset(0, math.max(450, math.ceil(#all / 5) * 106 + 16))
	w.Room.Empty.Text = if #all == 0 then "Nothing with this name" else ""
	local first = all[1]
	Live.show(if first then first.Id else "")
end

-- Balls, Cards, Score FX, Emotes, Titles, Bubbles or Misc
function Live.group(name: string)
	group = name
	local w = root("Inventory").Window
	for _, v in Demo.Groups do
		w[v[1]].On.Visible = v[1] == name
	end
	squares()
end

local function use(b: any)
	local v = Screens.thing(picked)
	if not v then
		return
	end
	if not v.Has then
		if v.Price then
			Live.buy(b, v.Id, "G", v.Price)
		else
			no(b)
		end
		return
	end
	local id = if wear[v.Group] == v.Id then "" else v.Id
	if Live.on.Use then
		Live.on.Use(v.Group, id)
	end
	Live.wear(v.Group, id)
end

-- The player wears this thing now, "" is nothing
function Live.wear(what: string, id: string)
	wear[what] = id
	for _, b in root("Inventory").Window.Room.List:GetChildren() do
		if b:GetAttribute("Thing") then
			b.On.Visible = wear[group] == b:GetAttribute("Thing")
		end
	end
	Live.show(picked)
end

-- ---------------------------------------------------------------- shop

-- Scrolls to a part of the shop: Bundles, Limited, Passes, Gems, Coins or Codes
function Live.shelf(name: string)
	local list = root("Shop").Window.List
	local head = list:FindFirstChild("Head" .. name)
	if head then
		to(list, 0.45, { CanvasPosition = Vector2.new(0, head:GetAttribute("At")) }, Ease.Quint)
		Motion.bump(head, 1.2)
	end
end

local function offer(id: string): (string, number)
	for _, all in { Demo.Bundles, Demo.Limited } :: { any } do
		for _, v in all do
			if v.Id == id then
				return v.Money, v.Price
			end
		end
	end
	for _, v in Demo.Passes do
		if v.Id == id then
			return "R", v.Price
		end
	end
	local kind, n = string.match(id, "^(%a+)(%d+)$")
	local pack = kind and (Demo :: any)[kind] and (Demo :: any)[kind][tonumber(n)]
	if pack then
		return if kind == "Gems" then "R" else "G", pack[2]
	end
	return "R", 0
end

function Live.buy(b: any, id: string, money: string?, price: number?)
	local m, p = money, price
	if not m or not p then
		m, p = offer(id)
	end
	if m == "G" and you.Gems < (p :: number) then
		no(b)
		Live.say("NOT ENOUGH GEMS", "Red")
		if open and open.Name == "Shop" then
			Live.shelf("Gems")
		end
		return
	end
	if Live.on.Buy then
		Live.on.Buy(id)
		return
	end
	if m == "G" then
		Live.gems(you.Gems - (p :: number))
	end
	local l = Live :: any
	l.got(id)
end

local function shelfOf(id: string): any
	local list = root("Shop").Window.List
	return list:FindFirstChild(id)
end

-- The server sold it: shows it as bought, and lets coins and gems of a pack fly
function Live.got(id: string)
	sound("Won")
	local v = Screens.thing(id)
	if v then
		v.Has = true
		squares()
		Live.show(id)
		Live.say(string.upper(v.Name) .. " IS YOURS", "Green")
		return
	end
	local kind, n = string.match(id, "^(%a+)(%d+)$")
	local pack = kind and (Demo :: any)[kind] and (Demo :: any)[kind][tonumber(n)]
	local card = shelfOf(id)
	if pack then
		Live.say(`+{Kit.comma(pack[1])} {string.upper(kind :: string)}`, if kind == "Gems" then "Magenta" else "Gold")
		if Demo.Example then
			if kind == "Gems" then
				Live.gems(you.Gems + pack[1])
			else
				Live.coins(you.Coins + pack[1])
			end
		end
		if open and open.Name == "Shop" and card then
			Motion.fly(
				layer,
				card,
				root("Shop").Window.Purse,
				if kind == "Gems" then "OneGem" else "Coins",
				"FFFFFF",
				7,
				function() end
			)
		end
		return
	end
	if not card then
		return
	end
	for _, all in { Demo.Bundles, Demo.Limited } :: { any } do
		for _, bundle in all do
			for _, h in if bundle.Id == id then bundle.Has else {} do
				local t = Screens.thing(h[1])
				if t then
					t.Has = true
				end
			end
		end
	end
	card.Buy.Interactable = false
	card.Buy:SetAttribute("Press", nil)
	card.Buy.Face:ClearAllChildren()
	Kit.say(card.Buy.Face, "OWNED", card.Buy.Size.X.Offset / 2, card.Buy.Size.Y.Offset / 2, 26, nil, nil, nil, "Lean")
	Kit.fade(card.Buy.Slant, Look.Button.Grey)
	Motion.bump(card.Buy, 1.2)
	Live.say("IT IS YOURS", "Green")
end

-- ---------------------------------------------------------------- career

-- Home, Stats, Ranked or Profile
function Live.page(name: string)
	local w = root("Career").Window
	w.Home.Visible = name == "Home"
	for _, n in { "Stats", "Ranked", "Profile" } do
		w["Page" .. n].Visible = name == n
	end
	w.Title.Text = "CAREER"
	if open == holder.Career then
		Motion.cascade(parts(w), 0)
	end
end

local function card()
	local p = root("Career").Window.PageProfile
	local function words(what: string): string
		local v = Screens.thing(profile[what])
		return if v then v.Name else "None"
	end
	p.Titles.Now.Text, p.Cards.Now.Text, p.Number.Now.Text = words("Titles"), words("Cards"), "#" .. profile.Number
	p.Card.Number.Text = "#" .. profile.Number
	local t, c = Screens.thing(profile.Titles), Screens.thing(profile.Cards)
	p.Card.Plate.Title.Text = if t then t.Look[1] else ""
	if c then
		Kit.fade(p.Card.Back, { c.Look[1], c.Look[2] }, 65)
	end
end

local function turn(what: string, by: number)
	if what == "Number" then
		profile.Number = (profile.Number + by) % 100
	else
		local all = {}
		for _, v in Demo.Things do
			if v.Group == what and v.Has then
				table.insert(all, v.Id)
			end
		end
		local at = table.find(all, profile[what]) or 1
		profile[what] = all[(at - 1 + by) % #all + 1] or ""
	end
	card()
	Motion.bump(root("Career").Window.PageProfile[what].Now, 1.15)
end

-- ---------------------------------------------------------------- clan

local function clans()
	local a = root("Clan").Window.Find
	for _, b in a.List:GetChildren() do
		if b:IsA("GuiObject") then
			b:Destroy()
		end
	end
	for _, n in { "TOP", "OPEN" } do
		local on = filter == n
		a[n].Back.ImageColor3 = if on then tone("Orange", 1) else hex("2A1A0C")
		a[n].Face.Words.TextColor3 = if on then hex("FFFFFF") else tone("Orange", 1)
	end
	local words = string.lower(a.Search.Input.Text)
	local n = 0
	for place, c in Demo.Clans do
		local fits = words == "" or string.find(string.lower(c[1] :: string .. " " .. c[2] :: string), words, 1, true)
		if fits and (filter == "TOP" or c[4] == "OPEN") then
			Screens.clan(a.List, c, place, 2 + n * 68)
			n += 1
		end
	end
	a.List.CanvasSize = UDim2.fromOffset(0, math.max(466, n * 68 + 6))
	a.Empty.Text = if n == 0 then "No clan found" else ""
end

-- Shows one clan on the right side, nil shows what clans are
function Live.clan(tag: string?)
	local w = root("Clan").Window
	clan = nil
	for _, c in Demo.Clans do
		if c[2] == tag then
			clan = c
		end
	end
	local one = w.What.One
	one.Visible, w.What.About.Visible, w.Sticker.Visible = clan ~= nil, clan == nil, clan == nil
	if not clan then
		return
	end
	one.Room:ClearAllChildren()
	Motion.pop(Screens.sign(one.Room, clan, { 0, 0, 140, 140 }), 0, 0.6)
	one:FindFirstChild("Name").Text = clan[1]
	one:FindFirstChild("Name").TextSize = math.min(36, 560 / #clan[1])
	one.Tag.Text = `[{clan[2]}]`
	one.Members.Now.Text, one.Points.Now.Text, one.Door.Now.Text = clan[3] .. " / 24", Kit.comma(clan[5]), clan[4]
	local inside = Demo.Clan == clan[2]
	one.Join.Face.Words.Text = if inside then "LEAVE" elseif clan[4] == "OPEN" then "JOIN" else "CLOSED"
	Kit.fade(
		one.Join.Slant,
		(Look.Button :: any)[if inside then "Red" elseif clan[4] == "OPEN" then "Green" else "Grey"]
	)
end

local function join(b: any)
	local inside = Demo.Clan == clan[2]
	if not inside and clan[4] ~= "OPEN" then
		no(b)
		return
	end
	if Live.on.Join then
		Live.on.Join(clan[2])
		return
	end
	Demo.Clan = if inside then "" else clan[2]
	Live.clan(clan[2])
	Live.say(
		if inside then "YOU LEFT THE CLAN" else "WELCOME TO " .. string.upper(clan[1]),
		if inside then "Red" else "Green"
	)
end

-- ---------------------------------------------------------------- settings

local function set(id: string, value: any)
	for _, v in Demo.Settings do
		if v[1] == id then
			v[3] = value
		end
	end
	if Live.on.Setting then
		Live.on.Setting(id, value)
	end
end

-- What a setting is now: true, false or 0 to 1
function Live.setting(id: string): any
	for _, v in Demo.Settings do
		if v[1] == id and #v > 1 then
			return v[3]
		end
	end
	return nil
end

local function switch(b: any)
	local id = b:GetAttribute("Switch")
	local on = not Live.setting(id)
	set(id, on)
	local color = hex(if on then "7DFF2E" else "FF3A3A")
	to(b.Knob, 0.2, { Position = UDim2.fromOffset(if on then 85 else 29, 22), BackgroundColor3 = color }, Ease.Back)
	to(b.Back.UIStroke, 0.2, { Color = color })
	if id == "Hints" then
		Live.labels()
	end
end

local sliding: any = nil
local function slide(x: number)
	local s = sliding
	local part = math.clamp((x - s.AbsolutePosition.X) / math.max(s.AbsoluteSize.X, 1), 0, 1)
	s.Knob.Position = UDim2.new(part, 0, 0.5, 0)
	s.Bar.Full.Size = UDim2.fromScale(part, 1)
	set(s:GetAttribute("Slider"), math.round(part * 100) / 100)
end

-- ---------------------------------------------------------------- match

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- The points of both teams and the seconds that are left
function Live.score(atHome: number, away: number, left: number)
	local top = root("Match").Top
	for name, n in { Home = atHome, Away = away } :: { [string]: number } do
		if (match :: any)[name] ~= n then
			Motion.bump(top.Score[name], 1.5)
		end
		(match :: any)[name] = n
		top.Score[name].Text = tostring(n)
	end
	match.Left = left
	top.Clock.Text = clock(left)
	top.Clock.TextColor3 = if left <= 10 then tone("Red", 1.2) else Color3.new(1, 1, 1)
	if left <= 10 and left > 0 then
		sound("Tick")
		Motion.bump(top.Clock, 1.25)
	end
end

-- Big words over the match, like SPIKE!, and who it was. color: a name of Look.Neon
local calling = 0
function Live.call(text: string, who: string?, color: string?)
	if open or busy then
		return
	end
	calling += 1
	local me = calling
	local c = root("Match").Call
	c.Text.Text, c.Who.Now.Text = text, who or ""
	c.Who.Visible = who ~= nil
	c.Text.TextSize = math.min(100, 1150 / #text)
	c.Band.ImageColor3 = tone(color or "Magenta", 1)
	c.Rotation = -4
	c.Visible = true
	sound("Score")
	Motion.slam(c.Text)
	for i, name in { "Band", "Ink" } do
		local band = c[name]
		local at = rest(band)
		band.Position = at - UDim2.fromOffset(700, 0)
		to(band, 0.26, { Position = at }, Ease.Quint, Way.Out, (i - 1) * 0.04)
	end
	Motion.pop(c.Who, 0.14, 0.4)
	task.delay(1.5, function()
		if me == calling then
			for _, name in { "Band", "Ink" } do
				to(c[name], 0.2, { Position = rest(c[name]) + UDim2.fromOffset(900, 0) }, Ease.Quad, Way.In)
			end
			to(Motion.scale(c.Text), 0.16, { Scale = 0.01 }, Ease.Back, Way.In).Completed:Once(function()
				if me == calling then
					c.Visible = false
				end
			end)
		end
	end)
end

-- How full the ability is, 0 to 1. Full makes it shine.
function Live.charge(part: number)
	local p = root("Match").Low.Power
	to(p.Fill, 0.3, { Size = UDim2.fromOffset(220 * math.clamp(part, 0, 1), 28) })
	p.Face.Part.Text = if part >= 1 then "READY" else math.floor(part * 100) .. "%"
	if part >= 1 and not p:GetAttribute("Full") then
		Motion.flash(p)
		Motion.bump(p, 1.1)
	end
	p:SetAttribute("Full", part >= 1 or nil)
end

-- true: the player has the ball, or is in the air. The three cards change to the other moves.
function Live.ball(has: boolean)
	if mine == has then
		return
	end
	mine = has
	moves()
	for i = 1, 3 do
		Motion.pop(root("Match").Low["Move" .. i].Face, (i - 1) * 0.04, 0.6)
	end
end

-- Move n (1 to 3) can't be used for some seconds. 0 ends it at once.
local waits: { [number]: number } = {}
function Live.wait(n: number, seconds: number)
	local w = root("Match").Low["Move" .. n].Wait
	waits[n] = (waits[n] or 0) + 1
	local me = waits[n]
	w.Visible = seconds > 0
	if seconds <= 0 then
		return
	end
	w.Shade.Size = UDim2.fromScale(1, 1)
	to(w.Shade, seconds, { Size = UDim2.fromScale(1, 0) }, Ease.Linear)
	task.spawn(function()
		for left = seconds, 0, -0.1 do
			if me ~= waits[n] then
				return
			end
			w.Left.Text = if left >= 1 then tostring(math.ceil(left)) else string.format("%.1f", math.max(left, 0))
			task.wait(0.1)
		end
		if me == waits[n] then
			w.Visible = false
			Motion.bump(root("Match").Low["Move" .. n].Face, 1.12)
		end
	end)
end

-- Buttons of the match. Your game calls this for keys too, so the button moves with the key.
function Live.act(id: string, down: boolean)
	local r = root("Match")
	local b: any = if id == "Power" then r.Low.Power elseif id == "Aim" then r.Corner.Aim else nil
	local n = tonumber(id)
	local all = if mine then Screens.sport().Mine else Screens.sport().Free
	for i, m in all do
		if m.Id == id or i == n then
			b, n, id = r.Low["Move" .. i], i, m.Id
		end
	end
	if not b then
		return
	end
	to(
		Motion.scale(b),
		if down then 0.05 else 0.2,
		{ Scale = if down then 0.92 else 1 },
		if down then Ease.Quad else Ease.Back
	)
	if Live.on.Act then
		Live.on.Act(id, down)
	elseif down and Demo.Example then
		if id == "Power" then
			if b:GetAttribute("Full") then
				Live.charge(0)
				Live.call(string.upper(using.Abilities) .. "!", nil, "Purple")
			else
				no(b)
			end
		elseif id == "Aim" then
			b:SetAttribute("On", not b:GetAttribute("On"))
			b.Face.Picture.ImageColor3 = tone(if b:GetAttribute("On") then "Green" else "Blue", 1)
		elseif n and not b.Wait.Visible then
			Live.wait(n, all[n].Wait)
		end
	end
end

-- Closes whatever is open, at once
local function empty()
	if open then
		open.Enabled = false
		open = nil
	end
	deep(false)
	if note then
		note:Destroy()
		note = nil
	end
end

-- When the server calls, everything that still moves gets to its end first
local function turnover(half: () -> (), after: (() -> ())?)
	task.spawn(function()
		while busy or rolling do
			task.wait()
		end
		change(half, after)
	end)
end

local function sides(name: string) -- puts all sides of a screen where they belong
	for _, s in root(name):GetChildren() do
		if home[s] then
			s.Position = home[s]
		end
	end
end

-- The match starts
function Live.play()
	turnover(function()
		empty()
		playing = true
		holder.Lobby.Enabled, holder.Match.Enabled = false, true
		sides("Match")
		moves()
	end, function()
		if Demo.Example then
			Live.call("GAME ON!", "First to " .. Demo.Match.Goal, "Cyan")
		end
	end)
end

function Live.lobby()
	turnover(function()
		empty()
		playing = false
		holder.Match.Enabled, holder.Lobby.Enabled = false, true
		sides("Lobby")
		Motion.cascade(parts(holder.Lobby), 0.1)
	end)
end

-- The end of a match. data: like Demo.Mvp
function Live.mvp(data: any?)
	local d = data or Demo.Mvp
	turnover(function()
		empty()
		holder.Match.Enabled = false
		local g = holder.Mvp
		local r = g.Root
		r.Top.Line.Text, r.Low.Who.Text, r.Low.Stat.Text = d.Line, "MVP: " .. d.Name, d.Stat
		r.Top.Line.TextSize = math.min(62, 1900 / #d.Line)
		r.Low.Pay.Coins.Text, r.Low.Pay.Exp.Text = "+0", "+0"
		open = g
		g.Enabled = true
		local up, down = rest(r.Up), rest(r.Down)
		r.Up.Position, r.Down.Position = up - UDim2.fromOffset(0, 140), down + UDim2.fromOffset(0, 140)
		to(r.Up, 0.5, { Position = up }, Ease.Quint)
		to(r.Down, 0.5, { Position = down }, Ease.Quint)
		Motion.pop(r.Top.Line, 0.35, 0.3)
		Motion.slam(r.Low.Logo, 0.6)
		Motion.pop(r.Low.Who, 0.9, 0.3)
		Motion.pop(r.Low.Stat, 1.05, 0.3)
		Motion.pop(r.Low.Pay, 1.2, 0.3)
		Motion.pop(r.Low.Next, 1.35, 0.3)
	end, function()
		task.wait(1.2)
		sound("Won")
		local pay = holder.Mvp.Root.Low.Pay
		local function plus(n: number): string
			return "+" .. Kit.comma(n)
		end
		Motion.count(pay.Coins, d.Coins, plus)
		Motion.count(pay.Exp, d.Exp, plus)
		if Demo.Example then
			Live.coins(you.Coins + d.Coins)
		end
	end)
end

-- Hints for keys only show with a keyboard. On a phone the moves go to the right thumb, next to the jump button.
function Live.labels()
	local keys = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local r = root("Match")
	for _, i in r:GetDescendants() do
		if i:GetAttribute("Hint") then
			i.Visible = keys and Live.setting("Hints") ~= false
		end
	end
	local at = if touch then UDim2.new(1, -1861 + 440, 1, -1048 - 20) else UDim2.new(0.5, -0.5 * 1861, 1, -1048)
	rest(r.Low)
	home[r.Low] = at
	r.Low.Position = at
	r.Corner.Visible = not touch
end

-- The rest of the buttons, those that have no screen here
function Live.go(name: string)
	if Live.on.Go then
		Live.on.Go(name)
	elseif not Demo.Example then
		Live.say("NOT OPEN YET", "Gold")
	elseif name == "Rewards" then
		if you.Rewards > 0 then
			Live.rewards(you.Rewards - 1)
			Live.coins(you.Coins + 500)
			Live.say("+500 COINS", "Gold")
		end
	elseif name == "Refresh" then
		tasks()
	elseif name == "BuyLucky" then
		Live.spins("Lucky", count.Lucky + 1)
		Live.say("+1 LUCKY SPIN", "Purple")
	else
		Live.say(string.upper(name) .. ": YOUR OWN SCREEN OPENS HERE", "Cyan")
	end
end

-- ---------------------------------------------------------------- clicks

local does: { [string]: (any) -> () } = {
	Lock = function()
		local kind = open.Name
		lock(kind, not locked[kind])
		if Live.on.Lock then
			Live.on.Lock(kind, locked[kind])
		end
	end,
	Info = function()
		each(open.Name, "Info")
	end,
	Lucky = function(b)
		spin(b, true)
	end,
	Spin = function(b)
		spin(b, false)
	end,
	BuyLucky = function()
		Live.go("BuyLucky")
	end,
	Sort = function(b)
		sorted = sorted % #sorts + 1
		b.Face.Now.Text = "Sort: " .. sorts[sorted]
		squares()
	end,
	Find = function()
		root("Inventory").Window.Search.Input:CaptureFocus()
	end,
	Use = use,
	Redeem = function(b)
		local input = root("Shop").Window.List.Codes.Code.Input
		if input.Text == "" then
			no(b)
		elseif Live.on.Redeem then
			Live.on.Redeem(input.Text)
		else
			Live.say("THIS CODE DOESN'T WORK", "Red")
		end
		input.Text = ""
	end,
	Save = function()
		Live.wear("Titles", profile.Titles)
		Live.wear("Cards", profile.Cards)
		if Live.on.Save then
			Live.on.Save(profile)
		end
		Live.say("SAVED", "Green")
	end,
	Create = function(b)
		if you.Level < Demo.ClanLevel then
			no(b)
			Live.say("FROM LEVEL " .. Demo.ClanLevel, "Red")
		elseif Live.on.Create then
			Live.on.Create()
		else
			Live.go("Create")
		end
	end,
	Join = join,
	Continue = function()
		if Live.on.Continue then
			Live.on.Continue()
		else
			Live.lobby()
		end
	end,
}

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Do") then
		does[get("Do")](b)
	elseif get("Close") then
		Live.close()
	elseif get("Open") then
		local at = string.split(get("Open"), "/")
		Live.open(at[1], at[2])
	elseif get("Go") then
		Live.go(get("Go"))
	elseif get("Sport") then
		if Live.on.Sport then
			Live.on.Sport(get("Sport"))
		else
			Live.sport(get("Sport"))
		end
	elseif get("Mode") then
		local chosen = Live.on.Mode
		for _, m in Demo.Modes :: { any } do
			if m.Id == get("Mode") then
				if m.Level and you.Level < m.Level then
					no(b)
				elseif chosen then
					chosen(m.Id)
				else
					match.Home, match.Away, match.Left = 0, 0, Demo.Match.Left
					Live.play()
				end
			end
		end
	elseif get("Power") then
		local kind, name = open.Name, get("Power")
		if find(kind, name).Has and not (Live.on.Equip and using[kind] == name) then
			if Live.on.Equip then
				Live.on.Equip(kind, name)
			end
			Live.equip(kind, name)
		else
			Live.power(kind, name)
		end
	elseif get("Odds") then
		lucky = get("Odds") == "Lucky"
		root(open.Name).Right.Each.Visible = false
		odds(open.Name)
	elseif get("Rare") then
		each(open.Name, get("Rare"))
	elseif get("Group") then
		Live.group(get("Group"))
	elseif get("Thing") then
		Live.show(get("Thing"))
	elseif get("Shelf") then
		Live.shelf(get("Shelf"))
	elseif get("Buy") then
		Live.buy(b, get("Buy"))
	elseif get("Gift") then
		if Live.on.Gift then
			Live.on.Gift(get("Gift"))
		else
			Live.say("CHOOSE A FRIEND HERE", "Orange")
		end
	elseif get("Page") then
		Live.page(get("Page"))
	elseif get("Turn") then
		turn(get("Turn"), get("By"))
	elseif get("Clan") then
		Live.clan(get("Clan"))
	elseif get("Filter") then
		filter = get("Filter")
		clans()
	elseif get("Door") then
		if get("Door") == "Invites" then
			if you.Level < Demo.ClanLevel then
				no(b)
			else
				Live.say("NO INVITES RIGHT NOW", "Orange")
			end
		else
			Live.clan(nil)
		end
	elseif get("Switch") then
		sound("Click")
		switch(b)
	end
end

-- Makes one thing work. Called for everything on the screens, also for things added later.
local function wire(i: any)
	local g = i:FindFirstAncestorWhichIsA("ScreenGui")
	if not g then
		return
	end
	if i:GetAttribute("Slice") and g:GetAttribute("Wide") then
		plates[g] = plates[g] or {}
		table.insert(plates[g], i)
		corner(g, i)
		i.Destroying:Once(function()
			local at = plates[g] and table.find(plates[g], i)
			if at then
				table.remove(plates[g], at)
			end
		end)
	end
	for name, make in Motion.Loops do
		local how = i:GetAttribute(name)
		if how and not Motion.calm() then
			local all = make(i, how)
			loops[g] = loops[g] or {}
			for _, t in all do
				table.insert(loops[g], t)
				if g.Enabled then
					t:Play()
				end
			end
			i.Destroying:Once(function()
				for _, t in all do
					local at = loops[g] and table.find(loops[g], t)
					if at then
						table.remove(loops[g], at)
					end
					t:Destroy()
				end
			end)
		end
	end
	if not i:IsA("TextButton") or i:GetAttribute("Wired") then
		return
	end
	i:SetAttribute("Wired", true)
	if i:GetAttribute("Press") then
		local scale = Motion.scale(i)
		local face = i:FindFirstChild("Face")
		local over = false
		local leave: () -> ()
		local function enter()
			over, hovered = true, leave
			sound("Hover")
			to(scale, 0.12, { Scale = 1.05 }, Ease.Back)
			local picture = face and face:FindFirstChild("Picture")
			if picture and not picture:GetAttribute("Bob") then
				Motion.bump(picture, 1.16)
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
		i.MouseButton1Down:Connect(function()
			to(scale, 0.05, { Scale = 0.94 })
			if face then
				face.Position = UDim2.fromOffset(0, 3)
			end
		end)
		local function up()
			to(scale, 0.2, { Scale = if over then 1.05 else 1 }, Ease.Back)
			if face then
				face.Position = UDim2.new()
			end
		end
		i.MouseButton1Up:Connect(up)
		i.MouseLeave:Connect(up)
	end
	if i:GetAttribute("Slider") then
		i.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				sliding = i
				slide(input.Position.X)
			end
		end)
		return
	end
	local id = i:GetAttribute("Act")
	if id then -- in a match it counts how long a button is held
		local down = false
		local function hold(on: boolean)
			if down ~= on then
				down = on
				Live.act(id, on)
			end
		end
		i.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				hold(true)
			end
		end)
		i.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				hold(false)
			end
		end)
	end
	i.Activated:Connect(function()
		if busy or rolling then
			return
		end
		if i:GetAttribute("Press") then
			sound("Click")
			Motion.flash(i)
		end
		act(i)
	end)
end

-- The clocks of the example. In your game the server knows the time: call Live.score and Live.ends instead.
local function long(n: number): string
	local days, hours = n // 86400, n % 86400 // 3600
	return if days > 0 then `{days}d {hours}h` else string.format("%02d:%02d:%02d", hours, n % 3600 // 60, n % 60)
end

-- Seconds until the bundles of the season are gone, one after the other
function Live.ends(news: number, bundles: { number }?)
	root("Lobby").Right.News.Face.Ends.Now.Text = long(news)
	for i, v in Demo.Limited do
		local small = shelfOf(v.Id).Small
		local left = if bundles then bundles[i] else nil
		if left then
			small.Text = long(math.max(left, 0))
		end
	end
end

local function clocks()
	local gone, n = 0, 0
	while holder.Parent do
		local left = {}
		for _, v in Demo.Limited do
			table.insert(left, v.Ends - gone)
		end
		Live.ends(math.max(Demo.News.Ends - gone, 0), left)
		task.wait(1)
		gone += 1
		if not playing or open or busy then
			continue
		end
		n += 1
		local a, b = match.Home, match.Away
		if n % 7 == 0 then
			local ours = n % 21 ~= 0
			a, b = a + (if ours then 1 else 0), b + (if ours then 0 else 1)
			local calls = Screens.sport().Calls
			Live.call(
				calls[n // 7 % #calls + 1],
				if ours then Demo.Player.Name else "The other team",
				if ours then "Magenta" else "Cyan"
			)
		end
		Live.score(a, b, math.max(match.Left - 1, 0))
		Live.charge(math.min((n % 20) / 14, 1))
		Live.ball(n % 14 >= 7)
		if a >= Demo.Match.Goal or b >= Demo.Match.Goal or match.Left <= 0 then
			task.wait(1.4)
			Live.mvp({
				Line = `{if a >= b then "Home" else "Away"} team wins {math.max(a, b)}-{math.min(a, b)}!`,
				Name = Demo.Mvp.Name,
				Stat = Demo.Mvp.Stat,
				Coins = Demo.Mvp.Coins,
				Exp = Demo.Mvp.Exp,
			})
		end
	end
end

local function add(g: any)
	for _, i in g:GetDescendants() do
		wire(i)
	end
	g.DescendantAdded:Connect(function(i)
		task.defer(wire, i)
	end)
	g:GetPropertyChangedSignal("Enabled"):Connect(function()
		wake(g)
	end)
	local dim = g.Root:FindFirstChild("Dim")
	if dim then
		dim.Activated:Connect(Live.close) -- a click beside the window
	end
end

-- What the server knows about the player, right after joining. Leave out what you don't have.
export type Save = {
	Coins: number?,
	Gems: number?,
	Level: number?,
	Part: number?, -- of the next level, 0 to 1
	Rewards: number?,
	Points: number?, -- in ranked matches
	Number: number?,
	Sport: string?,
	Spins: { Abilities: number, Styles: number, Lucky: number }?,
	Pity: { Abilities: number, Styles: number, AbilitiesLucky: number, StylesLucky: number }?,
	Abilities: { string }?, -- the names of what the player owns
	Styles: { string }?, -- "1" to "6", like in Demo.Styles
	Using: { Abilities: string, Styles: string }?,
	Things: { string }?, -- the Ids of what the player owns
	Wear: { [string]: string }?,
	Stats: { [string]: string }?, -- like { Spikes = "418" }
	Record: { [string]: string }?, -- like { Wins = "12" }
	Tasks: { { any } }?, -- like the Tasks of a sport
	Clan: string?,
	Settings: { [string]: any }?,
}

local function fill() -- everything that is not written into the screens
	Live.labels()
	Live.sport(Demo.Sport)
	for _, kind in { "Abilities", "Styles" } do
		Live.equip(kind, using[kind])
		Live.spins(kind, count[kind])
		Live.pity(kind, pity[kind], pity[kind .. "Lucky"])
		odds(kind)
		lock(kind, locked[kind])
	end
	Live.group(group)
	Live.charge(Demo.Match.Power)
	Live.score(match.Home, match.Away, match.Left)
	card()
	clans()
	Live.clan(nil)
	root("Inventory").Window.Search.Input:GetPropertyChangedSignal("Text"):Connect(squares)
	root("Clan").Window.Find.Search.Input:GetPropertyChangedSignal("Text"):Connect(clans)
end

local started = false
-- Waits until the screens stand. Call it before anything else from your own script.
function Live.ready()
	while not started do
		task.wait()
	end
end

function Live.load(save: Save)
	Live.ready()
	local s = save :: any
	for _, name in { "Coins", "Gems", "Level", "Part", "Rewards", "Points", "Number" } do
		(you :: any)[name] = s[name] or (you :: any)[name]
	end
	you.UserId = Players.LocalPlayer.UserId
	you.Name = Players.LocalPlayer.DisplayName
	for _, kind in { "Abilities", "Styles" } do
		for i, p in Screens.powers(kind) do
			if s[kind] then
				p.Has = i == 1 or table.find(s[kind], p.Name) ~= nil
			end
		end
	end
	for _, v in Demo.Things do
		if s.Things then
			v.Has = table.find(s.Things, v.Id) ~= nil
		end
	end
	for into, from in
		{ [using] = s.Using or {}, [shown] = s.Using or {}, [count] = s.Spins or {}, [pity] = s.Pity or {} } :: any
	do
		for k, v in from do
			into[k] = v
		end
	end
	wear = s.Wear or wear
	profile = { Titles = wear.Titles or "", Cards = wear.Cards or "", Number = you.Number }
	Demo.Clan = s.Clan or Demo.Clan
	Demo.Sport = s.Sport or Demo.Sport
	local sport = Screens.sport()
	sport.Tasks = s.Tasks or sport.Tasks
	for _, line in sport.Stats do
		line[2] = s.Stats and s.Stats[line[1]] or line[2]
	end
	for _, line in Demo.Record do
		line[2] = s.Record and s.Record[line[1]] or line[2]
	end
	for _, v in Demo.Settings do
		if s.Settings and s.Settings[v[1]] ~= nil and #v > 1 then
			v[3] = s.Settings[v[1]]
		end
	end
	if open then
		empty()
		hud(true)
	end
	-- new screens with the new numbers
	for _, name in Screens.Order do
		local old = holder:FindFirstChild(name)
		local g = (Screens :: any)[name]()
		g.Enabled = old.Enabled
		old:Destroy()
		loops[old], plates[old] = nil, nil
		g.Parent = holder
		add(g)
	end
	Live.fit()
	fill()
end

function Live.start(where: Instance)
	holder = where
	layer = Kit.new(
		"ScreenGui",
		{ Name = "Flying", DisplayOrder = 100, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None },
		where
	)
	blur = Kit.new("BlurEffect", { Name = "NeonArenaBlur", Size = 0 }, Lighting)
	Live.fit()
	for _, g in where:GetChildren() do
		if g:IsA("ScreenGui") and g:FindFirstChild("Root") then
			add(g)
		end
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(Live.fit)
	end
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(Live.fit)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		Live.labels()
		moves()
	end)
	fill()
	started = true
	Motion.cascade(parts(holder.Lobby), 0.2)
	if Demo.Example then
		task.spawn(clocks)
	else
		-- a real game: what has no function yet says so, it never pretends to give something
		for _, name in { "Mode", "Spin", "Buy", "Gift", "Redeem", "Join" } do
			local on = Live.on :: any
			on[name] = on[name] or function()
				Live.say("NOT OPEN YET", "Gold")
			end
		end
	end
	task.spawn(function()
		local ok, policy = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(Players.LocalPlayer)
		end)
		if ok and policy and policy.ArePaidRandomItemsRestricted then
			Live.paid(false)
		end
	end)
	-- a prompt in the world with the attribute Open = "Shop" opens that screen
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local name = prompt:GetAttribute("Open") :: any
		if name then
			Live.open(name)
		end
	end)
	local function key(input: InputObject, down: boolean)
		if down and input.KeyCode == Enum.KeyCode.ButtonB then
			Live.close()
		elseif playing and not open and not Live.on.Act then
			local name = string.upper(input.KeyCode.Name)
			if name == Demo.Match.PowerKey then
				Live.act("Power", down)
			end
			for _, m in if mine then Screens.sport().Mine else Screens.sport().Free do
				if
					name == m.Key
					or (m.Key == "CTRL" and name == "LEFTCONTROL")
					or (m.Key == "SHIFT" and name == "LEFTSHIFT")
				then
					Live.act(m.Id, down)
				end
			end
		end
	end
	UserInputService.InputBegan:Connect(function(input, used)
		if not used then
			key(input, true)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			sliding
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			slide(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			sliding = nil
		end
		key(input, false)
	end)
end

return Live
