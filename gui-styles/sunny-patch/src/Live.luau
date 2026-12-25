--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives money or items: a click only calls Live.on, your server decides.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open", "Close" or "No".
-- Upgrade, Item and Rebirth: when your server said yes, call Live.bought(hexagon), Live.got(row) or Live.reborn().
-- Without a function the example acts as if the server said yes.
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Go = nil :: ((string) -> ())?, -- the buttons at the top: Sell, Garden, Shop
	Buy = nil :: ((any) -> ())?, -- a Robux button, its attribute Price is the amount
	Gift = nil :: ((any) -> ())?, -- the purple button beside a price
	Upgrade = nil :: ((any, number) -> ())?, -- the hexagon and what it costs
	Item = nil :: ((any, number) -> ())?, -- the row in the item shop and its price
	Rebirth = nil :: (() -> ())?,
	Auto = nil :: ((boolean) -> ())?, -- Auto Sell on or off
	Slot = nil :: ((number) -> ())?,
}

local holder: any
local open: any = nil -- the window that is open
local loops: { [any]: { Tween } } = {} -- the endless motions of each screen
local home: { [any]: UDim2 } = {} -- where things rest that slide away
local blur: any
local layer: any -- on top of everything, for things that fly
local hovered: (() -> ())? = nil -- lets go of the button under the mouse
local slot = 0
local money = Demo.Money
local map: any = nil -- the upgrade tree that is shown
local dragged = false -- the finger moved the map, so it did not click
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

local function comma(n: number): string
	local s = string.reverse((string.gsub(string.reverse(tostring(math.floor(n + 0.5))), "(%d%d%d)", "%1,")))
	return (string.gsub(s, "^,", ""))
end

local function dollars(n: number): string
	return comma(n) .. "$"
end

local function clock(n: number): string
	return n // 60 .. "m " .. n % 60 .. "s"
end

local function find(i: Instance, name: string): any
	return i:FindFirstChild(name, true)
end

local function no(b: any)
	sound("No")
	Motion.shake(b)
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
			local at, size = g.AbsolutePosition, g.AbsoluteSize
			if not scroll then
				table.insert(list, g)
			else
				local from, till = scroll.AbsolutePosition, scroll.AbsolutePosition + scroll.AbsoluteSize
				if at.X < till.X and at.Y < till.Y and at.X + size.X > from.X and at.Y + size.Y > from.Y then
					table.insert(list, g)
				end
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
	local v = if camera then camera.ViewportSize else Vector2.new(1847, 1039)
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

-- The world gets soft behind a window. Behind the upgrades it stays sharp, there it is only dark.
local function lens(on: boolean, sharp: boolean?)
	local camera = workspace.CurrentCamera
	to(blur, 0.22, { Size = if on and not sharp then 16 else 0 })
	if camera then
		to(camera, 0.35, { FieldOfView = if on then 64 else 70 }, Ease.Quint)
	end
end

-- Hexagons pop in like a wave, the first one in the middle
local function wave(tree: any, wait: number)
	for _, hex in tree:GetChildren() do
		if hex:GetAttribute("Hex") then
			local p = hex.Position
			Motion.pop(hex, wait + Vector2.new(p.X.Offset, p.Y.Offset).Magnitude * 0.0005, 0.2)
		end
	end
end

-- Shows the upgrade tree of this name: "Main", or the name of an orange hexagon
function Live.map(name: string)
	local win = holder.Upgrades.Root.Window
	local new = win:FindFirstChild(name) :: any
	if not new or new == map then
		return
	end
	if map then
		map.Visible = false
	end
	map = new
	map.Position = rest(map)
	map.Visible = true
	win.Close.Words.Text = if name == "Main" then "CLOSE" else "BACK"
	Motion.bump(win.Close, 1.1)
	wave(map, 0)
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

