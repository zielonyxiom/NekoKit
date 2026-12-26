--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- The server's check of a hit. The client says "I hit this one", the server decides if that can be true.
--
--	if not Hits.swing(state, SWORD, os.clock()) then return end      -- when the swing starts
--	local ok, why = Hits.check(state, SWORD, os.clock(), root.Position, root.CFrame.LookVector, target.Position, targetId)
--	if ok then hurt(target, SWORD.damage) end        -- damage comes from the server's table, never from the client
--
-- slack forgives bad connections: about 4 studs for people on foot, more for vehicles.
-- A no is normal on a bad line. Count them, kick nobody for one.

local Hits = {}
type Point = { X: number, Y: number, Z: number } | Vector3
export type Weapon = { reach: number, every: number, wide: number?, slack: number?, most: number? }
export type State = { ready: number, swing: number, hit: { [any]: boolean }, count: number }

function Hits.new(): State
	return { ready = -math.huge, swing = -math.huge, hit = {}, count = 0 }
end

-- A swing starts. Too early: false. A tenth of a second is forgiven, messages don't arrive evenly.
-- The next one is counted from the planned time, so nobody gets faster by always being early
function Hits.swing(state: State, weapon: Weapon, now: number): boolean
	if now < state.ready - 0.1 then
		return false
	end
	state.ready = math.max(now, state.ready) + weapon.every
	state.swing, state.hit, state.count = now, {}, 0
	return true
end

-- who: anything that names the target, one swing hits it once. wide: opening in degrees, 120 if left out
function Hits.check(
	state: State,
	weapon: Weapon,
	now: number,
	from: Point,
	look: Point,
	target: Point,
	who: any
): (boolean, string?)
	if who == nil then
		return false, "nobody"
	elseif now - state.swing > weapon.every + 0.5 then
		return false, "no_swing"
	elseif state.hit[who] then
		return false, "twice"
	elseif state.count >= (weapon.most or 1) then
		return false, "too_many"
	end
	local x, y, z = target.X - from.X, target.Y - from.Y, target.Z - from.Z
	local far = math.sqrt(x * x + y * y + z * z)
	-- written so that NaN fails too
	if not (far <= weapon.reach + (weapon.slack or 4)) then
		return false, "too_far"
	end
	local flat, facing = math.sqrt(x * x + z * z), math.sqrt(look.X ^ 2 + look.Z ^ 2)
	if flat > 3 and facing > 0.01 then -- closer than that, the angle means nothing
		local cos = (x * look.X + z * look.Z) / (flat * facing)
		if cos < math.cos(math.rad((weapon.wide or 120) / 2 + 15)) then
			return false, "behind"
		end
	end
	state.hit[who] = true
	state.count += 1
	return true, nil
end

return Hits
