-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- play: a small Roblox that runs without Studio. Time is not real, a second takes a moment.
-- It comes after shim.luau and before the modules, see play.mjs.
local NOW, DT = 0, 1 / 30
local W, H = VIEW[1], VIEW[2]
local ERR: { string } = {}
local function fail(text)
	table.insert(ERR, text)
	OUT("err", text)
end

-- threads and time
local queue = {}
local function resume(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then
		fail(tostring(e) .. "\n" .. debug.traceback(co))
	end
end
local function later(t, co, args)
	local job = { t = NOW + t, co = co, args = args or {}, at = NOW }
	table.insert(queue, job)
	return job
end
local function thread(f)
	return if type(f) == "thread" then f else coroutine.create(f)
end
local task = {
	wait = function(t)
		later(math.max(t or 0, DT), coroutine.running())
		return coroutine.yield()
	end,
	spawn = function(f, ...)
		local co = thread(f)
		resume(co, ...)
		return co
	end,
	defer = function(f, ...)
		local co = thread(f)
		later(0, co, { ... })
		return co
	end,
	delay = function(t, f, ...)
		local co = thread(f)
		later(t, co, { ... })
		return co
	end,
	cancel = function(co)
		for n = #queue, 1, -1 do
			if queue[n].co == co then
				table.remove(queue, n)
			end
		end
	end,
}

-- signals
local function signal()
	local s = { list = {} }
	function s:Connect(f)
		assert(type(f) == "function", "Connect needs a function")
		local c = { f = f, Connected = true }
		function c:Disconnect()
			c.Connected = false
			local at = table.find(s.list, c)
			if at then
				table.remove(s.list, at)
			end
		end
		table.insert(s.list, c)
		return c
	end
	function s:Once(f)
		local c
		c = s:Connect(function(...)
			c:Disconnect()
			f(...)
		end)
		return c
	end
	function s:Wait()
		local co = coroutine.running()
		s:Once(function(...)
			resume(co, ...)
		end)
		return coroutine.yield()
	end
	function s:Fire(...)
		for _, c in table.clone(s.list) do
			if c.Connected then
				task.spawn(c.f, ...)
			end
		end
	end
	return s
end

-- what each class can do, from the list Roblox publishes
local function member(class, name)
	local c = API[class]
	while c do
		if c.m[name] then
			return c.m[name]
		end
		c = API[c.s]
	end
	return nil
end
local function isa(class, what)
	local c = class
	while c do
		if c == what then
			return true
		end
		c = API[c] and API[c].s
	end
	return false
end
Enum = setmetatable({}, {
	__index = function(_, a)
		local list = ENUMS[a]
		if not list then
			error("Enum." .. a .. " does not exist", 2)
		end
		return setmetatable({}, {
			__index = function(_, b)
				if not list[b] then
					error(`Enum.{a}.{b} does not exist`, 2)
				end
				ENUMS["#" .. a .. b] = ENUMS["#" .. a .. b] or { k = "e", Name = b, EnumType = a }
				return ENUMS["#" .. a .. b]
			end,
		})
	end,
})

local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local FIRST = {
	Visible = true,
	Enabled = true,
	Rotation = 0,
	BackgroundTransparency = 0,
	ImageTransparency = 0,
	TextTransparency = 0,
	TextStrokeTransparency = 1,
	Transparency = 0,
	Scale = 1,
	ZIndex = 1,
	LayoutOrder = 0,
	Text = "",
	TextColor3 = black,
	ImageColor3 = white,
	BackgroundColor3 = white,
	Color = white,
	Value = 0,
	AnchorPoint = Vector2.zero,
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0, 0, 0, 0),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	CanvasPosition = Vector2.zero,
	Active = false,
	Interactable = true,
	ClipsDescendants = false,
	TextSize = 14,
	DisplayOrder = 0,
	Offset = Vector2.zero,
	FieldOfView = 70,
}

local sigs = setmetatable({}, { __mode = "k" })
local function sig(i, name)
	sigs[i] = sigs[i] or {}
	sigs[i][name] = sigs[i][name] or signal()
	return sigs[i][name]
end
local function fire(i, name, ...)
	if sigs[i] and sigs[i][name] then
		sigs[i][name]:Fire(...)
	end
end

local place -- where a thing is on the screen
function M.IsA(s, c)
	return isa(s._c, c)
end
function M.GetPropertyChangedSignal(s, k)
	assert(member(s._c, k), `{s._c}.{k} does not exist`)
	return sig(s, "." .. k)