-- What happens when another one of a set is picked
local picked: { [string]: (any, string) -> () } = {
	Page = function(win, value)
		local page = find(win, "Page" .. value)
		for _, p in page.Parent:GetChildren() do
			if string.sub(p.Name, 1, 4) == "Page" then
				p.Visible = p == page
			end
		end
		Motion.cascade(parts(page), 0)
		local all = page:GetAttribute("All")
		if all then -- the index counts what you found
			local found, row = page:GetAttribute("Found"), find(win, "Found")
			row.Words.Text = `{value} Discovered:  {found}/{all}`
			row.Percent.Text = `({math.floor(found / all * 100)}%)`
			local full, size = find(win, "Way").Full, UDim2.new(found / all, 0, 0, 22)
			full:SetAttribute("Goal", size)
			to(full, 0.5, { Size = size }, Ease.Quint)
		end
	end,
	Tab = function(win, value)
		for _, tile in win:GetDescendants() do
			local group = tile:GetAttribute("Group")
			if group then
				(tile :: any).Visible = value == "All" or group == value
			end
		end
		task.defer(function() -- the grid has to move them first
			Motion.cascade(parts(win.Frame), 0)
		end)
	end,
	Shade = function(win, value)
		for _, tile in win:GetDescendants() do
			if tile:GetAttribute("Found") == true and tile:IsA("TextButton") then
				to((tile :: any).Picture, 0.25, { ImageColor3 = Color3.fromHex(value) })
			end
		end
	end,
}

local function choose(hit: any)
	local set, value = hit:GetAttribute("Choice"), hit:GetAttribute("Value")
	for _, other in hit.Parent:GetChildren() do
		if other:GetAttribute("Choice") == set then
			to(other.Choice, 0.15, { Color = if other == hit then Color3.new(1, 1, 1) else Color3.new(0, 0, 0) })
		end
	end
	picked[set](hit:FindFirstAncestor("Window"), value)
end

function Live.page(name: string, value: string)
	for _, hit in holder[name]:GetDescendants() do
		if hit:GetAttribute("Choice") == "Page" and hit:GetAttribute("Value") == value then
			choose(hit)
		end
	end
end

-- page: which side tab, for example Live.open("Index", "Pets")
function Live.open(name: string, page: string?)
	local g = holder:FindFirstChild(name) :: any
	if not g or not g:GetAttribute("Window") then
		return
	end
	if open == g then
		if page then
			Live.page(name, page)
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
	local tree = name == "Upgrades"
	lens(true, tree)
	g.Enabled = true
	if page then
		Live.page(name, page)
	end
	local win = g.Root.Window
	win.Pop.Scale = 1
	local list = parts(win)
	win.Pop.Scale = if tree then 0.85 else 0.55
	win.Position = rest(win) + UDim2.fromOffset(0, 70)
	g.Dim.BackgroundTransparency = 1
	to(g.Dim, 0.22, { BackgroundTransparency = g:GetAttribute("Dark") })
	to(win, 0.3, { Position = rest(win) }, Ease.Quint)
	to(win.Pop, 0.36, { Scale = 1 }, Ease.Back)
	local close = find(win, "Close")
	Motion.pop(close, 0.18)
	if tree then
		map = nil
		for _, i in win:GetChildren() do
			if i:GetAttribute("Map") then
				i.Visible = false
			end
		end
		Live.map("Main")
	else
		Motion.cascade(list, 0.1)
		local full = find(win, "Full")
		if full then -- bars fill up
			local size = if name == "Rebirth" then Live.need() else full:GetAttribute("Goal") or full.Size
			full:SetAttribute("Goal", size)
			full.Size = UDim2.new(0, 0, 0, full.Size.Y.Offset)
			to(full, 0.6, { Size = size }, Ease.Quint, Way.Out, 0.3)
		end
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = if tree then map:FindFirstChildWhichIsA("TextButton") else close
	end
end

-- How long the bar in the rebirth window has to be
function Live.need(): UDim2
	return UDim2.new(math.clamp(money / Demo.Rebirth.Need, 0.092, 1), 0, 0, 36)
end

