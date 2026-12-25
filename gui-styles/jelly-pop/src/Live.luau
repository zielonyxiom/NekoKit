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
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open" or "Close".
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Buy = nil :: ((any) -> ())?, -- the price button
	Claim = nil :: ((any) -> ())?,
	Sell = nil :: (({ any }) -> ())?, -- the chosen tiles
	Setting = nil :: ((string, any) -> ())?,
}

local holder: Instance
local open: any = nil -- the window that is open
local moving: { [any]: string } = {} -- things that turn, float or pulse
local blur: any

local function sound(name: string)
	if Live.on.Sound then
		Live.on.Sound(name)
	end
end

local function tween(i: Instance, seconds: number, goal: any, style: Enum.EasingStyle?, way: Enum.EasingDirection?)
	local t = TweenService:Create(
		i,
		TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out),
		goal
	)
	t:Play()
	return t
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

function Live.close()
	local g = open
	if not g then
		return
	end
	open = nil
	sound("Close")
	local win = g.Root.Window
	tween(blur, 0.15, { Size = 0 })
	tween(g.Dim, 0.15, { BackgroundTransparency = 1 })
	tween(win.Pop, 0.13, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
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
	sound("Open")
	g.Enabled = true
	g.Dim.BackgroundTransparency = 1
	g.Root.Window.Pop.Scale = 0.7
	tween(blur, 0.2, { Size = 14 })
	tween(g.Dim, 0.2, { BackgroundTransparency = 0.5 })
	tween(g.Root.Window.Pop, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = g.Root.Window:FindFirstChild("Close")
	end
end

local home: { [any]: UDim2 } = {}
local function slide(p: any, show: boolean)
	home[p] = home[p] or p.Position
	local side = p:GetAttribute("Slide")
	local away = home[p] + UDim2.fromOffset(side * 560, 0)
	if show then
		p.Visible, p.Position = true, away
		tween(p, 0.3, { Position = home[p] }, Enum.EasingStyle.Back)
	elseif p.Visible then
		tween(p, 0.18, { Position = away }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(
			function(state)
				if state == Enum.PlaybackState.Completed then
					p.Visible = false
				end
			end
		)
	end
	-- the buttons of that side make room, on a phone the numbers too
	if side < 0 then
		(holder :: any).Hud.Root.Stats.Visible = not (show and workspace.CurrentCamera.ViewportSize.Y < 520)
	end
	local group = (holder :: any).Hud.Root:FindFirstChild(if side < 0 then "Left" else "Right")
	home[group] = home[group] or group.Position
	tween(group, 0.2, { Position = home[group] + UDim2.fromOffset(if show then side * 260 else 0, 0) })
end

function Live.panel(name: string, show: boolean)
	local all = (holder :: any).Panels.Root
	local p = all:FindFirstChild(name)
	if show then
		for _, other in all:GetChildren() do
			if other ~= p and other:GetAttribute("Slide") == p:GetAttribute("Slide") and other.Visible then
				other.Visible = false
			end
		end
	end
	slide(p, show)
end

function Live.bag(show: boolean?)
	local root = (holder :: any).Backpack.Root
	local bag = root.Bag
	local on = if show == nil then not bag.Visible else show
	sound(if on then "Open" else "Close")
	bag.Visible = on
	for _, s in root.Hotbar:GetChildren() do
		if s:IsA("GuiObject") then
			s.Visible = on or s:FindFirstChild("Yarn") ~= nil
		end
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
			t.UIStroke.Color = if f == kind then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
		end
	end
	bag:SetAttribute("Kind", kind)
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
	t.Out.Color = if on then Color3.fromHex("C8FF3A") else Color3.new(0, 0, 0)
	t.Out.Thickness = if on then 5 else 3
	local tick = t:FindFirstChild("Tick")
	if on and not tick then
		Kit.picture(t, "Check", { 8, t.Size.Y.Offset - 48, 40, 40 }, { Name = "Tick", ZIndex = 6 })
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
	body.Total.Row.Sum.Text = "$" .. total
	Kit.recolor(body.Total.SellNow, if total > 0 then "Green" else "Grey")
end

local function sell(what: string, value: any)
	local body, tiles = sellParts()
	if what == "Tab" then
		for _, b in (holder :: any).Sell.Root.Window:GetChildren() do
			local tab = b:GetAttribute("SellTab")
			if tab then
				Kit.recolor(b, if tab == value then "Green" else "GreenOff")
			end
		end
		for _, t in tiles do
			t.Visible = t:GetAttribute("Kind") == value
			mark(t, false)
		end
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
			Kit.recolor(body.Well[name], if name == value then "Green" else "Grey")
		end
	end
	sum()
end

-- Shows the tapped pet of the book in the big box
local function pick(t: any)
	local show = (holder :: any).Index.Root.Window.Content.Show
	local r = (Look.Rarity :: any)[t:GetAttribute("Rarity")]
	local found = t:GetAttribute("Found")
	for _, other in (holder :: any).Index.Root.Window.Content.Well.Scroll:GetDescendants() do
		if other:GetAttribute("Pick") then
			other.Out.Color = if other == t then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
		end
	end
	local from = t.Picture
	show.Picture.Image, show.Picture.ImageRectOffset, show.Picture.ImageRectSize =
		from.Image, from.ImageRectOffset, from.ImageRectSize
	show.Picture.ImageColor3 = from.ImageColor3
	show.Picture.ImageTransparency = from.ImageTransparency
	show.Title.Text = if found then t.Name else "???"
	show.Rarity.Text = t:GetAttribute("Rarity")
	show.Rarity.UIGradient.Color = Kit.colors(r.Edge)
	show.Rate.Text = (if found then t:GetAttribute("Rate") else "???") .. "/s"
	show.UIStroke.UIGradient.Color = Kit.colors(r.Edge)
	show.Light.ImageColor3 = Color3.fromHex(r.Edge[1])
end

local function drag(bar: any)
	local held = false
	local function set(x: number)
		local v = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		bar:SetAttribute("Slider", v)
		bar.Full.Size = UDim2.fromScale(v, 1)
		bar.Knob.Position = UDim2.fromScale(v, 0.5)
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
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			held = false
		end
	end)
end

local function flip(b: any)
	local on = not b:GetAttribute("Toggle")
	b:SetAttribute("Toggle", on)
	b.State.Text = if on then "ON" else "OFF"
	b.Knob.UIGradient.Color = Kit.colors(if on then Kit.Knob.On else Kit.Knob.Off)
	tween(b.Knob, 0.16, { Position = UDim2.fromScale(if on then 0.735 else 0.265, 0.5) }, Enum.EasingStyle.Back)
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
		tween(
			(holder :: any).Shop.Root.Window.Content.Scroll,
			0.35,
			{ CanvasPosition = Vector2.new(0, get("Jump")) },
			Enum.EasingStyle.Quint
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
	elseif get("Price") and Live.on.Buy then
		Live.on.Buy(b)
	elseif get("Claim") and Live.on.Claim then
		Live.on.Claim(b)
	elseif get("SellNow") and Live.on.Sell then
		local chosen = {}
		local _, tiles = sellParts()
		for _, t in tiles do
			if t:GetAttribute("Select") then
				table.insert(chosen, t)
			end
		end
		Live.on.Sell(chosen)
	end
end

-- Makes one thing work. Called for everything on the screens, also for things added later.
local function wire(i: any)
	if i:GetAttribute("Spin") then
		moving[i] = "Spin"
	elseif i:GetAttribute("Pulse") then
		Kit.new("UIScale", { Name = "Beat" }, i)
		moving[i] = "Pulse"
	elseif i:GetAttribute("Bob") or i:GetAttribute("Nudge") then
		home[i] = i.Position
		moving[i] = if i:GetAttribute("Nudge") then "Nudge" else "Bob"
	end
	if not i:IsA("TextButton") then
		return
	end
	if i:GetAttribute("Slider") then
		drag(i)
		return
	end
	if i:GetAttribute("Press") then
		local scale = Kit.new("UIScale", { Name = "Touch" }, i)
		local over = false
		local function enter()
			over = true
			sound("Hover")
			tween(scale, 0.12, { Scale = 1.05 })
		end
		local function leave()
			over = false
			tween(scale, 0.14, { Scale = 1 })
		end
		i.MouseEnter:Connect(enter)
		i.MouseLeave:Connect(leave)
		i.SelectionGained:Connect(enter)
		i.SelectionLost:Connect(leave)
		i.MouseButton1Down:Connect(function()
			tween(scale, 0.07, { Scale = 0.92 })
		end)
		i.MouseButton1Up:Connect(function()
			tween(scale, 0.22, { Scale = if over then 1.05 else 1 }, Enum.EasingStyle.Back)
		end)
	end
	i.Activated:Connect(function()
		if i:GetAttribute("Press") or i:GetAttribute("Toggle") ~= nil then
			sound("Click")
		end
		act(i)
	end)
end

-- Is it on the screen? Things in a closed window don't have to move.
local function seen(i: any): boolean
	local g = i:FindFirstAncestorWhichIsA("ScreenGui")
	return g ~= nil and g.Enabled
end

function Live.start(where: Instance)
	holder = where
	blur = Kit.new("BlurEffect", { Name = "WindowBlur", Size = 0 }, Lighting)
	for _, g in where:GetChildren() do
		if g:IsA("ScreenGui") and g:FindFirstChild("Root") then
			for _, i in g:GetDescendants() do
				wire(i)
			end
			g.DescendantAdded:Connect(function(i)
				task.defer(wire, i)
			end)
			g.DescendantRemoving:Connect(function(i)
				moving[i], home[i] = nil, nil
			end)
		end
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	fit()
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
	RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		for i, how in moving do
			if not seen(i) then
				continue
			end
			if how == "Spin" then
				i.Rotation = (i.Rotation + i:GetAttribute("Spin") * dt) % 360
			elseif how == "Pulse" then
				i.Beat.Scale = 1 + 0.08 * math.max(0, math.sin(t * 5))
			elseif how == "Bob" then
				i.Position = home[i] + UDim2.fromOffset(0, math.sin(t * 2 + i:GetAttribute("Bob")) * 4)
			else
				i.Position = home[i] + UDim2.fromOffset(math.sin(t * 5) * 5, 0)
			end
		end
	end)
end

return Live
