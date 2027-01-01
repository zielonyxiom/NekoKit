--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Run from base/: lune run ../tests/shots.luau
-- Does the camera fly where the plan says, without jumps?
local fs, luau, roblox = require("@lune/fs") :: any, require("@lune/luau") :: any, require("@lune/roblox") :: any
local Vector3 = roblox.Vector3
-- lune's own lookAt (0.10.4) looks the wrong way, so here is one like Roblox's
local CFrame = { Angles = roblox.CFrame.Angles }
function CFrame.lookAt(from: any, to: any): any
	local back = (from - to).Unit
	local right = Vector3.new(0, 1, 0):Cross(back).Unit
	return roblox.CFrame.fromMatrix(from, right, back:Cross(right), back)
end
local Shots = luau.load(luau.compile(fs.readFile("../tools/client/Shots.luau")), {
	debugName = "Shots",
	environment = { Vector3 = Vector3, CFrame = CFrame },
})()
local function near(a: number, b: number, by: number, what: string)
	assert(math.abs(a - b) <= by, `{what}: {a}, not {b}`)
end

-- the bullet: starts, never goes back, arrives
local before = -1
for i = 0, 100 do
	local k = Shots.bullet(i / 100)
	assert(k >= before, "the bullet flies back")
	assert(k - before < 0.03 or i == 0, "the bullet jumps")
	before = k
end
near(before, 1, 1e-6, "the bullet arrives")

-- the curve goes through every point, evenly
local points = { Vector3.new(0, 5, 0), Vector3.new(3, 4, -60), Vector3.new(-14, 1, -210), Vector3.new(6, 3, -400) }
local way = Shots.way(points)
for _, p in points do
	local best = math.huge
	for i = 0, 2000 do
		best = math.min(best, (way(i / 2000) - p).Magnitude)
	end
	assert(best < 0.3, `misses a point by {best}`)
end
local step = (way(0.01) - way(0)).Magnitude
for i = 1, 99 do
	near((way((i + 1) / 100) - way(i / 100)).Magnitude, step, step * 0.02, "uneven speed")
end
assert((Shots.way({ points[1], points[1] })(0.5) - points[1]).Magnitude < 1e-6, "two times the same place")

-- flying with it: always near, never under the water, the thing in front of the camera, no jumps
local last: any = nil
for i = 0, 400 do
	local t = i / 400
	local camera, view, thing = Shots.flight({ path = points, floor = 2 }, way, Shots.bullet(t), t)
	local away = (camera.Position - thing.Position).Magnitude
	assert(away > 3 and away < 12 and view > 30 and view < 100, `{away} studs away, view {view}`)
	assert(camera.Position.Y >= 2, "under the water")
	assert((thing.Position - camera.Position).Unit:Dot(camera.LookVector) > 0.7, "the thing is not in the picture")
	assert(thing.LookVector.Z < 0, "it flies backwards")
	if last then
		assert(camera.LookVector:Dot(last.LookVector) > 0.985, `the camera jumps at {t}`)
	end
	last = camera
end
local behind = Shots.flight({ path = points, around = { { 0, 0, 10, 0, 70 }, { 1, 0, 10, 0, 70 } } }, way, 0.5, 0.5)
assert(behind.Position.Z > way(0.5).Z + 9, "0 degrees is behind it")
local right = Shots.flight(
	{ path = { Vector3.new(), Vector3.new(0, 0, -100) }, around = { { 0, 90, 10, 0, 70 } } },
	Shots.way({ Vector3.new(), Vector3.new(0, 0, -100) }),
	0.5,
	0.5
)
near(right.Position.X, 10, 1e-3, "90 degrees is its right side")

-- through the scope: rests on the first, goes to the second, follows it
local two = Vector3.new(40, 0, -300)
local hunt = {
	eye = Vector3.new(0, 9, 0),
	looks = { { 0, Vector3.new(-50, 0, -200), 16 }, { 1, "duck", 9 }, { 2, "duck", 9 }, { 3, two, 3 } },
}
local function where(place: any): any
	return if place == "duck" then Vector3.new(5, 0, -200) else place
end
local function off(t: number, goal: any): number
	local camera, view = Shots.look(hunt, t, where)
	return math.deg(math.acos(math.min(1, camera.LookVector:Dot((goal - hunt.eye).Unit)))) / view
end
for _, t in { 1, 1.3, 1.7, 2 } do
	assert(off(t, where("duck")) < 0.08, "rests on the first one")
end
assert(off(3, two) < 0.02 and off(9, two) < 0.02, "calm on the last one")
near(select(2, Shots.look(hunt, 2.5, where)), math.sqrt(9 * 3), 0.01, "the zoom is even for the eye")
print("shots: ok")
