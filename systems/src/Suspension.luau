--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Wheels on springs that stand still at 15 frames a second too. Plain springs push with the force from the start of the
-- frame, on a slow phone that is far too much and the car jumps. These are solved for the end of the frame, all wheels together.
--
--	each frame, where the car is simulated:
--	  wheels[i] = { x = right of the middle, z = in front of the middle, press = how far the spring is pushed in }
--	  up, pitch, roll = Suspension.step(wheels, up, pitch, roll, dt, setup)
--
-- up: speed upward. pitch: turning speed, plus lifts the front. roll: plus lifts the right side. All in the car's own axes.
-- A wheel in the air has press 0 or less. Steering, engine and grip are yours. More on cars: guide 10.

local Suspension = {}
export type Wheel = { x: number, z: number, press: number }
export type Setup = {
	gravity: number, -- workspace.Gravity
	k: number, -- stiffness per mass and wheel. Start with gravity / wheels / 0.4
	c: number, -- damping per mass and wheel. Start with math.sqrt(k)
	pitch: number, -- inertia per mass, (length ^ 2 + height ^ 2) / 12
	roll: number, -- (width ^ 2 + height ^ 2) / 12
}

-- Also returns how hard each wheel pushes, for grip and for the sound of tires
function Suspension.step(
	wheels: { Wheel },
	up: number,
	pitch: number,
	roll: number,
	dt: number,
	setup: Setup
): (number, number, number, { number })
	dt = math.clamp(dt, 1 / 1000, 0.1)
	up -= setup.gravity * dt
	local push = table.create(#wheels, 0)
	local soft = setup.k * dt * dt + setup.c * dt
	-- One wheel after the other gets the push it needs, until all agree. A spring never pulls
	for _ = 1, 30 do
		local change = 0
		for i, w in wheels do
			if w.press <= 0 then
				continue
			end
			local speed = up + pitch * w.z + roll * w.x
			local give = 1 + w.z * w.z / setup.pitch + w.x * w.x / setup.roll
			local want = setup.k * dt * w.press - soft * speed
			local new = math.max(0, push[i] + (want - push[i]) / (1 + soft * give))
			local more = new - push[i]
			push[i] = new
			up += more
			pitch += more * w.z / setup.pitch
			roll += more * w.x / setup.roll
			change += math.abs(more)
		end
		if change < 1e-6 then
			break
		end
	end
	for i in push do
		push[i] /= dt
	end
	return up, pitch, roll, push
end

return Suspension
