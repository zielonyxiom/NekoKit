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
	table.sort(list, function(a, b)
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
	local f = Kit.box(i, { 0, 0, 0, 0 }, {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.45,
		ZIndex = 7,
	})
	local corner = i:FindFirstChildOfClass("UICorner")
	if corner then
		corner:Clone().Parent = f
	end
	to(f, 0.28, { BackgroundTransparency = 1 }).Completed:Once(function()
		f:Destroy()
	end)
end

local function sample(s: ColorSequence, t: number): Color3
	local k = s.Keypoints
	for n = 2, #k do
		if t <= k[n].Time then
			return k[n - 1].Value:Lerp(k[n].Value, (t - k[n - 1].Time) / (k[n].Time - k[n - 1].Time))
		end
	end
	return k[#k].Value
end

-- TweenService can't change a gradient, so a number runs from 0 to 1 and the colors follow it.
local mixing: { [UIGradient]: NumberValue } = {}
function Motion.blend(g: UIGradient, list: { string }, seconds: number?)
	local from, goal = g.Color, Kit.colors(list)
	if mixing[g] then
		mixing[g]:Destroy()
	end
	local v = Instance.new("NumberValue")
	mixing[g] = v
	v.Changed:Connect(function(a)
		local keys = {}
		for n = 0, 6 do
			table.insert(keys, ColorSequenceKeypoint.new(n / 6, sample(from, n / 6):Lerp(sample(goal, n / 6), a)))
		end
		g.Color = ColorSequence.new(keys)
	end)
	to(v, seconds or 0.2, { Value = 1 }, Ease.Sine).Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed and mixing[g] == v then
			g.Color, mixing[g] = goal, nil
			v:Destroy()
		end
	end)
end

-- Another color for a button, for example grey when there is nothing to claim
function Motion.recolor(hit: any, kind: string)
	local k = (Look.Button :: any)[kind]
	Motion.blend(hit.Face.UIGradient, k.Fill)
	to(hit, 0.2, { BackgroundColor3 = Color3.fromHex(k.Foot) })
	to(hit.UIStroke, 0.2, { Color = Color3.fromHex(k.Line) })
	to(hit.Face.UIStroke, 0.2, { Color = Color3.fromHex(k.Rim) })
	hit.Shine.Visible = kind ~= "Grey"
	local words = hit:FindFirstChild("Words")
	if words then
		to(words.UIStroke, 0.2, { Color = Color3.fromHex(k.Ink) })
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
	-- pushes to the right, for arrows
	Nudge = function(i: any)
		return endless(i, 0.42, { Position = i.Position + UDim2.fromOffset(11, 0) }, true)
	end,
	-- jumps down and up, for the arrow over a slot
	Drop = function(i: any)
		return endless(i, 0.45, { Position = i.Position + UDim2.fromOffset(0, 14) }, true)
	end,
	-- a star that blinks, the number only makes them blink one after the other
	Twinkle = function(i: any, n: number)
		return endless(Motion.scale(i), 0.8 + n % 5 * 0.16, { Scale = 0.35 }, true, n % 7 * 0.11)
	end,
	-- swings on its upper end, for signs and ornaments
	Swing = function(i: any, turn: number)
		i.Rotation -= turn
		return endless(i, 1.3, { Rotation = i.Rotation + turn * 2 }, true)
	end,
	-- rocks like an egg that wants to open
	Rock = function(i: any, n: number)
		i.Rotation = -7
		return endless(i, 0.3 + n % 3 * 0.05, { Rotation = 7 }, true)
	end,
	-- a light runs over a button every few seconds
	Shine = function(i: any)
		i.Visible = true
		return endless(i.UIGradient, 0.75, { Offset = Vector2.new(1, 0) }, false, 2.8, Ease.Quad)
	end,
} :: { [string]: (any, any) -> Tween }

return Motion
