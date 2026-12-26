--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Motion: every animation of the style, made with TweenService. Live decides when, this file decides how it moves.
-- People who turned motion down in their Roblox settings get short fades and no endless loops.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local Motion = {}
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection

local function calm(): boolean
	return GuiService.ReducedMotionEnabled
end
Motion.calm = calm

function Motion.to(
	i: Instance,
	seconds: number,
	goal: any,
	style: Enum.EasingStyle?,
	way: Enum.EasingDirection?,
	wait: number?
): Tween
	local t = TweenService:Create(
		i,
		TweenInfo.new(seconds, style or Ease.Quad, way or Way.Out, 0, false, if calm() then 0 else wait or 0),
		goal
	)
	t:Play()
	return t
end
local to = Motion.to

-- Only one UIScale works on a thing, so everybody shares this one.
function Motion.scale(i: any): UIScale
	return i:FindFirstChildOfClass("UIScale") or Kit.new("UIScale", { Name = "Touch" }, i)
end

-- Grows in with a small bounce
function Motion.pop(i: any, wait: number?, from: number?)
	local s = Motion.scale(i)
	local full = i:GetAttribute("Giant") or 1
	s.Scale = full * (if calm() then 1 else from or 0.01)
	to(s, 0.34, { Scale = full }, Ease.Back, Way.Out, wait)
end

-- A short bump, for a number that changed or a thing that was picked
function Motion.bump(i: any, size: number?)
	local s = Motion.scale(i)
	local full = i:GetAttribute("Giant") or 1
	s.Scale = full * (if calm() then 1 else size or 1.25)
	to(s, 0.35, { Scale = full }, Ease.Back)
end

-- Falls onto the screen from very big, for the words after a basket and for what a spin gave
function Motion.slam(i: any, wait: number?)
	local s = Motion.scale(i)
	local full = i:GetAttribute("Giant") or 1
	s.Scale = full * (if calm() then 1 else 2.6)
	to(s, 0.24, { Scale = full }, Ease.Quint, Way.In, wait)
end

