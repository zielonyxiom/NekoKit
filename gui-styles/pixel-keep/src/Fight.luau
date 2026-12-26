--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Fight: the little battle behind the HUD. It is a show: it only moves pictures and counts numbers for the screens.
-- In your game the server fights. Set Fight.Auto = false and call Fight.hit(name, name, amount) for every hit it reports.
local Demo = require(script.Parent.Demo)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)
local Screens = require(script.Parent.Screens)

export type Unit = {
	Name: string,
	Gui: any,
	Home: UDim2,
	Who: string,
	Foe: boolean,
	Class: string,
	Speed: number, -- hits in a second
	Attack: number,
	Health: number,
	Full: number,
	Energy: number,
	Wait: number,
	Special: string?,
}

local Fight = {
	Auto = true, -- false: nobody hits by himself
	Specials = true, -- the AUTO button: specials fire as soon as the blue bar is full
	Paused = false,
	Speed = 1,
	Shake = true,
	Numbers = true,
	Effects = true,
	Wave = Demo.Wave.Now,
	Units = {} :: { [string]: Unit },
	Total = {} :: { [string]: { Dealt: number, Taken: number, Healed: number } }, -- for the battle stats
}

-- Live listens to these
Fight.on = {
	Wave = nil :: ((number) -> ())?,
	Boss = nil :: (() -> ())?, -- a fifth wave: ask the player first, then call Fight.boss() or Fight.next()
	Change = nil :: ((Unit) -> ())?, -- health or energy of a hero
	Won = nil :: (() -> ())?, -- the boss is down
}

local field: any = nil
local waiting = false -- between two waves
local round = 0 -- an old wave that ends late must not start the next one
local to = Motion.to
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection

local function add(name: string, picture: string, place: { number }, full: number, foe: boolean): Unit
	local old = field:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local h = if foe then nil else Screens.hero(picture)
	local g = Screens.stand(field, name, picture, place[1], place[2], full, if h then h.Energy else 0, foe)
	local u: Unit = {
		Name = name,
		Gui = g,
		Home = g.Position,
		Who = picture,
		Foe = foe,
		Class = if h then h.Class elseif picture == "Bandit" or picture == "Boss" then "Fist" else "Aim",
		Speed = if h then h.Speed else 0.5,
		Attack = if h then h.Attack else 24 + Fight.Wave * 3,
		Health = full,
		Full = full,
		Energy = if h then h.Energy else 0,
		Wait = 0.5 + math.random() * 1.4,
		Special = if h then h.Special[1] else nil,
	}
	Fight.Units[name] = u
	return u
end

local function show(u: Unit)
	local life = u.Gui.Life
	to(life.Health.Full, 0.15, { Size = UDim2.fromScale(u.Health / u.Full, 1) })
	to(life.Energy.Full, 0.15, { Size = UDim2.fromScale(u.Energy, 1) })
	life.Words.Text = tostring(math.ceil(u.Health))
	if not u.Foe and Fight.on.Change then
		Fight.on.Change(u)
	end
end

-- Words that jump out of somebody and fade
local function pop(u: Unit, text: string, hex: string, size: number)
	local p = u.Gui.Position
	local x, y = p.X.Offset + math.random(-34, 34), p.Y.Offset - 130
	local t = Kit.say(field, text, x, y, size, hex)
	t.ZIndex = 90
	Motion.pop(t, 0, 0.4)
	to(t, 0.7, { Position = UDim2.fromOffset(x, y - 70) }, Ease.Quart)
	to(t.UIStroke, 0.25, { Transparency = 1 }, Ease.Quad, Way.In, 0.45)
	to(t, 0.25, { TextTransparency = 1 }, Ease.Quad, Way.In, 0.45).Completed:Once(function()
		t:Destroy()
	end)
end

-- Three pictures one after the other: a cloud of fire
local function boom(u: Unit, size: number)
	if not Fight.Effects then
		return
	end
	local p = u.Gui.Position
	for n = 1, 3 do
		task.delay((n - 1) * 0.09, function()
			local b = Kit.picture(field, "Boom" .. n, { p.X.Offset, p.Y.Offset - 80, size, size }, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 80,
			})
			task.delay(0.1, b.Destroy, b)
		end)
	end
end

local function total(u: Unit, what: string, amount: number)
	if u.Foe then
		return
	end
	local t = Fight.Total[u.Who] or { Dealt = 0, Taken = 0, Healed = 0 }
	Fight.Total[u.Who] = t;
	(t :: any)[what] += amount
end

local function alive(foe: boolean): { Unit }
	local list = {}
	for _, u in Fight.Units do
		if u.Foe == foe and u.Health > 0 then
			table.insert(list, u)
		end
	end
	return list
end

