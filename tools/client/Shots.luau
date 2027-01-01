--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- The calculation behind two film shots: flying with something (a bullet, a car, a bird), and looking through a scope
-- or binoculars. Film.luau plays them, this file only says where the camera is at each moment.

export type Flight = {
	path: { Vector3 }, -- at least 2 places, the curve goes through all of them
	around: { { number } }?, -- { moment 0 to 1, turn, distance, height, field of view }. Turn in degrees, 0 is behind it, 90 its right side
	floor: number?, -- the camera never goes below this height (water, ground)
}
export type Look = {
	eye: Vector3,
	looks: { { any } }, -- { second, place, field of view }. Twice the same place: it rests there
	sway: number?, -- how unsteady the hand is, 1 is normal, 0 a tripod
}

local Shots = {}
local CAMERA = {
	{ 0, 80, 5, 1, 60 },
	{ 0.2, 10, 9, 2, 84 },
	{ 0.5, -20, 8, 1.5, 78 },
	{ 0.8, 25, 9, 2, 86 },
	{ 1, 0, 4.5, 1, 48 },
}

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * x * (x * (x * 6 - 15) + 10)
end

-- The flight of a bullet in a film: slow out of the barrel, fast, and a breath before the hit
function Shots.bullet(t: number): number
	if t < 0.12 then
		return 0.05 * (t / 0.12) ^ 2
	elseif t < 0.8 then
		local q = (t - 0.12) / 0.68
		return 0.05 + 0.9 * (q * 0.72 + 0.28 * q * q * (3 - 2 * q))
	end
	return 1 - 0.05 * (1 - math.min((t - 0.8) / 0.2, 1)) ^ 2.2
end

-- A curve through all points. The answer is even: half of the number is half of the way
function Shots.way(points: { Vector3 }): (k: number) -> Vector3
	assert(#points >= 2, "[Shots] a path needs 2 places or more")
	local n = #points
	local spots, far = { points[1] }, { 0 }
	for i = 1, n - 1 do
		local b, c = points[i], points[i + 1]
		local a, d = points[i - 1] or b + b - c, points[i + 2] or c + c - b
		for s = 1, 24 do
			local t = s / 24
			local p = (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t ^ 2 + (b * 3 - a - c * 3 + d) * t ^ 3)
				* 0.5
			table.insert(far, far[#far] + (p - spots[#spots]).Magnitude)
			table.insert(spots, p)
		end
	end
	local all = far[#far]
	return function(k: number): Vector3
		local want = math.clamp(k, 0, 1) * all
		local low, high = 1, #far
		while high - low > 1 do
			local middle = (low + high) // 2
			if far[middle] <= want then
				low = middle
			else
				high = middle
			end
		end
		local step = far[high] - far[low]
		return spots[low]:Lerp(spots[high], if step > 0 then (want - far[low]) / step else 0)
	end
end

local function between(keys: { { number } }, t: number): { number }
	local n = 1
	while n < #keys - 1 and t >= keys[n + 1][1] do
		n += 1
	end
	local a, b = keys[n], keys[n + 1] or keys[n]
	local x = if b[1] > a[1] then smooth((t - a[1]) / (b[1] - a[1])) else 0
	local out = {}
	for i = 2, #a do
		out[i - 1] = a[i] + (b[i] - a[i]) * x
	end
	return out
end

-- way: from Shots.way. k: how far it has come, moment: how far the shot is, both 0 to 1.
-- Returns the camera, its field of view, and where the thing stands, its front pointing forward
function Shots.flight(shot: Flight, way: (k: number) -> Vector3, k: number, moment: number): (CFrame, number, CFrame)
	local at = way(k)
	local ahead = way(math.min(k + 0.004, 1)) - way(math.max(k - 0.004, 0))
	ahead = if ahead.Magnitude > 1e-4 then ahead.Unit else Vector3.new(0, 0, -1)
	local flat = Vector3.new(ahead.X, 0, ahead.Z)
	flat = if flat.Magnitude > 1e-3 then flat.Unit else Vector3.new(0, 0, -1)
	local q = between(shot.around or CAMERA, moment)
	local turn, distance, height, view = math.rad(q[1]), q[2], q[3], q[4]
	local right = Vector3.new(-flat.Z, 0, flat.X)
	local eye = at - flat * math.cos(turn) * distance + right * math.sin(turn) * distance + Vector3.new(0, height, 0)
	if shot.floor and eye.Y < shot.floor then
		eye = Vector3.new(eye.X, shot.floor, eye.Z)
	end
	-- from behind it looks past the thing to where it flies, from the side at the thing itself
	return CFrame.lookAt(eye, at + ahead * math.max(math.cos(turn), 0) * 6), view, CFrame.lookAt(at, at + ahead)
end

-- where(place): the middle of a model, or the place itself. Called each frame, so the target may swim away
function Shots.look(shot: Look, t: number, where: (place: any) -> Vector3): (CFrame, number)
	local looks = shot.looks
	local n = 1
	while n < #looks - 1 and t >= looks[n + 1][1] do
		n += 1
	end
	local a, b = looks[n], looks[n + 1] or looks[n]
	local x = if b[1] > a[1] then smooth((t - a[1]) / (b[1] - a[1])) else 0
	local one, two = (where(a[2]) - shot.eye).Unit, (where(b[2]) - shot.eye).Unit
	local view = a[3] * (b[3] / a[3]) ^ x -- even steps for the eye: 40 to 20 feels like 20 to 10
	-- a hand that holds the glass. Less when it is zoomed in, and calm at the end: now the target is found
	local last = looks[#looks][1]
	local calm = 1 - 0.75 * smooth((t - last + 0.5) / 0.5)
	local s = math.rad(view) * 0.035 * calm * (shot.sway or 1)
	local up = s * (math.sin(t * 1.9) + 0.5 * math.noise(t * 1.3, 3.5))
	local side = s * (math.cos(t * 1.23) * 0.8 + 0.6 * math.noise(t * 1.1, 9.5))
	return CFrame.lookAt(shot.eye, shot.eye + one:Lerp(two, x)) * CFrame.Angles(up, side, 0), view
end

return Shots