end
function M.GetAttributeChangedSignal(s, k)
	return sig(s, "@" .. k)
end
function M.SetAttribute(s, k, v)
	assert(not (type(v) == "table" and v._c), "an attribute can't be an Instance")
	s._a[k] = v
	fire(s, "@" .. k)
end
function M.FindFirstChild(s, n, deep)
	assert(type(n) == "string", "FindFirstChild needs a name, got " .. type(n))
	for _, c in s._ch do
		if c._p.Name == n then
			return c
		end
	end
	if deep then
		for _, c in s._ch do
			local d = M.FindFirstChild(c, n, true)
			if d then
				return d
			end
		end
	end
	return nil
end
function M.WaitForChild(s, n)
	local c = M.FindFirstChild(s, n)
	if not c then
		error("Infinite yield possible on " .. n)
	end
	return c
end
function M.FindFirstChildOfClass(s, n)
	for _, c in s._ch do
		if c._c == n then
			return c
		end
	end
	return nil
end
function M.FindFirstChildWhichIsA(s, n)
	for _, c in s._ch do
		if isa(c._c, n) then
			return c
		end
	end
	return nil
end
function M.FindFirstAncestor(s, n)
	local p = s._p.Parent
	while p and p._p.Name ~= n do
		p = p._p.Parent
	end
	return p
end
function M.FindFirstAncestorWhichIsA(s, n)
	local p = s._p.Parent
	while p and not isa(p._c, n) do
		p = p._p.Parent
	end
	return p
end
function M.IsDescendantOf(s, o)
	local p = s._p.Parent
	while p do
		if p == o then
			return true
		end
		p = p._p.Parent
	end
	return false
end
function M.ClearAllChildren(s)
	for _, c in table.clone(s._ch) do
		c:Destroy()
	end
end
function M.Destroy(s)
	if s._dead then
		return
	end
	fire(s, "Destroying")
	for _, c in table.clone(s._ch) do
		M.Destroy(c)
	end
	IM.__newindex(s, "Parent", nil)
	rawset(s, "_dead", true)
end
local old = Instance.new
Instance.new = function(c, p)
	assert(API[c], "there is no class " .. tostring(c))
	local i = old(c)
	if p then
		i.Parent = p
	end
	return i
end
function M.Clone(s)
	local i = old(s._c)
	for k, v in s._p do
		if k ~= "Parent" then
			i._p[k] = v
		end
	end
	for k, v in s._a do
		i._a[k] = v
	end
	for _, c in s._ch do
		M.Clone(c).Parent = i
	end
	return i
end
IM.__index = function(s, k)
	if M[k] then
		return M[k]
	end
	local v = s._p[k]
	if v ~= nil then
		return v
	end
	if k == "Parent" or k == "_dead" or k == "SelectedObject" or k == "Adornee" or k == "Character" then
		return nil
	elseif k == "AbsolutePosition" or k == "AbsoluteSize" then
		local x, y, w, h = place(s)
		return if k == "AbsolutePosition" then Vector2.new(x, y) else Vector2.new(w, h)
	end
	local kind = member(s._c, k)
	if kind == "Event" then
		return sig(s, k)
	elseif kind == "Property" and FIRST[k] ~= nil then
		return FIRST[k]
	end
	local c = M.FindFirstChild(s, k)
	if c then
		return c
	end
	if kind == "Property" then
		error(`play.luau knows no first value for {s._c}.{k}`, 2)
	end
	error(`{k} is not a valid member of {s._c} "{s._p.Name}"{if s._dead then " (destroyed)" else ""}`, 2)