-- Sets the money. Every price, the upgrades and the rebirth follow.
function Live.money(amount: number)
	money = amount
	Motion.count(holder.Hud.Root.Info.Money, amount, dollars)
	local need = Demo.Rebirth.Need
	local win = holder.Rebirth.Root.Window
	find(win, "Count").Text = `${comma(amount)} / ${comma(need)}`
	to(find(win, "Full"), 0.4, { Size = Live.need() }, Ease.Quint)
	local go = win.Frame.Rebirth
	local ready = amount >= need
	if go:GetAttribute("Rebirth") ~= ready then
		go:SetAttribute("Rebirth", ready)
		Motion.recolor(go, if ready then Look.Button.Green.Fill else Look.Button.Dim.Fill)
		to(go.Words, 0.2, { TextColor3 = if ready then Color3.new(1, 1, 1) else Color3.fromHex("8C968A") })
	end
	local can = 0
	for _, hex in holder.Upgrades:GetDescendants() do
		local cost = hex:GetAttribute("Cost")
		if cost and hex:GetAttribute("Hex") == "Buy" then
			local rich = cost <= amount
			can += if rich then 1 else 0
			(hex :: any).Price.UIGradient.Color = Kit.colors(if rich then Look.Text.Gold else Look.Text.Red);
			(hex :: any).Far.Visible = rich
		end
	end
	local badge = holder.Hud.Root.Side.Upgrades.Badge
	badge.Words.Text = tostring(can)
	badge.Visible = can > 0
end

-- Dollars fly from a thing to your money
function Live.earn(from: any, amount: number)
	local goal = money + amount
	Motion.fly(layer, from, holder.Hud.Root.Info.Pumpkins, "Dollar", 10, function()
		Live.money(goal)
	end)
end

-- This upgrade is yours: it turns blue and the hidden ones beside it can be bought now
function Live.bought(hex: any)
	Live.money(money - hex:GetAttribute("Cost"))
	hex:SetAttribute("Hex", "Done")
	Motion.recolor(hex.Body, Look.Hex.Done.Fill)
	to(hex.Rim, 0.2, { ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = 0 })
	to(hex.Body, 0.2, { ImageTransparency = 0 })
	hex.ZIndex = 3
	hex.Far:Destroy()
	hex.Price:Destroy()
	Motion.bump(hex, 1.3)
	Motion.bump(hex.Picture, 1.5)
	local ring = Kit.picture(hex, "HexLine", { 68, 59, 150, 150 }, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9 })
	to(ring, 0.5, { Size = UDim2.fromOffset(330, 330), ImageTransparency = 1 }).Completed:Once(function()
		ring:Destroy()
	end)
	for _, other in hex.Parent:GetChildren() do
		local p = other.Position - hex.Position
		if other:GetAttribute("Hex") == "Hidden" and Vector2.new(p.X.Offset, p.Y.Offset).Magnitude < 130 then
			local cost, icon = other:GetAttribute("Cost"), other:GetAttribute("Icon")
			local new = Kit.hexagon(hex.Parent, other.Name, other.Position.X.Offset, other.Position.Y.Offset, {
				Kind = "Buy",
				Picture = icon,
				Price = if cost >= 1e6 then cost / 1e6 .. "m$" else cost / 1e3 .. "k$",
				Rich = cost <= money,
				Clock = icon == "HatWell",
			})
			new:SetAttribute("Cost", cost)
			new:SetAttribute("Icon", icon)
			other:Destroy()
			Motion.pop(new, 0.25)
		end
	end
	Live.money(money) -- counts the new ones for the red dot
end

-- This item is yours: one less in stock
function Live.got(row: any)
	local left = row:GetAttribute("Stock") - 1
	row:SetAttribute("Stock", left)
	row.Left.Text = if left > 0 then left .. " in stock" else "Sold out"
	row.Left.TextColor3 = if left > 0 then Color3.new(1, 1, 1) else Color3.fromHex("FF5A4A")
	Live.money(money - row:GetAttribute("Item"))
	Motion.flash(row)
	Motion.bump(row.Picture, 1.35)
	Motion.bump(row.Left, 1.2)
end

-- The rebirth is done: money starts again
function Live.reborn()
	Live.money(0)
	Live.close()
	Motion.bump(holder.Hud.Root.Side.Rebirth, 1.4)
end

