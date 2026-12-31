--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Things that fall from the sky: where each one lands, and how high it must lie. Gift rain, meteors, coins after a boss.
--
--	server and every client:
--	  local rain = Falling.new(seed, { x = 60, z = 40, apart = 8, lying = 20 })   -- the seed comes from the server
--	  local x, z, turn = Falling.next(rain)          -- the next one, the same on all of them. x and z from the middle
--	  Falling.skip(rain, 12)                         -- for a player who comes in when 12 have fallen already
--	client, for a model that tumbles:
--	  local boxCF, size = model:GetBoundingBox()
--	  local box = model:GetPivot():ToObjectSpace(boxCF)      -- once, it doesn't change
--	  model:PivotTo(CFrame.new(x, groundY + Falling.lift(size, box, rotation), z) * rotation)
--
-- lying: how many lie there at the same time, so the oldest one must be gone when a new one more comes. A place that
-- somebody has already picked empty still counts, because the others may not know it yet.
-- Pay is the server's: Falling.pay gets smaller after the limit and never stops, a silent stop looks like a bug.

local Falling = {}
export type Area = {
	x: number, -- half the width
	z: number, -- half the depth
	apart: number, -- studs from middle to middle
	lying: number,
	blocked: { { x: number, z: number, r: number } }?, -- a well, the boss, the shop
}
export type Rain = { area: Area, dice: number, spots: { { x: number, z: number } }, tight: number }

local TRIES = 40

-- Whole numbers only, so every device gets the same row
local function roll(rain: Rain): number
	rain.dice = rain.dice * 48271 % 2147483647
	return rain.dice / 2147483647
end

function Falling.new(seed: number, area: Area): Rain
	local start = math.floor(math.abs(seed)) % 2147483646 + 1
	local rain: Rain = { area = area, dice = start, spots = {}, tight = 0 }
	for _ = 1, 5 do -- seeds next to each other would start next to each other
		roll(rain)
	end
	return rain
end

-- x, z, and a turn from 0 to 2 pi. No free place in 40 tries: the best one of them, and rain.tight counts it.
-- tight grows all the time? Then the area is too small for that many, or apart is too big.
function Falling.next(rain: Rain): (number, number, number)
	local area = rain.area
	while #rain.spots >= math.max(1, area.lying) do
		table.remove(rain.spots, 1)
	end
	local bestX, bestZ, best = 0, 0, -math.huge
	for _ = 1, TRIES do
		local x, z = (roll(rain) * 2 - 1) * area.x, (roll(rain) * 2 - 1) * area.z
		local room = math.huge -- studs more than needed
		for _, s in rain.spots do
			room = math.min(room, math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2) - area.apart)
		end
		for _, b in area.blocked or {} do
			room = math.min(room, math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2) - b.r - area.apart / 2)
		end
		if room > best then
			bestX, bestZ, best = x, z, room
		end
		if room >= 0 then
			break
		end
	end
	if best < 0 then
		rain.tight += 1
	end
	table.insert(rain.spots, { x = bestX, z = bestZ })
	return bestX, bestZ, roll(rain) * math.pi * 2
end

function Falling.skip(rain: Rain, count: number)
	for _ = 1, count do
		Falling.next(rain)
	end
end

-- How far above the ground the pivot must be, so that the lowest corner of the turned box just touches it.
-- box: the middle of the box seen from the pivot. With the pivot at the bottom a turning thing dives into the ground without this.
function Falling.lift(size: Vector3, box: CFrame, rotation: CFrame): number
	local turned = rotation.Rotation * box
	local down = math.abs(turned.RightVector.Y) * size.X
		+ math.abs(turned.UpVector.Y) * size.Y
		+ math.abs(turned.LookVector.Y) * size.Z
	return down / 2 - turned.Position.Y
end

-- The pay for number `count` of one player in this event: full up to the limit, then full / 2, full / 3 ... never below least
function Falling.pay(count: number, full: number, limit: number, least: number): number
	if count <= limit then
		return full
	end
	return math.max(math.min(least, full), math.floor(full / (count - limit + 1)))
end

return Falling