local function fall(u: Unit)
	local body = u.Gui.Body
	u.Gui.Life.Visible, u.Gui.Shadow.Visible = false, false
	if u.Foe then
		boom(u, if u.Who == "Boss" then 420 else 200)
		to(body, 0.25, { ImageTransparency = 1 }).Completed:Once(function()
			u.Gui:Destroy()
		end)
		Fight.Units[u.Name] = nil
	else
		to(body, 0.3, { Rotation = -90, ImageTransparency = 0.5 }, Ease.Bounce)
	end
	if waiting then
		return
	end
	if #alive(true) == 0 then
		waiting = true
		if u.Who == "Boss" and Fight.on.Won then
			Fight.on.Won()
		end
		local mine = round
		task.delay(1.1, function()
			if mine == round then
				Fight.next()
			end
		end)
	elseif #alive(false) == 0 then
		waiting = true
		local mine = round
		task.delay(1.4, function()
			if mine == round then
				Fight.start(Fight.Wave) -- the same wave again
			end
		end)
	end
end

-- Somebody loses health. big: a special, with fire and a shaking screen
function Fight.hurt(u: Unit, amount: number, big: boolean?)
	if u.Health <= 0 then
		return
	end
	u.Health = math.max(u.Health - amount, 0)
	total(u, "Taken", amount)
	local body = u.Gui.Body
	body.ImageColor3 = Color3.fromHex("FF6A6A")
	to(body, 0.25, { ImageColor3 = Color3.new(1, 1, 1) })
	body.Position = UDim2.fromOffset(100 + (if u.Foe then 14 else -14), body.Position.Y.Offset)
	to(body, 0.2, { Position = UDim2.fromOffset(100, body.Position.Y.Offset) }, Ease.Back)
	if Fight.Numbers then
		pop(u, tostring(math.round(amount)), if big then Look.Text.Gold else "FFFFFF", if big then 30 else 18)
	end
	if big then
		boom(u, 260)
		if Fight.Shake then
			Motion.quake(field, 14)
		end
	end
	show(u)
	if u.Health <= 0 then
		fall(u)
	end
end

local function heal(u: Unit, amount: number, from: Unit)
	local more = math.min(amount, u.Full - u.Health)
	u.Health += more
	total(from, "Healed", more)
	if Fight.Numbers then
		pop(u, "+" .. math.round(more), Look.Text.Green, 18)
	end
	show(u)
end

local function strike(u: Unit, goal: Unit, amount: number, big: boolean?)
	total(u, "Dealt", math.min(amount, goal.Health))
	Fight.hurt(goal, amount, big)
end

-- One hit from start to end: jump in or shoot, then the damage
local function attack(u: Unit, goal: Unit, big: boolean?)
	local amount = u.Attack * (0.8 + math.random() * 0.4) * (if big then 2 else 1)
	local quick = 1 / Fight.Speed
	local side = if u.Foe then 1 else -1
	if big and u.Special then
		pop(u, u.Special, Look.Text.Gold, 16)
	end
	if u.Class == "Fist" then
		local reach = if u.Who == "Boss" or goal.Who == "Boss" then 235 else 105 -- the boss is wide
		local near = goal.Home + UDim2.fromOffset(side * reach, 4)
		local z = u.Gui.ZIndex
		u.Gui.ZIndex = if u.Who == "Boss" then 50 else 60
		to(u.Gui, 0.2 * quick, { Position = near }, Ease.Quad, Way.In).Completed:Once(function()
			if goal.Health > 0 and u.Health > 0 then
				if Fight.Effects then
					local p = goal.Gui.Position
					local s = Kit.picture(field, "Slash", { p.X.Offset, p.Y.Offset - 80, 170, 170 }, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						ZIndex = 81,
					}, u.Foe)
					to(s, 0.2, { ImageTransparency = 1 }).Completed:Once(function()
						s:Destroy()
					end)
				end
				strike(u, goal, amount, big)
			end
			to(u.Gui, 0.3 * quick, { Position = u.Home }, Ease.Quad, Way.Out, 0.1 * quick).Completed:Once(function()
				u.Gui.ZIndex = z
			end)
		end)
	else
		local body = u.Gui.Body
		body.Rotation = side * 8
		to(body, 0.3, { Rotation = 0 }, Ease.Back)
		local from, till = u.Gui.Position, goal.Gui.Position
		local h = if u.Foe then nil else Screens.hero(u.Who)
		local shot = Kit.picture(field, if h then h.Kind else "Water", { from.X.Offset, from.Y.Offset - 70, 44, 44 }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 79,
		})
		local goalAt = UDim2.fromOffset(till.X.Offset, till.Y.Offset - 80)
		to(shot, 0.28 * quick, { Position = goalAt, Rotation = 180 }, Ease.Linear).Completed:Once(function()
			shot:Destroy()
			if goal.Health > 0 then
				strike(u, goal, amount, big)
			end
		end)
	end
end