local function pick(n: number)
	local bar = holder.Hud.Root.Bar
	local b = bar:FindFirstChild(tostring(n))
	if not b then
		return
	end
	slot = if slot == n then 0 else n
	for _, s in bar:GetChildren() do
		local on = s.Name == tostring(slot)
		to(s.UIStroke, 0.15, { Transparency = if on then 0 else 1 })
		to(s, 0.2, { Position = rest(s) - UDim2.fromOffset(0, if on then 8 else 0) }, Ease.Back)
	end
	if slot > 0 then
		Motion.bump(b.Picture, 1.25)
	end
	if Live.on.Slot then
		Live.on.Slot(slot)
	end
end

local turning: Tween? = nil
local function auto(b: any)
	local on = not b:GetAttribute("Auto")
	b:SetAttribute("Auto", on)
	local ring = b.Picture.Ring
	turning = turning or Motion.Loops.Spin(ring, 140)
	local t = turning :: Tween
	if on then
		t:Play()
	else
		t:Pause()
	end
	to(b.Badge, 0.2, { BackgroundColor3 = Color3.fromHex(if on then "2CE000" else "E8000C") })
	Motion.bump(b.Picture, 1.2)
	if Live.on.Auto then
		Live.on.Auto(on)
	end
end

local function go(b: any, name: string)
	if Live.on.Go then
		Live.on.Go(name)
	elseif name == "Sell" then
		Live.earn(b, 25000)
	elseif name == "Shop" then
		Live.open("Items")
	end
end

local function hexagon(hex: any)
	local kind, cost = hex:GetAttribute("Hex"), hex:GetAttribute("Cost")
	if kind == "Group" then
		hex.Badge.Visible = false
		Live.map(hex.Name)
	elseif kind == "Buy" and cost and cost <= money then
		(Live.on.Upgrade or Live.bought)(hex, cost)
	elseif kind ~= "Done" then
		no(hex)
	end
end

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Hex") then
		hexagon(b)
	elseif get("Open") then
		Live.open(get("Open"), get("Page"))
	elseif get("Close") then
		if map and open == holder.Upgrades and map.Name ~= "Main" then
			Live.map("Main")
		else
			Live.close()
		end
	elseif get("Choice") then
		choose(b)
	elseif get("Go") then
		go(b, get("Go"))
	elseif get("Slot") then
		pick(get("Slot"))
	elseif get("Auto") ~= nil then
		auto(b)
	elseif get("Item") then
		if get("Stock") < 1 or get("Item") > money then
			no(b.Cost)
			Motion.bump(b.Cost, 1.15)
		else
			(Live.on.Item or Live.got)(b, get("Item"))
		end
	elseif get("Rebirth") ~= nil then
		if get("Rebirth") then
			(Live.on.Rebirth or Live.reborn)()
		else
			no(b)
			Motion.bump(find(open, "Progress"), 1.06)
		end
	elseif get("Price") then
		if Live.on.Buy then
			Live.on.Buy(b)
		end
	elseif get("Gift") and Live.on.Gift then
		Live.on.Gift(b)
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
			end)
			if g.Enabled then
				t:Play()
			end
		end
	end
	if not i:IsA("TextButton") then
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
			to(scale, 0.16, { Scale = 1.06 }, Ease.Back)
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
			to(scale, 0.3, { Scale = if over then 1.06 else 1 }, Ease.Back)
		end)
	end
	i.Activated:Connect(function()
		if dragged then
			return
		end
		if i:GetAttribute("Press") then
			sound("Click")
			if i.BackgroundTransparency < 1 then
				Motion.flash(i)
			end
		end
		act(i)
	end)
end

