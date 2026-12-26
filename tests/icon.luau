--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Run from the kit folder: lune run ../tests/icon.luau (in base/)
-- Icon.fit must center every shape and fill the frame, whatever the shape and the frame.
local Icon = require("../tools/client/Icon")

local FOV, FILL = 20, 0.9
local tan = math.tan(math.rad(FOV / 2))
local rng = Random and Random.new(1) or nil
local function roll(): number
	return if rng then rng:NextNumber(-4, 4) else math.random() * 8 - 4
end

for case = 1, 200 do
	local points: { { number } } = {}
	local shift = roll()
	for i = 1, 8 + case % 9 do
		points[i] = { roll() * 0.4 + shift, roll(), roll() * 0.6 }
	end
	for _, shape in { 0.5, 1, 2.2 } do
		local ox, oy, far = Icon.fit(points, shape, FILL, FOV)
		local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in points do
			local deep = far - p[3]
			assert(deep > 0, "a point is behind the camera")
			local x, y = (p[1] - ox) / deep / tan / shape, (p[2] - oy) / deep / tan
			x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
		end
		assert(math.abs(x0 + x1) < 0.04 and math.abs(y0 + y1) < 0.04, `not centered: {x0 + x1} {y0 + y1}`)
		local widest = math.max(x1 - x0, y1 - y0) / 2
		assert(math.abs(widest - FILL) < 0.03, `fills {widest} instead of {FILL}`)
	end
end
print("icon: 600 fits centered and filled")