-- Things pop in one after the other, from top left to bottom right. All of them within 0.3 seconds.
function Motion.cascade(list: { any }, wait: number)
	table.sort(list, function(a: any, b: any)
		local p, q = a.AbsolutePosition, b.AbsolutePosition
		return if math.abs(p.Y - q.Y) > 4 then p.Y < q.Y else p.X < q.X
	end)
	local step = math.min(0.045, 0.3 / math.max(#list, 1))
	for n, i in list do
		Motion.pop(i, wait + (n - 1) * step, 0.5)
	end
end

function Motion.shake(i: any)
	local home = i:GetAttribute("Turn") or i.Rotation
	i:SetAttribute("Turn", home)
	i.Rotation = home + 7
	to(i, 0.5, { Rotation = home }, Ease.Elastic)
end

-- A light runs once over a button that was clicked
function Motion.flash(i: any)
	local clip = Kit.box(i, { 0, 0, 0, 0 }, {
		Name = "Flash",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		ClipsDescendants = true,
		ZIndex = 9,
	})
	local light = Kit.new("Frame", {
		BackgroundTransparency = 0.45,
		Position = UDim2.fromScale(-0.4, -0.5),
		Rotation = 24,
		Size = UDim2.new(0.28, 0, 2, 0),
	}, clip)
	to(light, 0.32, { Position = UDim2.fromScale(1.2, -0.5), BackgroundTransparency = 0.8 }).Completed:Once(function()
		clip:Destroy()
	end)
end

-- Two slanted bands in the colors of the teams run over the screen. half runs when everything is covered.
function Motion.wipe(layer: any, half: () -> ())
	if calm() then
		half()
		return
	end
	for n, c in { Look.Home, Look.Away, Look.Ink } do
		local band = Kit.new("Frame", {
			Name = "Band",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromHex(c),
			Position = UDim2.fromScale(-1.3, 0.5),
			Rotation = 14,
			Size = UDim2.fromScale(1.5, 1.9),
			ZIndex = 30 + n,
		}, layer)
		to(band, 0.3, { Position = UDim2.fromScale(0.5, 0.5) }, Ease.Quad, Way.Out, (n - 1) * 0.07).Completed:Once(
			function()
				if n == 3 then
					half()
				end
				local wait = if n == 3 then 0.06 else 0.14 + (3 - n) * 0.08
				to(band, 0.34, { Position = UDim2.fromScale(2.4, 0.5) }, Ease.Quad, Way.In, wait).Completed:Once(
					function()
						band:Destroy()
					end
				)
			end
		)
	end
end

-- A number that runs up or down to its new value
local counting: { [any]: any } = {}
function Motion.count(label: any, goal: number, write: (number) -> string)
	local v: any = counting[label]
	if not v then
		v = Instance.new("NumberValue") :: any
		v.Value = tonumber((string.gsub(label.Text, "%D", ""))) or 0 -- it starts where the label is
		counting[label] = v
		v.Changed:Connect(function(n)
			label.Text = write(math.round(n))
		end)
		label.Destroying:Once(function()
			counting[label] = nil
			v:Destroy()
		end)
	end
	if v.Value ~= goal then
		to(v, 0.45, { Value = goal }, Ease.Quint)
		Motion.bump(label, 1.15)
	end
end

-- Pictures jump out of one thing and fly into another. done runs when the first one arrives.
function Motion.fly(layer: any, from: any, goal: any, name: string, color: string, amount: number, done: () -> ())
	local function middle(i: any): Vector2
		return i.AbsolutePosition + i.AbsoluteSize / 2 - layer.AbsolutePosition
	end
	local a, b = middle(from), middle(goal)
	local size = goal.AbsoluteSize.Y
	for n = 1, if calm() then 1 else amount do
		local turn = n / amount * math.pi * 2
		local out = a + Vector2.new(math.cos(turn), math.sin(turn)) * size * (0.9 + n % 3 * 0.35)
		local p = Kit.picture(layer, name, { a.X, a.Y, size, size }, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = Color3.fromHex(color),
		})
		Motion.pop(p)
		to(p, 0.28, { Position = UDim2.fromOffset(out.X, out.Y) }, Ease.Quad).Completed:Once(function()
			to(p, 0.45, { Position = UDim2.fromOffset(b.X, b.Y) }, Ease.Back, Way.In, n * 0.03).Completed:Once(
				function()
					p:Destroy()
					Motion.bump(goal, 1.2)
					if n == 1 then
						done()
					end
				end
			)
		end)
	end
end

local function endless(
	i: Instance,
	seconds: number,
	goal: any,
	back: boolean,
	wait: number?,
	style: Enum.EasingStyle?
): Tween
	return TweenService:Create(i, TweenInfo.new(seconds, style or Ease.Sine, Way.InOut, -1, back, wait or 0), goal)
end

-- Motions that never stop. A thing asks for one with an attribute of this name.
Motion.Loops = {
	-- turns around, the value is degrees in a second
	Spin = function(i: any, speed: number)
		local way = if speed < 0 then -360 else 360
		return { endless(i, 360 / math.abs(speed), { Rotation = i.Rotation + way }, false, 0, Ease.Linear) }
	end,
	-- grows and shrinks, for signs
	Pulse = function(i: any)
		return { endless(Motion.scale(i), 0.45, { Scale = 1.14 }, true) }
	end,
	-- floats up and down, another number is another speed
	Bob = function(i: any, n: number)
		local home = i.Position
		i.Position = home + UDim2.fromOffset(0, 5)
		return { endless(i, 1.2 + n % 4 * 0.17, { Position = home - UDim2.fromOffset(0, 6) }, true) }
	end,
	-- the light behind the play button
	Breathe = function(i: any)
		return { endless(i, 0.9, { ImageTransparency = 0.05 }, true) }
	end,
	-- a spark that comes and goes
	Twinkle = function(i: any, n: number)
		local s = Motion.scale(i)
		s.Scale = 0.2
		return { endless(s, 0.7 + n % 3 * 0.25, { Scale = 1.1 }, true, n * 0.13) }
	end,
	-- words that wait for a click
	Blink = function(i: any)
		return {
			endless(i, 0.8, { TextTransparency = 0.65 }, true),
			endless(i.UIStroke, 0.8, { Transparency = 0.65 }, true),
		}
	end,
	-- a pattern that wanders, the value is the size of one tile, so nobody sees where it starts again
	Drift = function(i: any, size: number)
		return { endless(i, 60, { Position = UDim2.fromOffset(-size, -size) }, false, 0, Ease.Linear) }
	end,
	-- pink petals that sail down
	Petals = function(i: any, many: number)
		local all = {}
		for n = 1, many do
			local size = 12 + n * 7 % 11
			local x = (n * 0.37) % 1
			local p = Kit.flat(
				i,
				{ 0, 0, size, size * 0.62 },
				if n % 3 == 0 then "FFD6E8" else "FF9CC8",
				0.1,
				size * 0.3,
				{
					Name = "Petal",
					Position = UDim2.fromScale(x, -0.05),
					Rotation = n * 40,
				}
			)
			local wait = n * 1.7 % 9
			table.insert(
				all,
				endless(p, 7 + n % 4 * 1.3, { Position = UDim2.fromScale(x - 0.22, 1.05) }, false, wait, Ease.Linear)
			)
			table.insert(all, endless(p, 1.5 + n % 3 * 0.4, { Rotation = n * 40 + 150 }, true))
		end
		return all
	end,
} :: { [string]: (any, any) -> { Tween } }

return Motion
