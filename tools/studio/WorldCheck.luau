--!strict
-- ~ nekokit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   NekoKit
--  (__/ \__)             github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	WorldCheck: finds the world mistakes nobody sees until a player does. Edit-time tool, changes nothing.

	local WorldCheck = require(path.WorldCheck)
	print(WorldCheck.report(workspace.Map))

	floating: models whose lowest point hangs above whatever is under them (trees after a terrain change, props after a move)
	walls:    cut shapes players can touch whose collision is a box or hull, so they act as an invisible wall
	loose:    parts that are not anchored and hang on nothing
	heavy:    the models with the most parts
	pile:     visible models at 0, 0, 0, usually made in advance and never hidden. Look while each event runs:
	          print(WorldCheck.report(workspace))
]]
local WorldCheck = {}

export type Result = {
	floating: { { model: Instance, gap: number } },
	walls: { BasePart },
	loose: { BasePart },
	heavy: { { model: Instance, parts: number } },
	pile: { Model },
	parts: number,
}

local function lowest(model: Instance): (Vector3?, number)
	local cf, size
	if model:IsA("Model") then
		cf, size = model:GetBoundingBox()
	elseif model:IsA("BasePart") then
		cf, size = model.CFrame, model.Size
	else
		return nil, 0
	end
	local low = math.huge
	for i = 0, 7 do
		local sign = Vector3.new(if i % 2 == 0 then 1 else -1, if i % 4 < 2 then 1 else -1, if i < 4 then 1 else -1)
		low = math.min(low, (cf * (size / 2 * sign)).Y)
	end
	return Vector3.new(cf.X, low, cf.Z), size.Magnitude
end

-- Studs of air between a thing and the ground under its middle. nil: nothing below it
function WorldCheck.gap(thing: Instance): number?
	local foot = lowest(thing)
	if not foot then
		return nil
	end
	local middle = (thing :: PVInstance):GetPivot().Position.Y
	local from = Vector3.new(foot.X, math.max(foot.Y + 0.5, middle), foot.Z)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { thing }
	local hit = workspace:Raycast(from, -Vector3.yAxis * 1000, params)
	return if hit then foot.Y - hit.Position.Y else nil
end

-- Models that can be seen within 1 stud of 0, 0, 0
function WorldCheck.pile(root: Instance): { Model }
	local found: { Model } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and d:FindFirstChildWhichIsA("BasePart", true) and d:GetPivot().Position.Magnitude < 1 then
			for _, p in d:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 1 then
					table.insert(found, d)
					break
				end
			end
		end
	end
	return found
end

-- root: the folder that holds the map. Its direct children count as things that stand on the ground.
-- gap: how many studs of air are too much. Birds, lamps and signs on walls will be listed too: read, don't fix blindly.
function WorldCheck.run(root: Instance, gap: number?): Result
	local result: Result =
		{ floating = {}, walls = {}, loose = {}, heavy = {}, pile = WorldCheck.pile(root), parts = 0 }
	local limit = gap or 0.35
	for _, thing in root:GetChildren() do
		local foot, wide = lowest(thing)
		if foot and not thing:IsA("Terrain") then
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { thing }
			local hit = workspace:Raycast(foot + Vector3.yAxis * 0.5, -Vector3.yAxis * 200, params)
			local air = if hit then hit.Distance - 0.5 else 200
			-- the ground itself has nothing below it
			if air > limit and (hit or wide < 150) then
				table.insert(result.floating, { model = thing, gap = math.round(air * 100) / 100 })
			end
		end
		local count = 0
		for _, d in thing:GetDescendants() do
			if d:IsA("BasePart") then
				count += 1
			end
		end
		table.insert(result.heavy, { model = thing, parts = count })
	end
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			result.parts += 1
			if not d.Anchored and #d:GetConnectedParts() <= 1 then
				table.insert(result.loose, d)
			end
			if d:IsA("PartOperation") and d.CanCollide then
				local kind = (d :: any).CollisionFidelity
				if kind ~= Enum.CollisionFidelity.PreciseConvexDecomposition and d.Size.Magnitude > 6 then
					table.insert(result.walls, d)
				end
			end
		end
	end
	table.sort(result.floating, function(a: any, b: any): boolean
		return a.gap > b.gap
	end)
	table.sort(result.heavy, function(a: any, b: any): boolean
		return a.parts > b.parts
	end)
	return result
end

function WorldCheck.report(root: Instance, gap: number?): string
	local r = WorldCheck.run(root, gap)
	local lines = {
		`parts {r.parts} | floating {#r.floating} | possible invisible walls {#r.walls} | loose {#r.loose} | at 0, 0, 0 {#r.pile}`,
	}
	for i = 1, math.min(15, #r.floating) do
		table.insert(lines, `  floating {r.floating[i].model:GetFullName()} gap {r.floating[i].gap}`)
	end
	for i = 1, math.min(15, #r.walls) do
		table.insert(lines, `  wall? {r.walls[i]:GetFullName()}`)
	end
	for i = 1, math.min(15, #r.loose) do
		table.insert(lines, `  loose {r.loose[i]:GetFullName()}`)
	end
	for i = 1, math.min(15, #r.pile) do
		table.insert(lines, `  at 0, 0, 0 {r.pile[i]:GetFullName()}`)
	end
	for i = 1, math.min(5, #r.heavy) do
		table.insert(lines, `  heavy {r.heavy[i].model:GetFullName()} {r.heavy[i].parts} parts`)
	end
	return table.concat(lines, "\n")
end

return WorldCheck
