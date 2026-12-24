--!strict
-- ~ prepkit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   Roblox Prepkit
--  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Audit: finds surfaces that flicker. It shoots rays at a model from many sides; when two parts of a
-- different color answer at the same depth with the same normal, those faces fight for the same pixels.
local Audit = {}
function Audit.run(source: Model, step: number?, repair: boolean?): { [string]: { n: number, at: Vector3 } }
	local copy = source:Clone()
	local list, twin, all = {}, {}, source:GetDescendants()
	for i, p in copy:GetDescendants() do
		twin[p] = all[i]
	end
	local pairsFound = {}
	for _, p in copy:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Transparency > 0.95 then
				p:Destroy()
				continue
			end
			p.Anchored, p.CanQuery, p.CollisionGroup = true, true, "Default"
			if p:IsA("PartOperation") then
				pcall(function()
					(p :: any).CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
				end)
			end
			table.insert(list, p)
		end
	end
	local home = copy:GetPivot().Position
	copy:PivotTo(copy:GetPivot() + Vector3.new(0, 900, 0))
	copy.Parent = workspace
	task.wait(0.1)
	local cf, size = copy:GetBoundingBox()
	local reach = size.Magnitude / 2 + 2
	local gap = step or math.clamp(size.Magnitude / 60, 0.12, 0.45)
	local include, without = RaycastParams.new(), RaycastParams.new()
	include.FilterType, include.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { copy }
	without.FilterType = Enum.RaycastFilterType.Exclude
	local found: { [string]: { n: number, at: Vector3 } } = {}
	local dirs = {}
	for _, v in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		table.insert(dirs, v)
		table.insert(dirs, -v)
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			table.insert(dirs, Vector3.new(x, 0.7, z).Unit)
			table.insert(dirs, Vector3.new(x * 0.4, 0.2, z).Unit)
		end
	end
	for _, dir in dirs do
		local frame = CFrame.lookAlong(
			cf.Position + dir * reach,
			-dir,
			if math.abs(dir.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
		)
		local n = 0
		for a = -reach, reach, gap do
			for b = -reach, reach, gap do
				local from = (frame * CFrame.new(a + 0.031, b + 0.017, 0)).Position
				local one = workspace:Raycast(from, -dir * reach * 2, include)
				if one then
					without.FilterDescendantsInstances = { one.Instance, workspace.Terrain }
					local two = workspace:Raycast(from, -dir * reach * 2, without)
					if
						two
						and two.Distance - one.Distance < 0.012
						and two.Normal:Dot(one.Normal) > 0.995
						and (two.Instance.Color ~= one.Instance.Color or two.Instance.Material ~= one.Instance.Material)
					then
						local x, y = one.Instance.Name, two.Instance.Name
						local key = if x < y then x .. "+" .. y else y .. "+" .. x
						local f = found[key] or { n = 0, at = one.Position - Vector3.new(0, 900, 0) }
						f.n += 1
						local small, big = one.Instance, two.Instance
						if small.Size.X * small.Size.Y * small.Size.Z > big.Size.X * big.Size.Y * big.Size.Z then
							small, big = big, small
						end
						local mark: { n: number, normal: Vector3 } = pairsFound[small] or { n = 0, normal = one.Normal }
						mark.n += 1
						pairsFound[small] = mark
						found[key] = f
					end
				end
			end
			n += 1
			if n % 25 == 0 then
				task.wait()
			end
		end
	end
	if repair then
		for small, mark in pairsFound :: { [any]: { n: number, normal: Vector3 } } do
			if mark.n >= 2 and twin[small] then
				(twin[small] :: BasePart).CFrame += mark.normal * 0.025
			end
		end
	end
	copy:Destroy()
	return found
end

-- Lifts the smaller of two fighting parts a hair out of the bigger one, until the model is clean.
function Audit.fix(source: Model): number
	local left = 0
	for _ = 1, 4 do
		left = 0
		for _, f in Audit.run(source, nil, true) do
			if f.n >= 2 then
				left += f.n
			end
		end
		if left == 0 then
			break
		end
	end
	return left
end
return Audit
