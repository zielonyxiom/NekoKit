--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Is the world in front of the camera really on the screen? The shape of a cut part arrives long after the part itself, and nothing
-- in Roblox says so. But the engine counts the triangles it draws, and every part knows how many it has: when both agree, it is there.
local ContentProvider = game:GetService("ContentProvider")
local Stats = game:GetService("Stats")

local Drawn = {}
local list: { PartOperation } = {}
local listed = -math.huge

local function drawn(): number
	local ok, n = pcall(function()
		return (Stats :: any).SceneTriangleCount
	end)
	return if ok and typeof(n) == "number" then n else 0
end

-- how many triangles the view should show
local function wanted(): number
	if os.clock() - listed > 1.5 then
		listed = os.clock()
		table.clear(list)
		for _, part in workspace:GetDescendants() do
			if part:IsA("PartOperation") then
				table.insert(list, part)
			end
		end
	end
	local camera = workspace.CurrentCamera
	local size = camera.ViewportSize
	local up = math.tan(math.rad(camera.FieldOfView / 2))
	local side = up * size.X / math.max(1, size.Y)
	local eye = camera.CFrame
	local slackUp, slackSide = math.sqrt(1 + up * up), math.sqrt(1 + side * side)
	local sum = 0
	for _, part in list do
		if part.Transparency >= 1 then
			continue
		end
		local p = eye:PointToObjectSpace(part.Position)
		local r, z = part.Size.Magnitude / 2, -p.Z
		if z > -r and math.abs(p.X) < z * side + r * slackSide and math.abs(p.Y) < z * up + r * slackUp then
			sum += part.TriangleCount
		end
	end
	return sum
end

-- Waits until the view is complete: as much is drawn as there should be, and nothing new has come for a moment. Weak devices draw
-- less than there is, there only the second half counts. step: told how far it is, 0 to 1. Returns after longest seconds at the latest.
function Drawn.wait(longest: number, step: ((number) -> ())?)
	local began = os.clock()
	local most, grew = 0, began
	local goal, asked = 0, -math.huge
	while os.clock() - began < longest do
		local now = drawn()
		if os.clock() - asked > 0.4 then
			goal, asked = wanted(), os.clock()
		end
		if now <= 0 then
			if os.clock() - began > 6 then
				return
			end
			task.wait(0.2)
			continue
		end
		if now > most * 1.004 + 150 then
			most, grew = now, os.clock()
		end
		local share = if goal > 0 then now / goal else 1
		if step then
			step(math.clamp(share, 0, 1))
		end
		local still = os.clock() - grew
		if share >= 0.97 and still > 0.8 then
			return
		end
		if share > 0.4 and ContentProvider.RequestQueueSize < 5 and still > 3 then
			return
		end
		task.wait(0.1)
	end
end

function Drawn.now(): (number, number)
	return drawn(), wanted()
end

return Drawn
