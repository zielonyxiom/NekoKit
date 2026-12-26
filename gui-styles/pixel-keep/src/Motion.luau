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

local Motion = {}
local Ease, Way = Enum.EasingStyle, Enum.EasingDirection

local function calm(): boolean
	return GuiService.ReducedMotionEnabled
end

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
	s.Scale = if calm() then 1 else from or 0.01
	to(s, 0.34, { Scale = 1 }, Ease.Back, Way.Out, wait)
end

-- A short bump, for a number that changed or a thing that was picked
function Motion.bump(i: any, size: number?)
	local s = Motion.scale(i)
	s.Scale = if calm() then 1 else size or 1.25
	to(s, 0.35, { Scale = 1 }, Ease.Back)
end

-- Things pop in one after the other, from top left to bottom right. All of them within 0.3 seconds.
function Motion.cascade(list: { any }, wait: number)
	table.sort(list, function(a: any, b: any)
		local p, q = a.AbsolutePosition, b.AbsolutePosition
		return if math.abs(p.Y - q.Y) > 4 then p.Y < q.Y else p.X < q.X
	end)
	local step = math.min(0.045, 0.3 / math.max(#list, 1))
	for n, i in list do
		Motion.pop(i, wait + (n - 1) * step, 0.4)
	end
end

function Motion.shake(i: any)
	local at = i.Rotation
	i.Rotation = at + 9
	to(i, 0.5, { Rotation = at }, Ease.Elastic)
end

-- A white blink on something that was clicked
function Motion.flash(i: any)
	local f = Kit.new("Frame", {
		Name = "Flash",
		Position = UDim2.fromOffset(Kit.Pixel, Kit.Pixel),
		Size = UDim2.new(1, -Kit.Pixel * 2, 1, -Kit.Pixel * 2),
		BackgroundTransparency = 0.5,
		ZIndex = 7,
	}, i)
	to(f, 0.22, { BackgroundTransparency = 1 }).Completed:Once(function()
		f:Destroy()
	end)
end

-- The whole thing trembles, for big hits. It always ends where it began.
local resting: { [any]: UDim2 } = {}
function Motion.quake(i: any, strong: number)
	if calm() then
		return
	end
	local home = resting[i] or i.Position
	resting[i] = home
	for n = 1, 6 do
		task.delay(n * 0.035, function()
			local s = strong * (1 - n / 6)
			i.Position = home + UDim2.fromOffset(if n % 2 == 0 then s else -s, if n % 3 == 0 then s else -s / 2)
		end)
	end
end

-- A number that runs up or down to its new value
local counting: { [any]: NumberValue } = {}
function Motion.count(label: any, goal: number, write: (number) -> string)
	local v = counting[label]
	if not v then
		v = Instance.new("NumberValue")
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
function Motion.fly(layer: any, from: any, goal: any, picture: string, amount: number, done: () -> ())
	local function middle(i: any): Vector2
		return i.AbsolutePosition + i.AbsoluteSize / 2 - layer.AbsolutePosition
	end
	local a, b = middle(from), middle(goal)
	local size = goal.AbsoluteSize.Y
	for n = 1, if calm() then 1 else amount do
		local turn = n / amount * math.pi * 2
		local out = a + Vector2.new(math.cos(turn), math.sin(turn)) * size * (0.9 + n % 3 * 0.35)
		local p = Kit.picture(layer, picture, { a.X, a.Y, size, size }, { AnchorPoint = Vector2.new(0.5, 0.5) })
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
		return endless(i, 360 / speed, { Rotation = i.Rotation + 360 }, false, 0, Ease.Linear)
	end,
	-- grows and shrinks, for badges
	Pulse = function(i: any)
		return endless(Motion.scale(i), 0.45, { Scale = 1.14 }, true)
	end,
	-- floats up and down, another number is another speed
	Bob = function(i: any, n: number)
		local home = i.Position
		i.Position = home + UDim2.fromOffset(0, 4)
		return endless(i, 1.2 + n % 4 * 0.17, { Position = home - UDim2.fromOffset(0, 5) }, true)
	end,
	-- the light around the shop button
	Breathe = function(i: any)
		return endless(i.Rim, 0.9, { Transparency = 0.25 }, true)
	end,
	-- a light runs over a row every few seconds
	Glint = function(i: any)
		local clip = Kit.box(i, { 4, 4, 0, 0 }, {
			Name = "Shine",
			Size = UDim2.new(1, -8, 1, -8),
			ClipsDescendants = true,
			ZIndex = 2,
		})
		local light = Kit.new("Frame", {
			Name = "Light",
			BackgroundColor3 = Color3.fromHex("DE74FF"),
			BackgroundTransparency = 0.7,
			Position = UDim2.fromScale(-0.2, -0.5),
			Rotation = 20,
			Size = UDim2.new(0, 36, 2, 0),
		}, clip)
		return endless(light, 0.9, { Position = UDim2.fromScale(1.2, -0.5) }, false, 2.2, Ease.Quad)
	end,
} :: { [string]: (any, any) -> Tween }

return Motion
