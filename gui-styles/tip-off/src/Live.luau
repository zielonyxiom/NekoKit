--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives stars, spins or things for real: your server decides, then you call the functions below.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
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
	Go = nil :: ((string) -> ())?, -- buttons without a screen here: Invite, Watch
	Start = nil :: (() -> ())?, -- the title screen was clicked
	Spin = nil :: ((string, boolean, number) -> ())?, -- Styles or Auras, lucky, how many. Then call Live.spun
	Pick = nil :: ((string, string) -> ())?, -- the free pick after enough spins. Then call Live.spun
	Equip = nil :: ((string, string) -> ())?, -- Styles or Auras, name
	BuyPower = nil :: ((string, string, string) -> ())?, -- Styles or Auras, name, "Stars" or "Robux"
	Buy = nil :: ((string) -> ())?, -- the Id of a good. Then call Live.got(id)
	Gift = nil :: ((string) -> ())?,
	Try = nil :: ((string) -> ())?,
	Wear = nil :: ((string, string) -> ())?, -- Balls, Trails or Jerseys, and the Id, "" is nothing
	Wheel = nil :: ((number, string) -> ())?, -- place on the emote wheel, and the Id
	Join = nil :: ((string, number) -> ())?, -- Home or Away, place. Then call Live.place
	Leave = nil :: (() -> ())?,
	Redeem = nil :: ((string) -> ())?, -- a code. Then call Live.say
	-- a button of the match goes down or up: the Id of Demo.Match.Actions. Keys and gamepad are read by your game.
	Act = nil :: ((string, boolean) -> ())?,
	Vote = nil :: ((number) -> ())?, -- which of the three next matches. Then call Live.votes
}

