--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives money or items: a claim, sale or purchase only calls Live.on, your server decides.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open" or "Close".
-- Claim and Sell: when your server said yes, call Live.claimed(button) or Live.sold(tiles, money).
-- Without a function the example acts as if the server said yes.
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Buy = nil :: ((any) -> ())?, -- the price button
	Claim = nil :: ((any) -> ())?,
	Sell = nil :: (({ any }) -> ())?, -- the chosen tiles
	Setting = nil :: ((string, any) -> ())?,
}

local holder: Instance
local open: any = nil -- the window that is open
local loops: { [any]: { Tween } } = {} -- the endless motions of each screen
local home: { [any]: UDim2 } = {} -- where things rest that slide away
local blur: any
local layer: any -- on top of everything, for things that fly
local hovered: (() -> ())? = nil -- lets go of the button under the mouse
local to = Motion.to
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

local function phone(): boolean
	return workspace.CurrentCamera.ViewportSize.Y < 520
end

-- What pops in when this opens: only things that are on the screen right now
local function parts(i: Instance): { any }
	local list = {}
	local bottom = workspace.CurrentCamera.ViewportSize.Y
	for _, d in i:GetDescendants() do
		if d:GetAttribute("Appear") then
			local g = d :: any
			local scroll = g:FindFirstAncestorWhichIsA("ScrollingFrame") :: any
			local low = if scroll then scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y else bottom
			local top = if scroll then scroll.AbsolutePosition.Y else 0
			if g.Visible and g.AbsolutePosition.Y < low and g.AbsolutePosition.Y + g.AbsoluteSize.Y > top then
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

-- One size for every screen: 1040 high is 1. Phones get bigger parts, or fingers miss them.
local function fit()
	local camera = workspace.CurrentCamera
	local v = if camera then camera.ViewportSize else Vector2.new(1920, 1040)
	local small = v.Y < 520
	for _, g in holder:GetChildren() do
		local root = g:FindFirstChild("Root") :: any
		local scale = root and root:FindFirstChild("Fit")
		if scale then
			local s
			if g:GetAttribute("Window") then
				s = math.min(v.Y / (if small then 770 else 1000), v.X / 1330)
			else
				s = math.min(v.Y / (if small then 800 else 1040), v.X / 1500)
			end
			scale.Scale = s
			root.Size = UDim2.fromScale(1 / s, 1 / s)
		end
	end
end

local function lens(on: boolean)
	local camera = workspace.CurrentCamera
	to(blur, 0.22, { Size = if on then 14 else 0 })
	if camera then
		to(camera, 0.35, { FieldOfView = if on then 62 else 70 }, Ease.Quint)
	end
end

function Live.close()
	local g = open
	if not g then
		return
	end
	open = nil
	sound("Close")
	lens(false)
	local win = g.Root.Window
	to(g.Dim, 0.18, { BackgroundTransparency = 1 })
	to(win, 0.18, { Position = rest(win) + UDim2.fromOffset(0, 50) }, Ease.Quad, Way.In)
	to(win.Pop, 0.18, { Scale = 0.6 }, Ease.Back, Way.In).Completed:Once(function()
		if open ~= g then
			g.Enabled = false
		end
	end)
	GuiService.SelectedObject = nil
end

function Live.open(name: string)
	local g = holder:FindFirstChild(name) :: any
	if not g or open == g then
		return
	end
	if open then
		open.Enabled = false
	end
	open = g
	if hovered then
		hovered() -- the window covers the button, so it never hears that the mouse left
	end
	if (holder :: any).Backpack.Root.Bag:GetAttribute("Shown") then
		Live.bag(false)
	end
	sound("Open")
	lens(true)
	g.Enabled = true
	local win = g.Root.Window
	win.Pop.Scale = 1
	local list = parts(win)
	win.Pop.Scale = 0.55
	win.Position = rest(win) + UDim2.fromOffset(0, 70)
	g.Dim.BackgroundTransparency = 1
	to(g.Dim, 0.22, { BackgroundTransparency = 0.5 })
	to(win, 0.3, { Position = rest(win) }, Ease.Quint)
	to(win.Pop, 0.36, { Scale = 1 }, Ease.Back)
	Motion.pop(win.Icon, 0.12)
	Motion.shake(win.Icon)
	Motion.pop(win.Close, 0.18)
	Motion.cascade(list, 0.1)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = win.Close
	end