end
local KIND = {
	Position = "u2",
	Size = "u2",
	CanvasSize = "u2",
	TextColor3 = "c",
	ImageColor3 = "c",
	BackgroundColor3 = "c",
	AnchorPoint = "v",
	ImageRectOffset = "v",
	ImageRectSize = "v",
}
IM.__newindex = function(s, k, v)
	if k == "Parent" then
		if s._dead and v then
			error("The Parent property is locked, " .. s._p.Name .. " was destroyed", 2)
		end
		local o = s._p.Parent
		if o then
			table.remove(o._ch, table.find(o._ch, s))
		end
		s._p.Parent = v
		if v then
			assert(v._ch, "the parent is no Instance")
			table.insert(v._ch, s)
			local p = v
			while p do
				if sigs[p] and sigs[p].DescendantAdded then
					fire(p, "DescendantAdded", s)
					for _, d in M.GetDescendants(s) do
						fire(p, "DescendantAdded", d)
					end
				end
				p = p._p.Parent
			end
		end
		return
	end
	if member(s._c, k) ~= "Property" then
		error(`{k} is not a property of {s._c} "{s._p.Name}"`, 2)
	end
	local want, have = KIND[k], type(v) == "table" and v.k or type(v)
	if want and have ~= want and isa(s._c, "GuiObject") then
		error(`{s._c}.{k} needs {want}, got {have}`, 2)
	elseif
		FIRST[k] ~= nil
		and type(FIRST[k]) ~= type(v)
		and not isa(s._c, "PostEffect")
		and s._c ~= "UIGradient"
		and s._c ~= "UIShadow"
	then
		error(`{s._c}.{k} needs a {type(FIRST[k])}, got a {type(v)}`, 2)
	end
	if k == "TextSize" and v > 100 then
		error(`{s._p.Name}: Roblox stops at TextSize 100, this is {v}. Use a UIScale`, 2)
	end
	if s._p[k] ~= v then
		s._p[k] = v
		fire(s, "." .. k)
		if k == "Value" then
			fire(s, "Changed", v)
		end
	end
end

-- where things are. Layouts: UIGridLayout only.
local function inner(s) -- the size its children see and their scale
	local x, y, w, h, k = place(s)
	local pad = M.FindFirstChild(s, "Notch")
	return if pad and pad._p.PaddingLeft then x + pad.PaddingLeft.o * k else x, y, w, h, k
end
place = function(s)
	if not isa(s._c, "GuiObject") then
		return -NOTCH[1], 0, W, H, 1
	end
	local px, py, pw, ph, k = inner(s._p.Parent or error("AbsolutePosition of a thing without a parent"))
	local own = 1
	for _, c in s._ch do
		if c._c == "UIScale" then
			own = c.Scale
		end
	end
	local z, p, a = s.Size, s.Position, s.AnchorPoint
	local w, h = (z.xs * pw + z.xo * k) * own, (z.ys * ph + z.yo * k) * own
	local grid = M.FindFirstChildOfClass(s._p.Parent, "UIGridLayout")
	if grid then
		local list = {}
		for n, c in s._p.Parent._ch do
			if isa(c._c, "GuiObject") and c.Visible then
				table.insert(list, { c = c, n = c.LayoutOrder * 1000 + n })
			end
		end
		table.sort(list, function(q, r)
			return q.n < r.n
		end)
		local at = 0
		for n, l in list do
			if l.c == s then
				at = n - 1
			end
		end
		local cell, gap = grid.CellSize, grid.CellPadding
		w, h = cell.xo * k, cell.yo * k
		local row = math.max(math.floor((pw + gap.xo * k) / (w + gap.xo * k)), 1)
		return px + at % row * (w + gap.xo * k), py + at // row * (h + gap.yo * k), w, h, k * own
	end
	return px + p.xs * pw + p.xo * k - a.x * w, py + p.ys * ph + p.yo * k - a.y * h, w, h, k * own
end

-- tweens
local EASE = {
	Linear = function(t)
		return t
	end,
	Sine = function(t)
		return 1
			- math.sin((1 - t) * math.pi / 2 + math.pi) * -1 * 1
			+ (math.sin(t * math.pi / 2) - 1 + math.sin((1 - t) * math.pi / 2))
	end,
	Quad = function(t)
		return 1 - (1 - t) ^ 2
	end,
	Cubic = function(t)
		return 1 - (1 - t) ^ 3
	end,
	Quart = function(t)
		return 1 - (1 - t) ^ 4
	end,
	Quint = function(t)
		return 1 - (1 - t) ^ 5
	end,
	Exponential = function(t)
		return 1 - 2 ^ (-10 * t)
	end,
	Back = function(t)
		return 1 + 2.70158 * (t - 1) ^ 3 + 1.70158 * (t - 1) ^ 2
	end,
	Elastic = function(t)
		return if t >= 1 then 1 else 1 - 2 ^ (-10 * t) * math.cos(t * 20)
	end,
	Bounce = function(t)
		return 1 - math.abs(math.cos(t * math.pi * 2.5)) * (1 - t) ^ 2
	end,
}
EASE.Sine = function(t)
	return math.sin(t * math.pi / 2)
