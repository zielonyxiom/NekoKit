--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live: brings the screens to life. It looks for attributes, so a screen you build yourself works the same way.
-- Nothing here gives money or items: a claim or purchase only calls Live.on, your server decides.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local Motion = require(script.Parent.Motion)

local Live = {}

-- Set these in your game. Sound gets "Hover", "Click", "Open", "Close" or "No".
-- Claim and Take: when your server said yes, call Live.claimed(day) or Live.taken(card, price).
-- Without a function the example acts as if the server said yes.
Live.on = {
	Sound = nil :: ((string) -> ())?,
	Buy = nil :: ((any) -> ())?, -- a price button, its attribute Price is the amount
	Gift = nil :: ((any) -> ())?, -- the golden button beside a price
	Claim = nil :: ((number) -> ())?, -- the day
	Take = nil :: ((any, number) -> ())?, -- card of the event and its price
	Crate = nil :: (() -> ())?,
	Look = nil :: (() -> ())?, -- the eye on the egg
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
local toasts = 0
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

local function number(label: any): number
	return tonumber((string.gsub(label.Text, "%D", ""))) or 0
end

-- What pops in when this opens: only things that are on the screen right now
local function parts(i: Instance): { any }
	local list = {}
	for _, d in i:GetDescendants() do
		if d:GetAttribute("Appear") then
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
	local v = if camera then camera.ViewportSize else Vector2.new(1872, 1032)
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

local function lens(on: boolean)
	local camera = workspace.CurrentCamera
	to(blur, 0.22, { Size = if on then 16 else 0 })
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

local function find(i: Instance, name: string): any
	return i:FindFirstChild(name, true)
end

function Live.jump(where: number)
	local scroll = find(holder.Store, "Scroll")
	to(scroll, 0.45, { CanvasPosition = Vector2.new(0, where * holder.Store.Root.Fit.Scale) }, Ease.Quint).Completed:Once(
		function()
			Motion.cascade(parts(scroll), 0)
		end
	)
end

function Live.open(name: string, where: number?)
	local g = holder:FindFirstChild(name) :: any
	if not g or not g:GetAttribute("Window") then
		return
	end
	if open == g then
		if where then
			Live.jump(where)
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
	lens(true)
	g.Enabled = true
	local win = g.Root.Window
	if where then
		find(g, "Scroll").CanvasPosition = Vector2.new(0, where * g.Root.Fit.Scale)
	end
	win.Pop.Scale = 1
	local list = parts(win)
	win.Pop.Scale = 0.55
	win.Position = rest(win) + UDim2.fromOffset(0, 70)
	g.Dim.BackgroundTransparency = 1
	to(g.Dim, 0.22, { BackgroundTransparency = 0.45 })
	to(win, 0.3, { Position = rest(win) }, Ease.Quint)
	to(win.Pop, 0.36, { Scale = 1 }, Ease.Back)
	local close = find(win, "Close")
	Motion.pop(close, 0.18)
	Motion.shake(close)
	Motion.cascade(list, 0.1)
	if name == "Login" then -- the green bar fills up to today
		local full = find(win, "Full")
		local size = full.Size
		full.Size = UDim2.fromScale(0, 1)
		to(full, 0.6, { Size = size }, Ease.Quint, Way.Out, 0.35)
	elseif name == "Enchants" then
		local index = win.Index
		index.Position = rest(index) - UDim2.fromOffset(160, 0)
		to(index, 0.45, { Position = rest(index) }, Ease.Back, Way.Out, 0.12)
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = close
	end
end

-- The cyan line at the top: Live.toast("You can now afford the Clover Rod!")
function Live.toast(text: string)
	local t = holder.Hud.Root.Toast
	toasts += 1
	local mine = toasts
	t.Words.Text = text
	t.Visible = true
	t.Position = rest(t) - UDim2.fromOffset(0, 140)
	to(t, 0.45, { Position = rest(t) }, Ease.Back)
	Motion.pop(t, 0, 0.7)
	task.delay(5, function()
		if mine == toasts then
			to(t, 0.3, { Position = rest(t) - UDim2.fromOffset(0, 140) }, Ease.Quad, Way.In).Completed:Once(
				function(state)
					if mine == toasts and state == Enum.PlaybackState.Completed then
						t.Visible = false
					end
				end
			)
		end
	end)
end

-- Sets the coins of the HUD, they run to the new number
function Live.coins(amount: number)
	Motion.count(holder.Hud.Root.Info.Coins, amount, comma)
end

-- The present of this day is yours: its picture flies to the coins and the button turns grey
function Live.claimed(day: number)
	local win = holder.Login.Root.Window
	local claim = win.Claim
	local card = find(win, "Day" .. day)
	claim:SetAttribute("Claim", nil)
	claim.Words.Text = "Claimed!"
	claim.Words.TextSize *= 0.86
	Motion.recolor(claim, "Grey")
	Motion.bump(claim, 1.15)
	Motion.flash(card)
	Motion.bump(card, 0.88)
	Motion.bump(find(win, "Stop" .. day), 1.5)
	Motion.bump(win.Streak, 1.2)
	local veil = Kit.box(card, { 0, 0, 0, 0 }, {
		Name = "Veil",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.new(0, 0, 0),
		ZIndex = 8,
	})
	Kit.round(veil, 8)
	to(veil, 0.25, { BackgroundTransparency = 0.45 })
	local size = card.Size.X.Offset
	local tick =
		Kit.picture(veil, "Check", { size * 0.22, card.Size.Y.Offset * 0.5 - size * 0.28, size * 0.56, size * 0.56 })
	Motion.pop(tick, 0.15)
	local picture = card.Picture:GetAttribute("Picture")
	if picture == "Coin" or picture == "Coins" then
		local info = holder.Hud.Root.Info
		local all = number(info.Coins) + number(card.Amount)
		Motion.fly(layer, card.Picture, info.Icon, "Coin", 10, function()
			Live.coins(all)
		end)
	end
end

-- The reward of a card of the event is yours: the ornaments count down and the next card opens
function Live.taken(card: any, price: number)
	local win = holder.Event.Root.Window
	local count = win.Purse.Count
	Motion.count(count, number(count) - price, comma)
	Motion.shake(win.Purse.Icon)
	local take = card.Take
	take:SetAttribute("Take", nil)
	take.Words.Text = "OWNED"
	Motion.recolor(take, "Grey")
	Motion.flash(card)
	Motion.bump(card, 0.9)
	Motion.bump(card.Picture, 1.4)
	local following = card.Parent:FindFirstChild("Reward" .. (card:GetAttribute("Reward") + 1))
	if following and following.Veil.Visible then
		local veil = following.Veil
		task.delay(0.45, function()
			for _, d in veil:GetChildren() do
				if d:IsA("GuiObject") then
					to(Motion.scale(d), 0.2, { Scale = 0.01 }, Ease.Back, Way.In)
				end
			end
			to(veil, 0.35, { BackgroundTransparency = 1 }).Completed:Once(function()
				veil.Visible = false
			end)
			Motion.bump(following, 0.9)
			local scroll = card.Parent
			local x = following.Position.X.Offset - scroll.Size.X.Offset / 2
			to(
				scroll,
				0.5,
				{ CanvasPosition = Vector2.new(math.max(0, x) * holder.Event.Root.Fit.Scale, 0) },
				Ease.Quint
			)
		end)
	end
end

local function no(b: any)
	sound("No")
	Motion.shake(b)
end

local function pick(n: number)
	local bar = holder.Hud.Root.Bar
	local b = bar:FindFirstChild(tostring(n))
	if not b then
		return
	end
	slot = if slot == n then 0 else n
	for i = 1, 3 do
		local s = bar:FindFirstChild(tostring(i))
		local on = i == slot
		to(s.Edge.UIStroke, 0.15, { Color = Color3.fromHex(if on then "FFFFFF" else "43474C") })
		to(s, 0.2, { Position = rest(s) - UDim2.fromOffset(0, if on then 8 else 0) }, Ease.Back)
	end
	if slot > 0 then
		Motion.bump(b.Picture, 1.25)
	end
	if n == 1 and bar.Arrow.Visible then -- it has shown what it wanted to show
		to(bar.Arrow, 0.2, { ImageTransparency = 1 })
		to(bar.Heat, 0.3, { ImageTransparency = 1 }).Completed:Once(function()
			bar.Arrow.Visible, bar.Heat.Visible = false, false
		end)
	end
	if Live.on.Slot then
		Live.on.Slot(slot)
	end
end

local function more(b: any)
	local on = not b:GetAttribute("Shown")
	b:SetAttribute("Shown", on)
	b.Words.Text = if on then "Less" else "More"
	local n = 0
	for _, t in b.Parent:GetChildren() do
		if t.Name == "Tip" then
			t.Visible = on
			if on then
				Motion.pop(t, n * 0.04)
				n += 1
			end
		end
	end
end

local function act(b: any)
	local get = function(name: string): any
		return b:GetAttribute(name)
	end
	if get("Open") then
		Live.open(get("Open"), get("Jump"))
	elseif get("Close") then
		Live.close()
	elseif get("Jump") then
		Live.jump(get("Jump"))
	elseif get("Slot") then
		pick(get("Slot"))
	elseif get("More") then
		more(b)
	elseif get("Claim") then
		(Live.on.Claim or Live.claimed)(get("Claim"))
	elseif b.Name == "Claim" then
		no(b)
	elseif get("Take") then
		local win = holder.Event.Root.Window
		if number(win.Purse.Count) < get("Take") then
			no(b)
			Motion.bump(win.Purse, 1.12)
		else
			(Live.on.Take or Live.taken)(b.Parent, get("Take"))
		end
	elseif b.Name == "Take" then
		no(b)
	elseif get("Price") then
		if Live.on.Buy then
			Live.on.Buy(b)
		end
	elseif get("Gift") and Live.on.Gift then
		Live.on.Gift(b)
	elseif get("Crate") and Live.on.Crate then
		Live.on.Crate()
	elseif get("Look") and Live.on.Look then
		Live.on.Look()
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
				to(picture, 0.2, { Rotation = if i:GetAttribute("Close") then 90 else -8 }, Ease.Back)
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
		if i:GetAttribute("Press") then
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
	local hud = holder.Hud.Root
	for name, from in
		{
			Basket = Vector2.new(0, -120),
			Quest = Vector2.new(460, 0),
			Event = Vector2.new(260, 0),
			Info = Vector2.new(-360, 0),
			Bar = Vector2.new(0, 240),
		}
	do
		local group = hud[name]
		local at = rest(group)
		group.Position = at + UDim2.fromOffset(from.X, from.Y)
		to(group, 0.6, { Position = at }, Ease.Back, Way.Out, 0.3)
	end
	hud.Toast.Visible = false
	task.delay(1.2, Live.toast, hud.Toast.Words.Text)
end

local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }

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
	-- a prompt in the world with the attribute Open = "Luck" opens that window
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