end

local function slide(p: any, show: boolean)
	local side = p:GetAttribute("Slide")
	local away = rest(p) + UDim2.fromOffset(side * 560, 0)
	if show then
		p.Visible = true
		Motion.cascade(parts(p), 0.12)
		p.Position = away
		to(p, 0.38, { Position = rest(p) }, Ease.Back)
	elseif p.Visible then
		to(p, 0.2, { Position = away }, Ease.Quad, Way.In).Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed then
				p.Visible = false
			end
		end)
	end
	-- the buttons of that side make room, on a phone the numbers too
	local hud = (holder :: any).Hud.Root
	if side < 0 then
		hud.Stats.Visible = not (show and phone())
	end
	local group = if side < 0 then hud.Left else hud.Right
	to(group, 0.25, { Position = rest(group) + UDim2.fromOffset(if show then side * 260 else 0, 0) }, Ease.Quint)
end

function Live.panel(name: string, show: boolean)
	local all = (holder :: any).Panels.Root
	local p = all:FindFirstChild(name)
	if show and p.Visible then
		show = false -- the same button closes it again
	end
	if show then
		if (holder :: any).Backpack.Root.Bag:GetAttribute("Shown") then
			Live.bag(false)
		end
		for _, other in all:GetChildren() do
			if other ~= p and other:GetAttribute("Slide") == p:GetAttribute("Slide") and other.Visible then
				other.Visible = false
			end
		end
	end
	sound(if show then "Open" else "Close")
	slide(p, show)
end

-- The backpack and the side panels need the same place, so only one of them is open
function Live.bag(show: boolean?)
	local root = (holder :: any).Backpack.Root
	local bag = root.Bag
	local on = if show == nil then not bag:GetAttribute("Shown") else show
	bag:SetAttribute("Shown", on)
	sound(if on then "Open" else "Close")
	if on then
		Live.close()
		for _, p in (holder :: any).Panels.Root:GetChildren() do
			if p:GetAttribute("Slide") and p.Visible then
				slide(p, false)
			end
		end
	end
	local down = rest(bag) + UDim2.fromOffset(0, 120)
	local n = 0
	for i = 1, 10 do
		local s = root.Hotbar:FindFirstChild(tostring(i % 10))
		if not s:GetAttribute("Full") then
			s.Visible = on
			if on then
				Motion.pop(s, n * 0.02)
				n += 1
			end
		end
	end
	if on then
		bag.Visible = true
		Motion.cascade(parts(bag), 0.08)
		bag.Position = down
		Motion.scale(bag).Scale = 0.8
		to(bag, 0.3, { Position = rest(bag) }, Ease.Back)
		to(Motion.scale(bag), 0.3, { Scale = 1 }, Ease.Back)
	else
		to(Motion.scale(bag), 0.16, { Scale = 0.8 }, Ease.Quad, Way.In)
		to(bag, 0.16, { Position = down }, Ease.Quad, Way.In).Completed:Once(function()
			bag.Visible = bag:GetAttribute("Shown")
		end)
	end
end

local function filterBag(kind: string)
	local bag = (holder :: any).Backpack.Root.Bag
	local find = string.lower(bag.Find.Input.Text)
	for _, t in bag.Scroll:GetChildren() do
		if t:IsA("TextButton") then
			t.Visible = (kind == "All" or t:GetAttribute("Kind") == kind)
				and (find == "" or string.find(string.lower(t.Name), find, 1, true) ~= nil)
		end
	end
	for _, t in bag:GetChildren() do
		local f = t:GetAttribute("Filter")
		if f then
			to(t.UIStroke, 0.15, { Color = if f == kind then Color3.new(1, 1, 1) else Color3.new(0, 0, 0) })
		end
	end
	if bag:GetAttribute("Kind") ~= kind then
		bag:SetAttribute("Kind", kind)
		task.defer(function()
			Motion.cascade(parts(bag), 0)
		end)
	end
end