-- For your server: Fight.hit("Hero4", "Foe1", 63). big: his special
function Fight.hit(from: string, goal: string, amount: number?, big: boolean?)
	local a, b = Fight.Units[from], Fight.Units[goal]
	if a and b and a.Health > 0 and b.Health > 0 then
		if amount then
			a.Attack = amount / (if big then 2 else 1)
		end
		attack(a, b, big)
	end
end

function Fight.ready(name: string): boolean
	local u = Fight.Units[name]
	return u ~= nil and u.Health > 0 and u.Energy >= 1
end

local function turn(u: Unit)
	local goals = alive(not u.Foe)
	local special = u.Energy >= 1 and Fight.Specials
	if u.Class == "Plus" then
		local weak: Unit? = nil
		for _, f in alive(u.Foe) do
			if not weak or f.Health / f.Full < weak.Health / weak.Full then
				weak = f
			end
		end
		if weak and weak.Health < weak.Full then
			heal(weak, u.Attack * (if special then 3 else 1), u)
			u.Energy = if special then 0 else math.min(u.Energy + 0.2, 1)
			show(u)
			return
		end
	end
	if #goals == 0 then
		return
	end
	attack(u, goals[math.random(#goals)], special)
	if not u.Foe then
		u.Energy = if special then 0 else math.min(u.Energy + 0.14, 1)
		show(u)
	end
end

-- The player pressed the card of a hero whose blue bar is full
function Fight.special(name: string)
	local u, goals = Fight.Units[name], alive(true)
	if Fight.ready(name) and #goals > 0 then
		u.Energy = 0
		show(u)
		attack(u, goals[math.random(#goals)], true)
	end
end

function Fight.heroes(team: { string })
	if not field then
		return
	end
	for i = 1, 4 do
		local name = "Hero" .. i
		if Fight.Units[name] then
			Fight.Units[name].Health = 0 -- whatever still flies to him does nothing
			Fight.Units[name] = nil
		end
		local old = field:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local p = team[i]
		if p and p ~= "" then
			show(add(name, p, Screens.Places.Hero[i], Screens.hero(p).Health, false))
		end
	end
	Fight.Team = team
end
Fight.Team = Demo.Team :: { string }

local function clear()
	for name, u in Fight.Units do
		if u.Foe then
			u.Health = 0
			u.Gui:Destroy()
			Fight.Units[name] = nil
		end
	end
	for _, i in field:GetChildren() do -- the ones the screen came with
		if string.sub(i.Name, 1, 3) == "Foe" then
			i:Destroy()
		end
	end
end

local function enter(u: Unit, late: number)
	u.Gui.Position = u.Home + UDim2.fromOffset(700, 0)
	to(u.Gui, 0.6, { Position = u.Home }, Ease.Quad, Way.Out, late)
	u.Wait += 0.6 + late
end

function Fight.start(wave: number)
	Fight.Wave = wave
	if not field then
		return
	end
	waiting = false
	round += 1
	clear()
	for name, u in Fight.Units do -- everybody stands up again
		u.Health = u.Full
		u.Gui.Life.Visible, u.Gui.Shadow.Visible = true, true
		to(u.Gui.Body, 0.25, { Rotation = 0, ImageTransparency = 0 })
		show(u)
	end
	for i, at in Screens.Places.Foe do
		local e = Demo.Enemies[(i + wave - 1) % #Demo.Enemies + 1]
		enter(add("Foe" .. i, e[1], at, math.round(e[2] * (1 + (wave - Demo.Wave.Now) * 0.07)), true), i * 0.12)
	end
	if Fight.on.Wave then
		Fight.on.Wave(wave)
	end
end

function Fight.next()
	if not field then
		return
	end
	local wave = Fight.Wave + 1
	if wave % Demo.Wave.Boss == 0 and Fight.on.Boss then
		Fight.Wave = wave
		if Fight.on.Wave then
			Fight.on.Wave(wave)
		end
		Fight.on.Boss()
	else
		Fight.start(wave)
	end
end

function Fight.boss()
	if not field then
		return
	end
	Fight.start(Fight.Wave)
	clear()
	local u = add("Foe1", "Boss", Screens.Places.Boss[1], 4200, true)
	u.Attack, u.Speed = 80, 0.8
	enter(u, 0)
	if Fight.Shake then
		Motion.quake(field, 18)
	end
end

function Fight.run(where: any)
	field = where
	Fight.heroes(Demo.Team)
	Fight.start(Fight.Wave)
	while field.Parent do
		local dt = task.wait()
		if Fight.Auto and not Fight.Paused and not waiting then
			for _, u in Fight.Units do
				u.Wait -= dt * Fight.Speed
				if u.Health > 0 and u.Wait <= 0 then
					u.Wait = (1.1 + math.random() * 0.5) / u.Speed
					turn(u)
				end
			end
		end
	end
end

return Fight