local holder: any
local layer: any -- on top of everything: messages, things that fly, the bands between two screens
local blur: any
local open: any = nil -- the window or big screen that is open
local above: any = nil -- a small window over a big screen
local playing = false -- true while the match is shown
local busy = false -- the bands run over the screen
local loops: { [any]: { Tween } } = {}
local plates: { [any]: { any } } = {} -- the stretched plates of each screen
local home: { [any]: UDim2 } = {} -- never a weak table: it forgets things that are still on the screen
local hovered: (() -> ())? = nil
local stars = Demo.Player.Stars
local count = table.clone(Demo.Spins) :: any
local pity = { Styles = Demo.Pity.Styles, Auras = Demo.Pity.Auras } :: any
local using = table.clone(Demo.Using) :: any
local shown = table.clone(Demo.Using) :: any -- which style and aura is looked at
local skip = false
local rolling = false
local wear = table.clone(Demo.Wear) :: any
local wheel = table.clone(Demo.Wheel)
local page = 1 -- of the emote wheel
local emote = "" -- picked in the locker, waits for a place on the wheel
local group = "Emotes" -- of the locker
local item = Demo.Shop.Big -- the good in the preview of the shop
local match = { Home = Demo.Match.Home, Away = Demo.Match.Away, Left = Demo.Match.Left }
local to, comma = Motion.to, Kit.comma
local T = Look.Text
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection
local hex = Color3.fromHex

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
	local wide = math.max(#text * 20 + 90, 320)
	local n = Kit.hit(layer, "Note", { 0, 0, wide, 92 }, { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 60 })
	note = n
	Kit.new("UIScale", { Scale = s }, n)
	Kit.panel(n, "Body", { 0, 0, wide, 92 }, nil, "Mid")
	Kit.say(n, text, wide / 2, 45, 38, color or T.Gold)
	n.Position = UDim2.new(0.5, 0, 0, -100 * s)
	to(n, 0.3, { Position = UDim2.new(0.5, 0, 0, 226 * s) }, Ease.Back)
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
local function fit()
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
		for _, i in r:GetDescendants() do
			local shape, down = i:GetAttribute("Whole"), i:GetAttribute("Down")
			if shape then -- it covers the screen and keeps its shape
				local high = math.max(v.Y / s, v.X / s / shape)
				i.Size = UDim2.fromOffset(high * shape, high)
			elseif down then
				local high = math.min(v.Y / s - i.Position.Y.Offset - down, i.CanvasSize.Y.Offset)
				i.Size = UDim2.fromOffset(i.Size.X.Offset, high)
			end
		end
	end
end

-- ---------------------------------------------------------------- numbers

function Live.stars(amount: number)
	stars = amount
	for _, label in
		{
			root("Lobby").Top.Money.Well.Now,
			root("Shop").Window.Money.Well.Now,
			root("Styles").Under.Money.Well.Now,
			root("Auras").Under.Money.Well.Now,
		}
	do
		Motion.count(label, amount, comma)
	end
end

-- part: how much of the level is done, 0 to 1
function Live.level(level: number, part: number)
	local w = root("Lobby").Top.Level.Well
	w.Now.Text = "LEVEL " .. level
	to(w.Bar.Full, 0.4, { Size = UDim2.fromScale(part, 1) })
	Motion.bump(w.Now, 1.2)
end

local function pay(b: any, price: number): boolean
	if stars < price then
		no(b)
		Live.say("NOT ENOUGH STARS. PLAY A MATCH!", T.Red)
		return false
	end
	Live.stars(stars - price)
	return true
end

-- kind: Styles, Auras or Lucky
function Live.spins(kind: string, amount: number)
	count[kind] = amount
	local function words(n: number, what: string): string
		return `{n} {what}{if n == 1 then "" else "S"}`
	end
	for _, name in { "Styles", "Auras" } do
		local low = root(name).Low
		low.Spins.Text = words(count[name], "SPIN")
		if Demo.Odds.Lucky then
			low.LuckySpins.Text = words(count.Lucky, "LUCKY SPIN")
		end
		local dot = root("Lobby").Low[name]:FindFirstChild("Dot")
		if dot then
			dot.Visible = count[name] > 0
		end
	end
end

-- How many spins since the last free pick
function Live.pity(kind: string, done: number)
	pity[kind] = done
	local p = root(kind).Right.Pity
	p.Bar.Now.Text = `{math.min(done, Demo.Pity.Goal)}/{Demo.Pity.Goal}`
	to(p.Bar.Full, 0.4, { Size = UDim2.fromScale(math.min(done / Demo.Pity.Goal, 1), 1) }, Ease.Quint)
	Live.power(kind, shown[kind])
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
			Low = Vector2.new(0, 460),
			Touch = Vector2.new(0, 520),
			Right = Vector2.new(480, 0),
			Left = Vector2.new(-460, 0),
			Corner = Vector2.new(0, -140),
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
		if open ~= g and above ~= g then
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
	if above then
		local g = above
		above = nil
		sound("Close")
		shut(g)
		return
	end
	local g = open
	if not g then
		return
	end
	if g:GetAttribute("Cover") then
		change(function()
			g.Enabled = false
			open = nil
			deep(false)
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

-- name: a screen of Screens.Order. what: a page of it, for example Live.open("Shop", "Balls")
function Live.open(name: string, what: string?)
	local g = holder:FindFirstChild(name) :: any
	if busy or rolling or not g or (g == open and not what) then
		return
	end
	if note then
		note:Destroy()
		note = nil
	end
	if hovered then
		hovered() -- the window covers the button, so it never hears that the mouse left
	end
	if name == "Earn" and open then
		above = g
		sound("Open")
		rise(g)
		return
	end
	if above then
		above.Enabled = false
		above = nil
	end
	if name == "Shop" and what then
		Live.shelf(what)
	elseif name == "Locker" then
		Live.group(what or group)
	end
	if g == open then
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
			if g.Root:FindFirstChild("Mid") and g.Root.Mid:FindFirstChild("You") then
				task.spawn(Live.body, g.Root.Mid.You)
			end
			focus(g)
		end)
		return
	end
	if old then
		old.Enabled = false
	end
	open = g
	sound("Open")
	deep(true)
	hud(false)
	rise(g)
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
function Live.power(kind: string, name: string)
	shown[kind] = name
	local r, p = root(kind), Screens.power(kind, name)
	local color = hex(p.Color)
	local title = r.Top.Title
	title.Text = string.upper(p.Name)
	title.UIGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	r.Top.Rare.Text, r.Top.Rare.TextColor3 = string.upper(p.Rare), hex((Look.Rare :: any)[p.Rare])
	r.Top.Text.Text = p.Text
	to(r.Mid.Light, 0.3, { ImageColor3 = color })
	to(r.Mid.Glow, 0.3, { ImageColor3 = color })
	for _, s in r.Mid.Sparks:GetChildren() do
		s.ImageColor3 = color
	end
	for _, t in r.Left.List:GetChildren() do
		local id = t:GetAttribute("Power")
		if id then
			t.Locked.Visible = not Screens.power(kind, id).Has
			t.Using.Visible = id == using[kind]
		end
	end
	local free = pity[kind] >= Demo.Pity.Goal
	local low = r.Low
	low.Spin.Face.Words.Text = if free and not p.Has then "PICK THIS ONE" else "SPIN"
	low.Buy.Visible = not p.Has and p.Stars ~= nil
	if low.Buy.Visible then
		low.Buy.Stars.Face.Row.Words.Text = comma(p.Stars or 0)
		low.Buy.Robux.Face.Words.Text = "\u{E002} " .. comma(p.Robux or 0)
	end
	low.Equip.Visible = p.Has == true and name ~= using[kind]
end

-- Another style or aura is in use now
function Live.equip(kind: string, name: string)
	using[kind] = name
	Live.power(kind, name)
	local badge = root("Stats").Window.You[kind]
	local p = Screens.power(kind, name)
	Images.set(badge.Face.Picture, name)
	badge.Face.Words.Text = string.upper(name)
	badge.Line.ImageColor3 = hex(p.Color)
	badge.Glow.Soft.ImageColor3 = hex(p.Color)
	badge.Body.UIGradient.Color = ColorSequence.new(Kit.tone(p.Color, 0.5), hex(Look.Tile.Low))
	if Live.on.Equip then
		Live.on.Equip(kind, name)
	end
end

-- You own this style or aura now
function Live.learn(kind: string, name: string)
	Screens.power(kind, name).Has = true
	Live.power(kind, name)
end

local function chance(kind: string, lucky: boolean): Demo.Power
	local odds = if lucky and Demo.Odds.Lucky then Demo.Odds.Lucky else Demo.Odds.Normal
	local luck, rare = math.random() * 100, ""
	for _, name in Demo.Odds.Order do
		luck -= odds[name]
		if luck <= 0 and odds[name] > 0 then
			rare = name
			break
		end
	end
	local fit = {}
	for _, p in Screens.powers(kind) do
		if p.Rare == rare then
			table.insert(fit, p)
		end
	end
	return if #fit > 0 then fit[math.random(#fit)] else Screens.powers(kind)[2]
end

local function result(kind: string, name: string)
	local card = root(kind).Won.Card
	local p = Screens.power(kind, name)
	local color = hex(p.Color)
	card.Title.Text = string.upper(name)
	card.Title.UIGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	card.Rare.Text, card.Rare.TextColor3 = string.upper(p.Rare), hex((Look.Rare :: any)[p.Rare])
	for _, i in { card.Light, card.Glow } do
		i.ImageColor3 = color
		to(i, 0.3, { ImageTransparency = 0.15 })
	end
	card.Title.Visible, card.Rare.Visible, card.Next.Visible = true, true, true
	Motion.slam(card.Title)
	Motion.pop(card.Rare, 0.2)
	Motion.pop(card.Next, 0.5)
	sound("Won")
end

local function tile(card: any, kind: string, name: string, x: number, y: number, size: number): any
	local p = Screens.power(kind, name)
	local t = Kit.tile(card, "Tile", { x - size / 2, y - size / 2, size, size }, p.Color, p.Name, string.upper(p.Name))
	t:SetAttribute("Press", nil)
	t.Interactable = false
	return t
end

-- The server says what came out of the spins. The best one is shown big.
function Live.spun(kind: string, names: { string })
	local r = root(kind)
	local won = r.Won
	local card = won.Card
	rolling = true
	won.Visible = true
	card.Tiles:ClearAllChildren()
	card.Title.Visible, card.Rare.Visible, card.Next.Visible = false, false, false
	card.Light.ImageTransparency, card.Glow.ImageTransparency = 1, 1
	won.Dim.BackgroundTransparency = 1
	to(won.Dim, 0.2, { BackgroundTransparency = 0.1 })
	local rank = { Free = 0, Rare = 1, Epic = 2, Legendary = 3, Mythic = 4 } :: any
	local best = names[1]
	for _, n in names do
		if rank[Screens.power(kind, n).Rare] > rank[Screens.power(kind, best).Rare] then
			best = n
		end
	end
	local function done()
		for _, n in names do
			Screens.power(kind, n).Has = true
		end
		result(kind, best)
		Live.power(kind, best)
		rolling = false
	end
	if #names > 1 then -- ten at once: they pop in, the best one jumps
		for i, n in names do
			local t = tile(card.Tiles, kind, n, 930 + ((i - 1) % 5 - 2) * 230, 340 + (i - 1) // 5 * 230, 210)
			Motion.pop(t, if skip then 0 else i * 0.12)
			if n == best then
				task.delay(if skip then 0.2 else #names * 0.12 + 0.3, function()
					Motion.bump(t, 1.35)
				end)
			end
		end
		task.delay(if skip then 0.2 else #names * 0.12 + 0.4, done)
		return
	end
	if skip or Motion.calm() then
		Motion.slam(tile(card.Tiles, kind, best, 930, 470, 330))
		task.delay(0.25, done)
		return
	end
	-- the reel: tiles run through and get slower, the right one stops in the middle
	local clip = Kit.box(card.Tiles, { -200, 340, 2261, 260 }, { Name = "Reel", ClipsDescendants = true })
	Kit.vanish(Kit.flat(clip, { 0, 0, 2261, 260 }, Look.Ink, 0.3), 0, 0)
	local strip = Kit.box(clip, { 1130, 130, 0, 0 }, { Name = "Strip", ZIndex = 2 })
	local list, stop = Screens.powers(kind), 24
	for i = 1, stop + 5 do
		local n = if i == stop then best else list[(i * 5 + math.random(3)) % #list + 1].Name
		tile(strip, kind, n, i * 236, 0, 220)
	end
	for _, y in { -4, 252 } do
		Kit.flat(clip, { 0, y, 2261, 12 }, T.Gold, 0, nil, { ZIndex = 3 })
	end
	Kit.picture(card.Tiles, "Arrow", { 880, 266, 100, 100 }, { ImageColor3 = hex(T.Gold), ZIndex = 5 })
	local last = 0
	strip:GetPropertyChangedSignal("Position"):Connect(function()
		local n = math.floor((1130 - strip.Position.X.Offset) / 236 + 0.5)
		if n ~= last then
			last = n
			sound("Tick")
		end
	end)
	local t = to(strip, 3.6, { Position = UDim2.fromOffset(1130 - stop * 236 + math.random(-60, 60), 130) }, Ease.Quint)
	t.Completed:Once(function()
		to(strip, 0.2, { Position = UDim2.fromOffset(1130 - stop * 236, 130) }, Ease.Back).Completed:Once(function()
			if not won.Visible then
				return
			end
			card.Tiles:ClearAllChildren()
			Motion.slam(tile(card.Tiles, kind, best, 930, 470, 330))
			task.delay(0.24, done)
		end)
	end)
end

local function spin(b: any, lucky: boolean, many: number)
	local kind = open.Name
	if rolling then
		return
	end
	local p = Screens.power(kind, shown[kind])
	if not lucky and many == 1 and pity[kind] >= Demo.Pity.Goal and not p.Has then
		if Live.on.Pick then
			Live.on.Pick(kind, p.Name)
		else
			Live.pity(kind, 0)
			Live.spun(kind, { p.Name })
		end
		return
	end
	local from = if lucky then "Lucky" else kind
	if count[from] < many then
		no(b)
		if many > 1 then
			Live.say(`YOU NEED {many} SPINS FOR THIS`, T.Red)
		else
			Live.open("Earn")
		end
		return
	end
	if Live.on.Spin then
		Live.on.Spin(kind, lucky, many)
		return
	end
	Live.spins(from, count[from] - many)
	Live.pity(kind, pity[kind] + many)
	local names = {}
	for _ = 1, many do
		table.insert(names, chance(kind, lucky).Name)
	end
	Live.spun(kind, names)
end

-- ---------------------------------------------------------------- shop and locker

-- Shows this good in the preview of the shop
function Live.good(id: string)
	item = id
	local v, side = Screens.good(id), root("Shop").Window.Side
	local color = hex((Look.Rare :: any)[v.Rare])
	local room = side.Stage.Room
	Images.set(room.Picture, v.Picture)
	Motion.bump(room.Picture, 0.6)
	to(room.Light, 0.2, { ImageColor3 = color })
	to(room.Glow, 0.2, { ImageColor3 = color })
	side.Called.Text, side.Text.Text = v.Name, v.Text
	side.Rare.Text, side.Rare.TextColor3 = string.upper(v.Rare), color
	side.Cost:Destroy()
	local cost = Screens.cost(side, { 18, 620, 366, 98 }, v, 54) :: any
	cost:SetAttribute("Do", "Buy")
	if v.Has and v.Kind ~= "Passes" then
		cost.Face.Words.Text = "TO THE LOCKER"
	end
	side.Gift.Visible = v.Robux ~= nil
	side.Try.Size = UDim2.fromOffset(if v.Robux then 178 else 366, 66)
	side.Try.Position = UDim2.fromOffset(if v.Robux then 107 else 201, 573)
	side.Try.Face.Size = side.Try.Size
	side.Try.Face.Words.Position = UDim2.fromOffset(side.Try.Size.X.Offset / 2, 32)
	for _, where in { root("Shop").Window.PageFeatured, root("Shop").Window.List } do
		for _, t in where:GetChildren() do
			if t:IsA("TextButton") and t:FindFirstChild("Line") then
				local of = Screens.good(t.Name)
				t.Line.ImageColor3 = if t.Name == id then Color3.new(1, 1, 1) else hex((Look.Rare :: any)[of.Rare])
			end
		end
	end
end

local shelf = "Featured"

-- Fills the shop with one kind of things
local function fill()
	local w = root("Shop").Window
	w.PageFeatured.Visible, w.List.Visible = shelf == "Featured", shelf ~= "Featured"
	w.List:ClearAllChildren()
	local n = 0
	for _, v in Demo.Goods do
		if v.Kind == shelf then
			Screens.offer(w.List, v, { n % 3 * 272 + 2, n // 3 * 362 + 2, 262, 352 })
			n += 1
		end
	end
	w.List.CanvasPosition = Vector2.zero
	w.List.CanvasSize = UDim2.fromOffset(0, math.ceil(n / 3) * 362 + 4)
end

local function mark(b: any) -- this one of a set is on, the others are off
	for _, other in b.Parent:GetChildren() do
		if other:GetAttribute("Choice") == b:GetAttribute("Choice") then
			local on = other == b
			other:SetAttribute("On", on or nil)
			Kit.paint(other, if on then other:GetAttribute("Color") else "Dark")
		end
	end
end

-- name: Featured or a Kind of Demo.Goods
function Live.shelf(name: string)
	shelf = name
	local w = root("Shop").Window
	mark(w.Tabs[name])
	fill()
	Motion.cascade(parts(if name == "Featured" then w.PageFeatured else w.List), 0)
	local first = if name == "Featured" then Demo.Shop.Big else nil
	for _, v in Demo.Goods do -- the first one the player doesn't have yet
		if v.Kind == name and (not first or (Screens.good(first).Has and not v.Has)) then
			first = v.Id
		end
	end
	if first then
		Live.good(first)
	end
end

-- The server says: the player owns this now
function Live.got(id: string)
	local v = Screens.good(id)
	v.Has = true
	local first = root("Shop").Window.PageFeatured
	for _, t in { first:FindFirstChild(id) } :: { any } do
		local cost = t.Face.Cost
		local b = { cost.Position.X.Offset - cost.Size.X.Offset / 2, cost.Position.Y.Offset - cost.Size.Y.Offset / 2 }
		local size = cost.Size
		cost:Destroy()
		Screens.cost(t.Face, { b[1], b[2], size.X.Offset, size.Y.Offset }, v, 30):SetAttribute("Good", id)
	end
	fill()
	Live.good(id)
	Motion.flash(root("Shop").Window.Side.Stage)
	Live.say(v.Name .. " IS YOURS!", T.Mint)
	sound("Won")
	Live.group(group)
end

local function buy(b: any)
	local v = Screens.good(item)
	if v.Has then
		if v.Kind ~= "Passes" then
			Live.open("Locker", v.Kind)
		end
	elseif Live.on.Buy then
		Live.on.Buy(item)
	elseif v.Robux then
		Live.say("HERE ROBLOX ASKS FOR THE ROBUX", T.Cream)
	elseif v.Stars then
		if pay(b, v.Stars) then
			Live.got(item)
		end
	else
		no(b)
		Live.say(v.How or "NOT FOR SALE", T.Red)
	end
end

local function worn()
	for _, t in root("Locker").Right.Panel.List:GetChildren() do
		local id = t:GetAttribute("Own")
		if id then
			local v = Screens.good(id)
			t.Using.Visible = if v.Kind == "Emotes"
				then table.find(wheel, id) ~= nil or emote == id
				else wear[v.Kind] == id
		end
	end
end

local function search()
	local p = root("Locker").Right.Panel
	local text, n = string.upper(p.Search.Input.Text), 0
	for _, t in p.List:GetChildren() do
		local id = t:GetAttribute("Own")
		if id then
			t.Visible = text == "" or string.find(Screens.good(id).Name, text, 1, true) ~= nil
			n += if t.Visible then 1 else 0
		end
	end
	p.None.Visible = n == 0
	p.None.Text = if text == "" then "NOTHING HERE YET. LOOK INTO THE SHOP!" else "NOTHING WITH THIS NAME"
	p.List.CanvasSize = UDim2.fromOffset(0, math.ceil(n / 3) * 152)
end

-- One group of the things you own: a Kind of Demo.Goods
function Live.group(name: string)
	group = name
	root("Locker").Left.Pass.Visible = not Screens.good("Wheel8").Has
	local right = root("Locker").Right
	if right:FindFirstChild(name) then
		mark(right[name])
	end
	local list = right.Panel.List
	for _, t in list:GetChildren() do
		if t:IsA("TextButton") then
			t:Destroy()
		end
	end
	for _, v in Demo.Goods do
		if v.Has and v.Kind == name then
			Screens.owned(list, v)
		end
	end
	search()
	worn()
end

local function turn(n: number) -- the emote wheel shows its first or second page
	page = n
	local w = root("Locker").Mid.Wheel
	w.Hub.Page.Text = n .. "/2"
	for i = 1, 4 do
		Screens.quarter(w, i, wheel[(n - 1) * 4 + i])
	end
	Motion.pop(w, 0, 0.7)
end

local function own(id: string)
	local v = Screens.good(id)
	if v.Kind == "Emotes" then
		emote = if emote == id then "" else id
		if emote ~= "" then
			Live.say("NOW CLICK A PLACE ON THE WHEEL")
		end
	elseif v.Kind ~= "Passes" then
		wear[v.Kind] = if wear[v.Kind] == id then (if v.Kind == "Balls" then "Classic" else "") else id
		if Live.on.Wear then
			Live.on.Wear(v.Kind, wear[v.Kind])
		end
	end
	worn()
end

local function slot(i: number)
	local at = (page - 1) * 4 + i
	local old = table.find(wheel, emote)
	if emote == "" and wheel[at] == "" then
		Live.say("FIRST PICK AN EMOTE AT THE RIGHT")
		return
	end
	if emote ~= "" and old then
		wheel[old] = "" -- every emote is on the wheel only once
	end
	wheel[at] = emote -- without a picked emote the place gets empty
	if Live.on.Wheel then
		Live.on.Wheel(at, emote)
	end
	emote = ""
	local w = root("Locker").Mid.Wheel
	for n = 1, 4 do
		Screens.quarter(w, n, wheel[(page - 1) * 4 + n])
	end
	Motion.bump(w["Slot" .. i], 1.12)
	worn()
end

-- ---------------------------------------------------------------- team, match

-- Somebody took this place or left it. side: Home or Away, n: the place, name: nil makes it free
function Live.place(side: string, n: number, name: string?)
	local spot = root("Teams").Spots[side .. n]
	local color = if name then (Look :: any)[side] else "26317A"
	Demo.Teams.Taken[side .. n] = name :: any
	spot.Body.ImageColor3 = hex(color)
	Images.set(spot.Face.Picture, if name then "People" else "Plus")
	spot.Face.Picture.ImageTransparency = if name then 0 else 0.3
	spot.Face.Tag.Body.ImageColor3 = hex(if name then color else Look.Button.Grey)
	local role = Demo.Teams.Places[n][1] :: string
	spot.Face.Tag.Who.Text = name or role
	spot.Face.Role.Text = if name then role else "FREE"
	Motion.bump(spot, 1.18)
end

-- How many places each team has, for smaller modes
function Live.places(many: number)
	for n = 1, #Demo.Teams.Places do
		for _, side in { "Home", "Away" } do
			root("Teams").Spots[side .. n].Visible = n <= many
		end
	end
end

local add: (any) -> ()
local labels: () -> ()

-- Builds a screen new from Look and Demo
local counting = Demo.Example -- the signs with the time until the next match are there
local function signs()
	root("Lobby").Top.News.Visible = counting
	root("Teams").Top.Clock.Visible = counting
end
local function again(name: string)
	local old = holder[name]
	local show = old.Enabled
	local g = (Screens :: any)[name]()
	old:Destroy()
	loops[old], plates[old] = nil, nil
	g.Parent = holder
	add(g)
	fit()
	g.Enabled = show
	if open == old then
		open = g
	end
	signs()
end

-- Who plays: { Name = "TIDES", Color = "35F2C2" } and the other team. Call it before the match starts,
-- because the screens of the match are built again in the new colors.
function Live.teams(ours: { Name: string, Color: string }, theirs: { Name: string, Color: string })
	Demo.Teams.Home, Demo.Teams.Away = ours.Name, theirs.Name
	Look.Home, Look.Away = ours.Color, theirs.Color
	Demo.Match.Home, Demo.Match.Away, match.Home, match.Away = 0, 0, 0, 0
	again("Match")
	again("Teams")
	labels()
	Live.sparks(0)
end

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- The score and the seconds that are left
function Live.score(atHome: number, away: number, left: number)
	local top = root("Match").Top
	for side, n in { Home = atHome, Away = away } :: { [string]: number } do
		local now = top[side .. "Score"].Now
		if now.Text ~= tostring(n) then
			now.Text = tostring(n)
			Motion.bump(now, 1.6)
		end
	end
	top.Clock.Now.Text = clock(left)
	top.Clock.Now.TextColor3 = hex(if left <= 10 then T.Red else T.Gold)
	match.Home, match.Away, match.Left = atHome, away, left
end

-- Big words over the court, for example Live.call("DUNK!", "Home")
local calls = 0
function Live.call(text: string, side: string)
	if open then
		return -- a window covers the court
	end
	calls += 1
	local me = calls
	local call = root("Match").Call
	local band = call.Band
	band.Body.ImageColor3 = hex((Look :: any)[side])
	band.Now.Text = text
	call.Visible = true
	local at = rest(band)
	band.Position = at - UDim2.fromOffset(1900, 0)
	to(band, 0.3, { Position = at }, Ease.Quint)
	Motion.slam(band.Now, 0.1)
	sound("Score")
	task.delay(1.6, function()
		if me == calls then
			to(band, 0.25, { Position = at + UDim2.fromOffset(1900, 0) }, Ease.Quad, Way.In).Completed:Once(function()
				call.Visible = me ~= calls
			end)
		end
	end)
end

-- The stamina, 0 to 1
function Live.energy(part: number)
	to(root("Match").Low.Energy.Bar.Full, 0.15, { Size = UDim2.fromScale(part, 1) })
end

-- The seconds of the shot clock, nil hides it
function Live.shot(left: number?)
	local shot = root("Match").Top.Shot
	shot.Visible = left ~= nil
	if left and shot.Now.Text ~= tostring(left) then
		shot.Now.Text = tostring(left)
		shot.Now.TextColor3 = hex(if left <= 5 then T.Red else T.White)
		if left <= 5 then
			Motion.bump(shot.Now, 1.5)
			sound("Tick")
		end
	end
end

-- The lamps: how many are on. With all of them the big words come
local lamps = 0
function Live.sparks(n: number)
	local all = root("Match").Low:FindFirstChild("Sparks")
	local goal = if Demo.Match.Sparks then Demo.Match.Sparks.Goal else 0
	if not all then
		return
	end
	for i = 1, goal do
		local lamp = all["Spark" .. i]
		if i <= n and not lamp.On.Visible then
			Motion.pop(lamp.On)
			Motion.bump(lamp, 1.6)
		end
		lamp.On.Visible = i <= n
	end
	if n >= goal and lamps < goal then
		all.Full.Visible = true
		Motion.slam(all.Full)
		sound("Won")
	elseif n < goal then
		all.Full.Visible = false
	end
	lamps = n
end

-- The aura meter, 0 to 1. Full is READY, and the button starts to glow. name: another aura
local ready = false
function Live.aura(part: number, name: string?)
	local low = root("Match").Low
	local meter = low.Aura
	if name then
		Images.set(meter.Sign, name)
		using.Auras = name
	end
	to(meter.Bar.Full, 0.2, { Size = UDim2.fromScale(math.clamp(part, 0, 1), 1) })
	local full = part >= 1
	meter.Now.Text = if full then "READY!" else string.upper(using.Auras)
	low.Move2.Ready.Visible = full
	if full and not ready then
		Motion.bump(meter.Sign, 1.7)
		Motion.bump(low.Move2, 1.25)
		Motion.flash(meter)
		sound("Won")
	end
	ready = full
end

-- A move can't be used for some seconds. what: 1, 2 or the Id of an action
local waits: { [string]: number } = {}
function Live.cooldown(what: number | string, seconds: number)
	local r = root("Match")
	local list = {}
	for _, a in Demo.Match.Actions do
		if a.Id == what or a.Big == what then
			local one = if a.Big then r.Low["Move" .. a.Big] else r.Touch:FindFirstChild(a.Id)
			if one then
				table.insert(list, one.Wait)
			end
		end
	end
	local id = tostring(what)
	waits[id] = (waits[id] or 0) + 1
	local me = waits[id]
	task.spawn(function()
		local stop = os.clock() + seconds
		while waits[id] == me and os.clock() < stop do
			for _, wait in list do
				wait.Visible = true
				wait.Now.Text = tostring(math.ceil(stop - os.clock()))
				Motion.bump(wait.Now, 1.2)
			end
			task.wait(math.min(1, stop - os.clock()))
		end
		if waits[id] == me then
			for _, wait in list do
				wait.Visible = false
				Motion.bump(wait.Parent, 1.15)
			end
		end
	end)
end

-- With the ball the buttons do other things than without it
local has = true
function labels()
	local r = root("Match")
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local thumbs = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	root("Title").Low.Words.Text = if thumbs then "TAP ANYWHERE TO START" else "CLICK ANYWHERE TO START"
	r.Right.Visible, r.Touch.Visible = not thumbs, thumbs
	for _, a in Demo.Match.Actions do
		local text = if has then a.Ball else a.Free
		local one = if a.Big then r.Low["Move" .. a.Big] else r.Right.Keys[a.Id]
		local label = if a.Big then one.Face.Words else one.Words
		label.Text = text
		if a.Big then -- every word gets its own line when it has to, and the longest one still fits
			local long = 1
			for word in string.gmatch(text, "%S+") do
				long = math.max(long, #word)
			end
			label.TextWrapped = true
			label.TextSize = 38 * math.clamp(7 / long, 0.5, 1)
		end
		one.Key:Destroy()
		Screens.key(one, if pad then a.Pad else a.Key, if a.Big then 80 else 400, if a.Big then 0 else 29)
		one.Key.Visible = not thumbs
		if not a.Big then
			label.Position = UDim2.fromOffset(386 - one.Key.Size.X.Offset, 29)
		end
		local thumb = r.Touch:FindFirstChild(a.Id)
		if thumb then
			thumb.Face.Words.Text = string.match(text, "^[^%(]+") or text -- the short form
			thumb.Face.Words.TextSize =
				math.min(thumb.Size.X.Offset * 0.18, thumb.Size.X.Offset * 2 / #thumb.Face.Words.Text)
		end
	end
end
function Live.ball(mine: boolean)
	if has ~= mine then
		has = mine
		labels()
		for _, row in root("Match").Right.Keys:GetChildren() do
			Motion.bump(row, 1.06)
		end
	end
end

-- The words of one action, for example Live.action("Style", "DOUBLE\nPASS")
function Live.action(id: string, ball: string, free: string?)
	for _, a in Demo.Match.Actions do
		if a.Id == id then
			a.Ball, a.Free = ball, free or ball
		end
	end
	labels()
end

-- The shot meter, 0 to 1. Green lies between from and to. nil hides it
local judged = 0
function Live.meter(part: number?, from: number?, till: number?)
	local meter = root("Match").Low.Meter
	if not part then
		meter.Visible = false
		return
	end
	judged += 1
	local zone = meter.Zone
	if not meter.Visible then
		meter.Visible = true
		Motion.pop(meter, 0, 0.7)
	end
	if from and till then
		zone.Green.Position = UDim2.fromScale(0, 1 - till)
		zone.Green.Size = UDim2.fromScale(1, till - from)
	end
	local p = math.clamp(part, 0, 1)
	zone.Full.Size = UDim2.fromScale(1, p)
	zone.Line.Position = UDim2.new(0, -6, 1 - p, -3)
end

-- How the shot was let go: "Green", "Early" or "Late"
function Live.release(how: string)
	local low = root("Match").Low
	local meter = low.Meter
	judged += 1
	local me = judged
	local green = how == "Green"
	local color = if green then "35F28A" elseif how == "Early" then "FFD34D" else "FF6B8B"
	local sign =
		Kit.title(low, if green then "GREEN!" else string.upper(how), 1180, 540, if green then 104 else 62, color)
	sign.Name, sign.TextXAlignment = "Release", Enum.TextXAlignment.Left
	sign.AnchorPoint = Vector2.new(0, 0.5)
	Motion.slam(sign)
	if green then
		sound("Won")
		Motion.flash(meter)
		for i = 1, 2 do -- two rings run away from the meter
			local ring = Kit.picture(low, "Ring", { 1109, 565, 120, 120 }, {
				Name = "Release",
				AnchorPoint = Vector2.new(0.5, 0.5),
				ImageColor3 = hex(color),
				ZIndex = 1,
			})
			to(ring, 0.35 + i * 0.12, {
				Size = UDim2.fromOffset(260 + i * 170, 260 + i * 170),
				ImageTransparency = 1,
			}).Completed:Once(function()
				ring:Destroy()
			end)
		end
		for i = 1, if Motion.calm() then 0 else 10 do
			local turn = i / 10 * math.pi * 2
			local spark = Kit.picture(low, "Spark", { 1109, 565, 54, 54 }, {
				Name = "Release",
				AnchorPoint = Vector2.new(0.5, 0.5),
				ImageColor3 = hex(if i % 2 == 0 then color else "FFFFFF"),
			})
			local far = 150 + i % 3 * 50
			to(spark, 0.5, {
				Position = UDim2.fromOffset(1109 + math.cos(turn) * far, 565 + math.sin(turn) * far),
				Size = UDim2.fromOffset(6, 6),
			}).Completed:Once(function()
				spark:Destroy()
			end)
		end
	end
	task.delay(0.75, function()
		to(sign, 0.2, { TextTransparency = 1 }).Completed:Once(function()
			sign:Destroy()
		end)
		to(sign.UIStroke, 0.2, { Transparency = 1 })
		if me == judged then
			meter.Visible = false
		end
	end)
end

-- A daily quest: which one, how much is done
function Live.quest(n: number, done: number)
	local q = Demo.Quests[n]
	local row = root("Match").Left.Quests["Quest" .. n]
	q[4] = done -- the screen is built again for the next match
	row.Now.Text = `{done}/{q[5]}`
	to(row.Bar.Full, 0.4, { Size = UDim2.fromScale(math.min(done / (q[5] :: number), 1), 1) }, Ease.Quint)
	if done >= (q[5] :: number) then
		Motion.flash(row)
	end
end

-- Your server doesn't know what the player is looking at, so its calls wait for their turn
local function turnover(half: () -> (), after: (() -> ())?)
	task.spawn(function()
		while busy or rolling do
			task.wait()
		end
		change(half, after)
	end)
end

local board = 0 -- counts the results, so a late one never opens over the next match

-- Every window away at once, while the bands hide the screen
local function empty()
	for _, name in Screens.Order do
		local g = holder:FindFirstChild(name) :: any
		if g and (g == open or g == above) then
			g.Enabled = false
		end
	end
	open, above = nil, nil
	deep(false)
end

-- From the lobby into a match, with the picture in between while the server works
function Live.join()
	board += 1
	turnover(function()
		empty()
		holder.Lobby.Enabled = false
		holder.Join.Enabled = true
		deep(false)
	end)
end

function Live.play()
	board += 1
	turnover(function()
		empty()
		holder.Join.Enabled, holder.Lobby.Enabled = false, false
		playing = true
		holder.Match.Enabled = true
		hud(true)
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			task.delay(1.6, Live.fold) -- the quests lie where the left thumb goes
		end
	end, function()
		task.delay(0.6, Live.call, "TIP OFF!", "Home")
	end)
end

function Live.lobby()
	board += 1
	turnover(function()
		playing = false
		empty()
		holder.Match.Enabled, holder.Join.Enabled = false, false
		holder.Lobby.Enabled = true
		hud(true)
	end)
end

-- The board after a match, filled like Demo.Result. nil closes it
local voted = 0
function Live.result(data: any?)
	board += 1
	local mine = board
	if not data then
		if open == holder.Result then
			Live.close()
		end
		return
	end
	task.spawn(function()
		while busy or rolling do
			task.wait()
		end
		if mine ~= board then
			return -- the next match is on already
		end
		Demo.Result = data
		voted = 0
		again("Result")
		Live.open("Result")
		local g = holder.Result
		for left = data.Seconds or 10, 0, -1 do
			if not g.Parent then
				return
			end
			g.Root.Window.Now.Text = tostring(left)
			Motion.bump(g.Root.Window.Now, 1.2)
			task.wait(1)
		end
	end)
end

-- How many players want each of the three
function Live.votes(a: number, b: number, c: number)
	for i, n in { a, b, c } do
		local label = root("Result").Window["Vote" .. i].Face.Votes
		if label.Text ~= tostring(n) then
			label.Text = tostring(n)
			Motion.bump(label, 1.5)
		end
	end
end

-- The loading bar. part: 0 to 1
function Live.loading(part: number, words: string?)
	local bar = root("Loading").Low.Bar
	to(bar.Full, 0.35, { Size = UDim2.fromScale(part, 1) }, Ease.Sine)
	to(bar.Ball, 0.35, { Position = UDim2.fromScale(part, 0.5) }, Ease.Sine)
	if words then
		bar.Doing.Text = words
	end
end

function Live.news(what: string, when: string)
	local n = root("Lobby").Top.News
	n.What.Text, n.When.Text = what, when
end

-- ---------------------------------------------------------------- buttons

local picked: { [string]: (any, string) -> () } = {
	Odds = function(_, value)
		local r = open.Root.Right
		local odds = if value == "Lucky" and Demo.Odds.Lucky then Demo.Odds.Lucky else Demo.Odds.Normal
		for _, rare in Demo.Odds.Order do
			local row = r:FindFirstChild(rare)
			if row then
				row.Part.Text = odds[rare] .. "%"
				Motion.bump(row.Part, 1.25)
			end
		end
	end,
	Page = function(_, value)
		local w = root("Stats").Window
		w.PageNumbers.Visible, w.PagePower.Visible = value == "Numbers", value == "Power"
		Motion.cascade(parts(w), 0)
	end,
	Shelf = function(_, value)
		Live.shelf(value)
	end,
	Group = function(_, value)
		emote = ""
		Live.group(value)
		Motion.cascade(parts(root("Locker").Right.Panel), 0)
	end,
}

-- What the buttons with the attribute Do do. A name that is not here goes to Live.on.Go.
local does: { [string]: (any) -> () } = {
	Start = function()
		change(function()
			holder.Title.Enabled = false
			holder.Lobby.Enabled = true
			hud(true)
		end)
		if Live.on.Start then
			Live.on.Start()
		end
	end,
	Play = function()
		Live.open("Teams")
	end,
	Any = function(b)
		for n = 1, #Demo.Teams.Places do
			for _, side in { "Home", "Away" } do
				if not Demo.Teams.Taken[side .. n] then
					Live.take(side, n)
					return
				end
			end
		end
		no(b)
		Live.say("BOTH TEAMS ARE FULL", T.Red)
	end,
	Leave = function()
		if Live.on.Leave then
			Live.on.Leave()
		end
		Live.lobby()
	end,
	Spin = function(b)
		spin(b, false, 1)
	end,
	Ten = function(b)
		spin(b, false, 10)
	end,
	Lucky = function(b)
		spin(b, true, 1)
	end,
	Skip = function()
		skip = not skip
		for _, name in { "Styles", "Auras" } do
			local b = root(name).Low.Skip
			b.Face.Words.Text = if skip then "SKIP: ON" else "SKIP: OFF"
			Kit.paint(b, if skip then "Mint" else "Dark")
		end
	end,
	Done = function()
		if not rolling then
			local won = open.Root.Won
			won.Visible = false
			won.Card.Tiles:ClearAllChildren()
		end
	end,
	Equip = function()
		Live.equip(open.Name, shown[open.Name])
	end,
	BuyPower = function(b)
		local kind = open.Name
		local p = Screens.power(kind, shown[kind])
		if Live.on.BuyPower then
			Live.on.BuyPower(kind, p.Name, b.Name)
		elseif b.Name == "Robux" then
			Live.say("HERE ROBLOX ASKS FOR THE ROBUX", T.Cream)
		elseif pay(b, p.Stars or 0) then
			Live.learn(kind, p.Name)
			Live.say(string.upper(p.Name) .. " IS YOURS!", T.Mint)
			sound("Won")
		end
	end,
	Buy = buy,
	Try = function()
		if Live.on.Try then
			Live.on.Try(item)
		else
			Live.say("YOUR CHARACTER WEARS IT FOR A MOMENT HERE")
		end
	end,
	Gift = function()
		if Live.on.Gift then
			Live.on.Gift(item)
		else
			Live.say("HERE YOU PICK A FRIEND")
		end
	end,
	Turn = function(b)
		if page == 1 and not Screens.good("Wheel8").Has then
			no(b)
			Live.say("THE SECOND PAGE IS A GAME PASS", T.Red)
		else
			turn(3 - page)
		end
	end,
	Redeem = function(b)
		local input = root("Codes").Window.Middle.Enter.Input
		local code = string.upper((string.gsub(input.Text, "%s", "")))
		if code == "" then
			no(b)
		elseif Live.on.Redeem then
			Live.on.Redeem(code)
		elseif Demo.Codes.Good[code] then
			local text, kind, much = table.unpack(Demo.Codes.Good[code])
			Live.say(text .. "!", T.Mint)
			if kind == "Stars" then
				Live.stars(stars + much)
			else
				Live.spins(kind, count[kind] + much)
			end
			Demo.Codes.Good[code] = nil :: any
			input.Text = ""
			Motion.fly(layer, b, input, "Star", T.Gold, 8, function() end)
			sound("Won")
		else
			no(b)
			Live.say("THIS CODE DOES NOT WORK", T.Red)
		end
	end,
	Fold = function(b)
		local q = root("Match").Left.Quests
		local folded = not q:GetAttribute("Folded")
		q:SetAttribute("Folded", folded)
		local at = rest(q)
		local far = 402 + q.Parent.Notch.PaddingLeft.Offset -- behind the notch too
		to(q, 0.3, { Position = if folded then at - UDim2.fromOffset(far, 0) else at }, Ease.Quint)
		to(b, 0.3, { Position = UDim2.fromOffset(if folded then far + 28 else 26, 23) }, Ease.Quint)
		to(b.Face.Picture, 0.3, { Rotation = if folded then 180 else 0 })
	end,
}

-- The daily quests of the match go to the side
function Live.fold()
	local q = root("Match").Left.Quests
	if not q:GetAttribute("Folded") then
		does.Fold(q.Fold)
	end
end

-- The player wants this place
function Live.take(side: string, n: number)
	if Demo.Teams.Taken[side .. n] then
		Live.say("THIS PLACE IS TAKEN", T.Red)
		return
	end
	if Live.on.Join then
		Live.on.Join(side, n)
		return
	end
	Live.place(side, n, Demo.Player.Name)
	task.delay(0.8, function()
		Live.join()
		task.delay(3, function()
			if holder.Join.Enabled then
				Live.play()
			end
		end)
		task.delay(3.4, Live.place, side, n, nil)
	end)
end

-- A button of the match goes down or up. The example shows what the HUD can do.
local held = 0
function Live.act(id: string, down: boolean)
	if Live.on.Act then
		Live.on.Act(id, down)
		return
	end
	if id == "Shoot" and has then
		held += 1
		local me = held
		if down then
			task.spawn(function()
				local start = os.clock()
				local part = 0
				while me == held and part < 1 do
					part = (os.clock() - start) / 0.9
					Live.meter(part, 0.72, 0.86)
					task.wait()
				end
				if me == held then
					held += 1
					Live.release("Late")
				else
					Live.release(if part < 0.72 then "Early" elseif part <= 0.86 then "Green" else "Late")
				end
			end)
		end
	elseif down then
		for _, a in Demo.Match.Actions do
			if a.Id == id and a.Big and not root("Match").Low["Move" .. a.Big].Wait.Visible then
				if id ~= "Aura" then
					Live.cooldown(id, 4)
				elseif ready then
					Live.call(string.upper(using.Auras) .. "!", "Home")
					Live.aura(0)
				end
			end
		end
	end
end

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Close") then
		Live.close()
	elseif get("Choice") then
		mark(b)
		picked[get("Choice")](b, get("Value"))
	elseif get("Open") then
		Live.open(get("Open"))
	elseif get("Power") then
		Live.power(open.Name, get("Power"))
		Motion.bump(open.Root.Top.Title, 1.15)
	elseif get("Good") then
		local id = get("Good")
		if open == holder.Shop then
			Live.good(id)
			if b.Name == "Cost" then
				buy(b)
			end
		else
			Live.open("Shop", if id == Demo.Shop.Big then "Featured" else Screens.good(id).Kind)
			Live.good(id)
		end
	elseif get("Own") then
		own(get("Own"))
	elseif get("Slot") then
		slot(get("Slot"))
	elseif get("Spot") then
		local side, n = string.match(get("Spot"), "(%a+)(%d+)")
		Live.take(side :: string, tonumber(n) :: number)
	elseif get("Vote") then
		voted = get("Vote")
		local votes = { 0, 0, 0 }
		for i = 1, 3 do
			b.Parent["Vote" .. i].Face.Mine.Visible = i == voted
		end
		Motion.pop(b.Face.Mine)
		votes[voted] = 1
		if Live.on.Vote then
			Live.on.Vote(voted)
		else
			Live.votes(votes[1], votes[2], votes[3])
		end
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
		if busy or (rolling and i:GetAttribute("Do") ~= "Done") then
			return
		end
		if i:GetAttribute("Press") then
			sound("Click")
			Motion.flash(i)
		end
		act(i)
	end)
end

-- The clocks of the example. In your game the server knows the time: call Live.news and Live.score instead.
-- Seconds until the next match, for the signs in the lobby and the team pick. They count down alone. nil hides them
local waiting = 0
function Live.starts(left: number?, words: string?)
	waiting += 1
	local me = waiting
	counting = left ~= nil
	signs()
	if not left then
		return
	end
	task.spawn(function()
		for n = math.ceil(left), 0, -1 do
			if me ~= waiting or not holder.Parent then
				return
			end
			Live.news(words or "NEXT MATCH IN", clock(n))
			root("Teams").Top.Clock.Now.Text = clock(n)
			task.wait(1)
		end
	end)
end

local function clocks()
	local start, ends, points = Demo.Teams.Starts, Demo.Shop.Ends or 0, 0
	while holder.Parent do
		task.wait(1)
		start = if start <= 0 then Demo.Teams.Starts else start - 1
		ends = math.max(ends - 1, 0)
		Live.news("NEXT MATCH IN", clock(start))
		root("Teams").Top.Clock.Now.Text = clock(start)
		local days, hours = ends // 86400, ends % 86400 // 3600
		local sign = root("Shop").Window:FindFirstChild("Ends")
		if sign then
			sign.Now.Text = `NEW THINGS IN {days}D {hours}H {ends % 3600 // 60}M`
		end
		if playing then
			points += 1
			local a, b = match.Home, match.Away
			if points % 9 == 0 then
				local ours = points % 18 == 0
				a, b = a + (if ours then 0 else 2), b + (if ours then 3 else 0)
				Live.call(
					if ours then Demo.Teams.Away .. " SCORED!" else Demo.Teams.Home .. " SCORED!",
					if ours then "Away" else "Home"
				)
			end
			Live.score(a, b, math.max(match.Left - 1, 0))
			Live.energy(0.55 + math.sin(points * 0.7) * 0.4)
			Live.shot(20 - points % 20)
			Live.sparks(points % 9 // 2)
			Live.ball(points % 18 < 9)
			Live.aura((points % 24) / 20)
		end
	end
end

-- Loading, title, lobby
local function intro()
	holder.Loading.Enabled = true
	holder.Lobby.Enabled = false
	hud(false)
	Live.loading(0)
	local words = { "OPENING THE COURTS...", "PUMPING UP THE BALLS...", "PAINTING THE LINES...", "READY!" }
	for i, w in words do
		task.wait(0.55)
		Live.loading(i / #words, w)
		local tip = root("Loading").Low.Tip.Text
		if i == 3 then
			tip.Text = Demo.Tips[math.random(#Demo.Tips)]
			Motion.bump(tip, 1.08)
		end
	end
	task.wait(0.5)
	change(function()
		holder.Loading.Enabled = false
		holder.Title.Enabled = true
	end)
end

function add(g: any)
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
	if dim and g.Name ~= "Result" then
		dim.Activated:Connect(Live.close) -- a click beside the window
	end
end

-- What the server knows about the player, right after joining. Leave out what you don't have.
export type Save = {
	Stars: number?,
	Level: number?,
	Part: number?, -- of the next level, 0 to 1
	OVR: number?,
	Playtime: string?,
	Spins: { Styles: number, Auras: number, Lucky: number? }?,
	Pity: { Styles: number, Auras: number }?,
	Styles: { string }?, -- the names of what the player owns
	Auras: { string }?,
	Using: { Styles: string, Auras: string }?,
	Goods: { string }?, -- the ids of what the player owns
	Wear: { [string]: string }?,
	Wheel: { string }?,
	Stats: { [string]: string }?, -- like { POINTS = "418" }
	Quests: { { any } }?, -- like Demo.Quests
}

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
	for _, kind in { "Styles", "Auras" } do
		for _, p in Screens.powers(kind) do
			if s[kind] then
				p.Has = p.Rare == "Free" or table.find(s[kind], p.Name) ~= nil
			end
		end
	end
	for _, v in Demo.Goods do
		if s.Goods then
			v.Has = v.Rare == "Free" or table.find(s.Goods, v.Id) ~= nil
		end
	end
	for _, line in Demo.Stats do
		line[3] = s.Stats and s.Stats[line[2]] or line[3]
	end
	for i in wheel do
		wheel[i] = if s.Wheel then s.Wheel[i] or "" else wheel[i]
		Demo.Wheel[i] = wheel[i]
	end
	local you = Demo.Player :: any
	for _, name in { "Stars", "Level", "Part", "OVR", "Playtime" } do
		you[name] = s[name] or you[name]
	end
	you.UserId = Players.LocalPlayer.UserId
	you.Name, you.Tag = string.upper(Players.LocalPlayer.DisplayName), "@" .. Players.LocalPlayer.Name
	stars = you.Stars
	wear = s.Wear or wear
	Demo.Quests = s.Quests or Demo.Quests
	for kind, name in s.Using or {} do
		using[kind], shown[kind], (Demo.Using :: any)[kind] = name, name, name
	end
	for kind, n in s.Spins or {} do
		count[kind], (Demo.Spins :: any)[kind] = n, n
	end
	for kind, n in s.Pity or {} do
		pity[kind], (Demo.Pity :: any)[kind] = n, n
	end
	for _, name in { "Lobby", "Match", "Shop", "Stats", "Styles", "Auras", "Locker" } do
		again(name)
	end
	labels()
	root("Locker").Right.Panel.Search.Input:GetPropertyChangedSignal("Text"):Connect(search)
	for _, kind in { "Styles", "Auras" } do
		Live.spins(kind, count[kind])
		Live.pity(kind, pity[kind])
	end
	Live.group("Emotes")
	Live.good(item)
end

function Live.start(where: Instance)
	holder = where
	layer = Kit.new(
		"ScreenGui",
		{ Name = "Flying", DisplayOrder = 100, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None },
		where
	)
	blur = Kit.new("BlurEffect", { Name = "TipOffBlur", Size = 0 }, Lighting)
	fit()
	for _, g in where:GetChildren() do
		if g:IsA("ScreenGui") and g:FindFirstChild("Root") then
			add(g)
		end
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	labels()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(labels)
	root("Locker").Right.Panel.Search.Input:GetPropertyChangedSignal("Text"):Connect(search)
	for _, kind in { "Styles", "Auras" } do
		Live.spins(kind, count[kind])
		Live.pity(kind, pity[kind])
	end
	Live.group("Emotes")
	Live.good(item)
	if Demo.Intro then
		task.spawn(intro)
	end
	if Demo.Example then
		task.spawn(clocks)
	end
	if not Demo.Example then
		Live.starts(nil)
		-- a real game: what has no function yet says so, it never pretends to give something
		for _, name in { "Spin", "Pick", "BuyPower", "Buy", "Gift", "Try", "Redeem", "Join" } do
			local on = Live.on :: any
			on[name] = on[name] or function()
				Live.say("NOT OPEN YET", T.Gold)
			end
		end
	end
	started = true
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
		elseif playing and not Live.on.Act then
			for _, a in Demo.Match.Actions do
				if string.upper(input.KeyCode.Name) == a.Key then
					Live.act(a.Id, down)
				end
			end
		end
	end
	UserInputService.InputBegan:Connect(function(input, used)
		if not used then
			key(input, true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		key(input, false)
	end)
end

return Live