-- Sell window: what is chosen, and what it is worth
local function sellParts(): (any, { any })
	local body = (holder :: any).Sell.Root.Window.Content
	local tiles = {}
	for _, t in body.Scroll:GetChildren() do
		if t:IsA("TextButton") then
			table.insert(tiles, t)
		end
	end
	return body, tiles
end

local function mark(t: any, on: boolean)
	t:SetAttribute("Select", on)
	to(t.Out, 0.15, {
		Color = if on then Color3.fromHex("C8FF3A") else Color3.new(0, 0, 0),
		Thickness = if on then 5 else 3,
	})
	local tick = t:FindFirstChild("Tick")
	if on and not tick then
		Motion.pop(Kit.picture(t, "Check", { 28, t.AbsoluteSize.Y / t.AbsoluteSize.X * 148 - 28, 42, 42 }, {
			Name = "Tick",
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 6,
		}))
		Motion.bump(t, 0.88)
	elseif not on and tick then
		tick:Destroy()
	end
end

local function sum()
	local body, tiles = sellParts()
	local total = 0
	for _, t in tiles do
		if t:GetAttribute("Select") then
			total += t:GetAttribute("Value")
		end
	end
	Motion.count(body.Total.Row.Sum, total, function(n)
		return "$" .. n
	end)
	Motion.recolor(body.Total.SellNow, if total > 0 then "Green" else "Grey")
end

local function sell(what: string, value: any)
	local body, tiles = sellParts()
	if what == "Tab" then
		for _, b in (holder :: any).Sell.Root.Window:GetChildren() do
			local tab = b:GetAttribute("SellTab")
			if tab then
				Motion.recolor(b, if tab == value then "Green" else "GreenOff")
			end
		end
		for _, t in tiles do
			t.Visible = t:GetAttribute("Kind") == value
			mark(t, false)
		end
		task.defer(function()
			Motion.cascade(parts(body), 0)
		end)
	elseif value == "Select All" then
		local all = true
		for _, t in tiles do
			all = all and (not t.Visible or t:GetAttribute("Select"))
		end
		for _, t in tiles do
			if t.Visible then
				mark(t, not all)
			end
		end
	else
		for _, t in tiles do
			t.LayoutOrder = -t:GetAttribute(value)
		end
		for _, name in { "Weight", "Value" } do
			Motion.recolor(body.Well[name], if name == value then "Green" else "Grey")
		end
	end
	sum()
end

-- The tiles shrink away and their money flies to the counter of the HUD
function Live.sold(list: { any }, money: number)
	local body = sellParts()
	local cash = (holder :: any).Hud.Root.Stats
	local all = (cash:GetAttribute("Money") or 0) + money
	cash:SetAttribute("Money", all)
	for _, t in list do
		mark(t, false)
		to(Motion.scale(t), 0.2, { Scale = 0.01 }, Ease.Back, Way.In).Completed:Once(function()
			t:Destroy()
		end)
	end
	Motion.fly(layer, body.Total.SellNow, cash:FindFirstChild("Icon Cash"), "Cash", 9, function()
		Motion.count(cash.Cash, all, function(n)
			return "$" .. n
		end)
	end)
	task.delay(0.25, sum)
end

function Live.claimed(b: any)
	b:SetAttribute("Claim", nil)
	b:FindFirstChild("Words").Text = "Claimed!"
	Motion.recolor(b, "Grey")
	Motion.bump(b, 1.15)
	Motion.fly(layer, b, (holder :: any).Hud.Root.Stats:FindFirstChild("Icon Power"), "Power", 7, function() end)
end