end
EASE.Circular = EASE.Cubic
local function mix(a, b, t)
	if type(a) == "number" then
		return a + (b - a) * t
	elseif a.k == "u2" then
		return UDim2.new(mix(a.xs, b.xs, t), mix(a.xo, b.xo, t), mix(a.ys, b.ys, t), mix(a.yo, b.yo, t))
	elseif a.k == "v" then
		return Vector2.new(mix(a.x, b.x, t), mix(a.y, b.y, t))
	elseif a.k == "c" then
		return a:Lerp(b, t)
	elseif a.k == "u" then
		return UDim.new(mix(a.s, b.s, t), mix(a.o, b.o, t))
	end
	error("can't tween " .. tostring(a.k))
end
local running = {}
local TweenInfo = {
	new = function(t, style, way, many, back, wait)
		assert(type(t) == "number", "TweenInfo needs a time")
		return {
			t = t,
			style = style and style.Name or "Quad",
			way = way and way.Name or "Out",
			many = many or 0,
			back = back,
			wait = wait or 0,
		}
	end,
}
local function halt(t, state)
	local at = table.find(running, t)
	if at then
		table.remove(running, at)
	end
	t.PlaybackState = state
	t.Completed:Fire(state)
end
local TweenService = {}
function TweenService:Create(i, info, goal)
	for k, v in goal do
		if member(i._c, k) ~= "Property" then
			error(`TweenService: no property named '{k}' for {i._c} "{i._p.Name}"`, 2)
		end
		local now = i[k]
		if type(now) ~= type(v) or type(v) == "table" and now.k ~= v.k then
			error(`TweenService: {i._c}.{k} can't become a {type(v)}`, 2)
		end
	end
	local t =
		{ i = i, info = info, goal = table.clone(goal), Completed = signal(), PlaybackState = Enum.PlaybackState.Begin }
	function t:Play()
		if table.find(running, t) then
			return
		end
		for _, o in table.clone(running) do -- the newest one wins
			if o.i == i then
				for k in t.goal do
					o.goal[k] = nil
				end
				if not next(o.goal) then
					halt(o, Enum.PlaybackState.Cancelled)
				end
			end
		end
		if t.PlaybackState ~= Enum.PlaybackState.Paused then
			t.from, t.time = {}, -info.wait
			for k in t.goal do
				t.from[k] = i[k]
			end
		end
		t.PlaybackState = Enum.PlaybackState.Playing
		table.insert(running, t)
	end
	function t:Pause()
		local at = table.find(running, t)
		if at then
			table.remove(running, at)
			t.PlaybackState = Enum.PlaybackState.Paused
		end
	end
	function t:Cancel()
		if table.find(running, t) then
			halt(t, Enum.PlaybackState.Cancelled)
		end
	end
	function t:Destroy()
		t:Cancel()
	end
	return t
end
local function advance(t)
	t.time += DT
	local n = t.info
	if t.time < 0 then
		return
	end
	local a = if n.t <= 0 then 1 else t.time / n.t
	local done = a >= 1 and n.many == 0 and not n.back
	if done then
		a = 1
	else
		local turn = a // 1
		a = a % 1
		if n.back and turn % 2 == 1 then
			a = 1 - a
		end
	end
	local f = EASE[n.style] or error("no easing " .. n.style)
	local e = if n.way == "Out"
		then f(a)
		elseif n.way == "In" then 1 - f(1 - a)
		elseif a < 0.5 then (1 - f(1 - a * 2)) / 2
		else 0.5 + f(a * 2 - 1) / 2
	for k, goal in t.goal do
		if not t.i._dead then
			t.i[k] = if done then goal else mix(t.from[k], goal, e)
		end
	end
	if done then
		halt(t, Enum.PlaybackState.Completed)
	end
end

-- the services the presets use
local camera = Instance.new("Camera")
camera._p.ViewportSize = Vector2.new(W - NOTCH[1] - NOTCH[2], H)
camera._p.CFrame = {}
local workspace = Instance.new("Workspace")
workspace._p.CurrentCamera = camera
local GuiService = { ReducedMotionEnabled = CALM == true, SelectedObject = nil }
local input = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal() }
input.PreferredInput = if TOUCH then Enum.PreferredInput.Touch else Enum.PreferredInput.KeyboardAndMouse
input.TouchEnabled, input.KeyboardEnabled = false, true
function input:GetPropertyChangedSignal()
	return signal()