-- Drag the upgrade tree with a finger or the mouse. It can't leave the screen.
local function drag()
	local from: Vector3?
	local at = UDim2.new()
	local function move(p: UDim2, seconds: number)
		local low, high = Vector2.zero, Vector2.zero
		for _, hex in map:GetChildren() do
			local o = hex.Position
			low = Vector2.new(math.min(low.X, o.X.Offset), math.min(low.Y, o.Y.Offset))
			high = Vector2.new(math.max(high.X, o.X.Offset), math.max(high.Y, o.Y.Offset))
		end
		local x, y = math.clamp(p.X.Offset, -high.X, -low.X), math.clamp(p.Y.Offset, -high.Y, -low.Y)
		to(map, seconds, { Position = UDim2.new(0.5, x, 0.5, y) }, Ease.Quint)
	end
	local function ours(): boolean
		return open ~= nil and open == holder.Upgrades and map ~= nil
	end
	UserInputService.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			dragged = false
			if ours() then
				from, at = input.Position, map.Position
			end
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		local kind = input.UserInputType
		if not ours() then
			from = nil
		elseif kind == Enum.UserInputType.MouseWheel then
			move(map.Position + UDim2.fromOffset(0, input.Position.Z * 90), 0.25)
		elseif from and (kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.Touch) then
			local way = input.Position - from
			if dragged or way.Magnitude > 10 then
				dragged = true
				local s = open.Root.Fit.Scale
				move(at + UDim2.fromOffset(way.X / s, way.Y / s), 0.12)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			from = nil
			task.defer(function() -- the button under the finger asks first
				dragged = false
			end)
		end
	end)
end

-- The clocks of the example. In your game the server knows the time: call Live.day and Live.event yourself.
local night = false
function Live.day(left: number, long: number, dark: boolean)
	local day = holder.Hud.Root.Day
	day.Left.Text = clock(left)
	to(day.Full, 1, { Size = UDim2.fromScale(left / long, 1) }, Ease.Linear)
	if dark ~= night then
		night = dark
		Motion.blend(day.Full.UIGradient, if dark then { "8AA0FF", "4A5CE0" } else { "FFC81E", "FF9A00" }, 0.6)
		local Images = require(script.Parent.Images)
		Images.set(day.Full.Star, if dark then "MoonDay" else "Sun")
		Motion.bump(day.Full.Star, 1.8)
	end
end

function Live.event(name: string, left: number)
	holder.Hud.Root.Info.Event.Next.Text = `{name} in {clock(left)}`
end

local function tick()
	local day, event, stock = Demo.Day.Left, Demo.Event.Left, Demo.Restock.Left
	local dark = false
	while holder.Parent do
		task.wait(1)
		day -= 1
		if day < 0 then
			dark = not dark
			day = if dark then Demo.Day.Night else Demo.Day.Long
		end
		event = if event > 0 then event - 1 else Demo.Event.Left
		stock = if stock > 0 then stock - 1 else 300
		Live.day(day, if dark then Demo.Day.Night else Demo.Day.Long, dark)
		Live.event(Demo.Event.Name, event)
		holder.Items.Root.Window.Left.Text = string.format("Restocks in: %02d:%02d", stock // 60, stock % 60)
	end
end

-- The HUD comes in from the edges when the game starts
local function arrive()
	local hud = holder.Hud.Root
	for name, from in
		{
			Top = Vector2.new(0, -120),
			Day = Vector2.new(0, -180),
			Side = Vector2.new(300, 0),
			Info = Vector2.new(-720, 0),
			Boost = Vector2.new(-420, 0),
			Bar = Vector2.new(0, 140),
		}
	do
		local group = hud[name]
		local at = rest(group)
		group.Position = at + UDim2.fromOffset(from.X, from.Y)
		to(group, 0.6, { Position = at }, Ease.Back, Way.Out, 0.3)
	end
end

local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2 }

function Live.start(where: Instance)
	holder = where
	blur = Kit.new("BlurEffect", { Name = "WindowBlur", Size = 0 }, Lighting)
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
	drag()
	Live.money(money)
	task.spawn(tick)
	-- a prompt in the world with the attribute Open = "Items" opens that window
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local name = prompt:GetAttribute("Open")
		if name then
			Live.open(name)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, busy)
		if busy or not holder.Hud.Enabled then
			return
		end
		if KEYS[input.KeyCode] then
			pick(KEYS[input.KeyCode])
		elseif input.KeyCode == Enum.KeyCode.ButtonB then
			Live.close()
		end
	end)
end

return Live