-- Shows the tapped pet of the book in the big box
local function pick(t: any)
	local show = (holder :: any).Index.Root.Window.Content.Show
	local r = (Look.Rarity :: any)[t:GetAttribute("Rarity")]
	local found = t:GetAttribute("Found")
	for _, other in (holder :: any).Index.Root.Window.Content.Well.Scroll:GetDescendants() do
		if other:GetAttribute("Pick") then
			to(other.Out, 0.15, { Color = if other == t then Color3.new(1, 1, 1) else Color3.new(0, 0, 0) })
		end
	end
	local from = t.Picture
	show.Picture.Image, show.Picture.ImageRectOffset, show.Picture.ImageRectSize =
		from.Image, from.ImageRectOffset, from.ImageRectSize
	show.Picture.ImageColor3 = from.ImageColor3
	show.Picture.ImageTransparency = from.ImageTransparency
	show.Title.Text = if found then t.Name else "???"
	show.Rarity.Text = t:GetAttribute("Rarity")
	Motion.blend(show.Rarity.UIGradient, r.Edge)
	show.Rate.Text = (if found then t:GetAttribute("Rate") else "???") .. "/s"
	Motion.blend(show.Edge.UIGradient, r.Edge)
	to(show.Light.UIShadow, 0.25, { Color = Color3.fromHex(r.Edge[1]) })
	Motion.bump(show.Picture, 0.6)
	Motion.bump(show.Title, 1.1)
end