end
local player = Instance.new("Player")
player._p.Name = "Player"
player._p.DisplayName = "Player"
player._p.UserId = 0
local gui = Instance.new("PlayerGui", player)
gui._p.Name = "PlayerGui"
local starter = Instance.new("StarterGui")
M.SetCoreGuiEnabled = function() end
local services = {
	TweenService = TweenService,
	GuiService = GuiService,
	UserInputService = input,
	PolicyService = {
		GetPolicyInfoForPlayerAsync = function()
			return { ArePaidRandomItemsRestricted = false }
		end,
	},
	ProximityPromptService = { PromptTriggered = signal(), PromptShown = signal(), PromptHidden = signal() },
	CollectionService = {
		GetTagged = function()
			return {}
		end,
		GetInstanceAddedSignal = signal,
		GetInstanceRemovedSignal = signal,
	},
	RunService = {
		Heartbeat = signal(),
		RenderStepped = signal(),
		PreRender = signal(),
		IsStudio = function()
			return true
		end,
		IsRunning = function()
			return true
		end,
	},
	Players = { LocalPlayer = player, PlayerAdded = signal(), PlayerRemoving = signal() },
	StarterGui = starter,
	Lighting = Instance.new("Lighting"),
	StarterPlayer = Instance.new("StarterPlayer"),
	ReplicatedStorage = Instance.new("ReplicatedStorage"),
	SoundService = Instance.new("SoundService"),
	Workspace = workspace,
}
local game = {
	GetService = function(_, name)
		return services[name] or error("play.luau has no " .. name)
	end,
}
local os = {
	clock = function()
		return NOW
	end,
	time = function()
		return math.floor(1.8e9 + NOW)
	end,
	date = os.date,
}
local tick = os.clock
local typeof = function(v)
	return if type(v) == "table" and v._c then "Instance" else type(v)
end

local function step(seconds)
	for _ = 1, math.max(math.round(seconds / DT), 1) do
		NOW += DT
		services.RunService.Heartbeat:Fire(DT)
		services.RunService.RenderStepped:Fire(DT)
		services.RunService.PreRender:Fire(DT)
		for _, t in table.clone(running) do
			if table.find(running, t) then
				advance(t)
			end
		end
		local ready = {}
		for n = #queue, 1, -1 do
			if queue[n].t <= NOW + 1e-6 then
				table.insert(ready, 1, table.remove(queue, n))
			end
		end
		for _, job in ready do
			if #job.args > 0 then
				resume(job.co, table.unpack(job.args))
			else
				resume(job.co, NOW - job.at)
			end
		end
	end
end

local LOAD = {}
script = setmetatable({
	Parent = setmetatable({}, {
		__index = function(_, k)
			if k == "WaitForChild" or k == "FindFirstChild" then
				return function(_, n)
					return n
				end
			end
			return k
		end,
	}),
}, {
	__index = function(_, k)
		return if k == "IsDescendantOf"
			then function()
				return false
			end
			else nil
	end,
})
require = function(n)
	if MODS[n] == nil then
		MODS[n] = (LOAD[n] or error("there is no module " .. tostring(n)))()
	end
	return MODS[n]
end

-- playing
local function seen(i)
	local p = i
	while p and isa(p._c, "GuiObject") do
		if not p.Visible then
			return false
		end
		p = p._p.Parent
	end
	return p ~= nil and p._c == "ScreenGui" and p.Enabled
end
local function find(folder, path)
	local at = folder
	for part in string.gmatch(path, "[^/]+") do
		local n = if at._c == "ScreenGui" and at:FindFirstChild("Root") and part ~= "Root" then at.Root else at
		at = n:FindFirstChild(part) or n:FindFirstChild(part, true)
		if not at then
			error("play: nothing is called " .. part .. " in " .. path, 0)
		end
	end
	return at
end
local function click(b)
	if b.Interactable == false then
		return
	end
	fire(b, "MouseEnter")
	local at, size = b.AbsolutePosition, b.AbsoluteSize
	local press = {
		UserInputType = Enum.UserInputType.MouseButton1,
		Position = Vector2.new(at.X + size.X / 2, at.Y + size.Y / 2),
	}
	fire(b, "InputBegan", press)
	fire(b, "MouseButton1Down")
	step(DT)
	fire(b, "InputEnded", press)
	fire(b, "MouseButton1Up")
	fire(b, "MouseButton1Click")
	fire(b, "Activated")
	fire(b, "MouseLeave")
end
local function buttons(g)
	local list = {}
	for _, d in g:GetDescendants() do
		if isa(d._c, "GuiButton") and d.Interactable and seen(d) then
			table.insert(list, d)
		end
	end
	return list
end