local function drag(bar: any)
	local held = false
	local function set(x: number)
		local v = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		bar:SetAttribute("Slider", v)
		to(bar.Full, 0.09, { Size = UDim2.fromScale(v, 1) })
		to(bar.Knob, 0.09, { Position = UDim2.fromScale(v, 0.5) })
		if Live.on.Setting then
			Live.on.Setting(bar.Parent.Name, v)
		end
	end
	local function press(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			held = true
			to(Motion.scale(bar.Knob), 0.12, { Scale = 1.25 }, Ease.Back)
			set(input.Position.X)
		end
	end
	bar.InputBegan:Connect(press)
	UserInputService.InputChanged:Connect(function(input)
		if
			held
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			set(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			held
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			held = false
			to(Motion.scale(bar.Knob), 0.25, { Scale = 1 }, Ease.Back)
		end
	end)
end

local function flip(b: any)
	local on = not b:GetAttribute("Toggle")
	b:SetAttribute("Toggle", on)
	b.State.Text = if on then "ON" else "OFF"
	Motion.blend(b.Knob.UIGradient, if on then Kit.Knob.On else Kit.Knob.Off, 0.16)
	to(b.Knob, 0.26, { Position = UDim2.fromScale(if on then 0.735 else 0.265, 0.5) }, Ease.Back)
	Motion.bump(b.Knob, 0.8)
	Motion.bump(b.State, 1.2)
	if Live.on.Setting then
		Live.on.Setting(b.Parent.Name, on)
	end
end

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Open") then
		Live.open(get("Open"))
	elseif get("Close") then
		Live.close()
	elseif get("Panel") then
		Live.panel(get("Panel"), true)
	elseif get("Hide") then
		Live.panel(get("Hide"), false)
	elseif get("Bag") then
		Live.bag()
	elseif get("Filter") then
		filterBag(get("Filter"))
	elseif get("Jump") then
		to(
			(holder :: any).Shop.Root.Window.Content.Scroll,
			0.35,
			{ CanvasPosition = Vector2.new(0, get("Jump") * (holder :: any).Shop.Root.Fit.Scale) },
			Ease.Quint
		)
	elseif get("Pick") then
		pick(b)
	elseif get("SellTab") then
		sell("Tab", get("SellTab"))
	elseif get("Sort") then
		sell("Sort", get("Sort"))
	elseif get("Select") ~= nil then
		mark(b, not get("Select"))
		sum()
	elseif get("Toggle") ~= nil then
		flip(b)
	elseif get("Price") then
		if Live.on.Buy then
			Live.on.Buy(b)
		end
	elseif get("Claim") then
		(Live.on.Claim or Live.claimed)(b)
	elseif get("SellNow") then
		local chosen, money = {}, 0
		local _, tiles = sellParts()
		for _, t in tiles do
			if t:GetAttribute("Select") then
				table.insert(chosen, t)
				money += t:GetAttribute("Value")
			end
		end
		if #chosen == 0 then
			Motion.shake(b)
		elseif Live.on.Sell then
			Live.on.Sell(chosen)
		else
			Live.sold(chosen, money)
		end
	end
end

-- Makes one thing work. Called for everything on the screens, also for things added later.
local function wire(i: any)
	for name, make in Motion.Loops do
		local how = i:GetAttribute(name)
		if how and not GuiService.ReducedMotionEnabled then
			local g = i:FindFirstAncestorWhichIsA("ScreenGui")
			local t = make(i, how)
			loops[g] = loops[g] or {}
			table.insert(loops[g], t)
			i.Destroying:Once(function()
				t:Destroy()
			end)
			if g.Enabled then
				t:Play()
			end
		end
	end
	if not i:IsA("TextButton") then
		return
	end
	if i:GetAttribute("Slider") then
		drag(i)
		return
	end
	if i:GetAttribute("Press") then
		local scale = Motion.scale(i)
		local picture = i:FindFirstChild("Picture")
		local over = false
		local leave: () -> ()
		local function enter()
			over, hovered = true, leave
			sound("Hover")
			to(scale, 0.16, { Scale = 1.07 }, Ease.Back)
			if picture then
				to(picture, 0.2, { Rotation = -8 }, Ease.Back)
			end
		end
		function leave()
			over = false
			if hovered == leave then
				hovered = nil
			end
			to(scale, 0.16, { Scale = 1 })
			if picture then
				to(picture, 0.2, { Rotation = 0 })
			end
		end
		i.MouseEnter:Connect(enter)
		i.MouseLeave:Connect(leave)
		i.SelectionGained:Connect(enter)
		i.SelectionLost:Connect(leave)
		i.MouseButton1Down:Connect(function()
			to(scale, 0.07, { Scale = 0.9 })
		end)
		i.MouseButton1Up:Connect(function()
			to(scale, 0.3, { Scale = if over then 1.07 else 1 }, Ease.Back)
		end)
	end
	i.Activated:Connect(function()
		if i:GetAttribute("Press") or i:GetAttribute("Toggle") ~= nil then
			sound("Click")
			if i.BackgroundTransparency < 1 then
				Motion.flash(i)
			end
		end
		act(i)
	end)
end

-- The HUD comes in from the edges when the game starts
local function arrive()
	local hud = (holder :: any).Hud.Root
	for name, from in
		{
			Left = Vector2.new(-220, 0),
			Right = Vector2.new(220, 0),
			Stats = Vector2.new(-380, 0),
			Night = Vector2.new(420, 0),
			Goal = Vector2.new(0, -330),
		}
	do
		local group = hud[name]
		local at = rest(group)
		group.Position = at + UDim2.fromOffset(from.X, from.Y)
		to(group, 0.6, { Position = at }, Ease.Back, Way.Out, 0.3)
	end
	Motion.pop((holder :: any).Backpack.Root.Hotbar["1"], 0.6)
end

function Live.start(where: Instance)
	holder = where
	blur = Kit.new("BlurEffect", { Name = "WindowBlur", Size = 0 }, Lighting)
	layer = Kit.new(
		"ScreenGui",
		{ Name = "Flying", DisplayOrder = 50, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None },
		where
	)
	fit()
	for _, g in where:GetChildren() do
		if g:IsA("ScreenGui") and g:FindFirstChild("Root") then
			for _, i in g:GetDescendants() do
				wire(i)
			end
			g.DescendantAdded:Connect(function(i)
				task.defer(wire, i)
			end)
			g:GetPropertyChangedSignal("Enabled"):Connect(function()
				wake(g)
			end)
		end
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	arrive()
	local bag = (where :: any).Backpack.Root.Bag
	bag.Find.Input:GetPropertyChangedSignal("Text"):Connect(function()
		filterBag(bag:GetAttribute("Kind") or "All")
	end)
	local first = (where :: any).Index.Root.Window.Content.Well.Scroll:GetChildren()
	for _, w in first do
		local duck = w.Name == "Peaceful Lake" and w:FindFirstChild("Duck")
		if duck then
			pick(duck)
		end
	end
	-- a prompt in the world with the attribute Open = "Sell" opens that window
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local name = prompt:GetAttribute("Open")
		if name then
			Live.open(name)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, busy)
		if busy then
			return
		end
		if input.KeyCode == Enum.KeyCode.B then
			Live.bag()
		elseif input.KeyCode == Enum.KeyCode.ButtonB then
			Live.close()
		end
	end)
end

return Live
