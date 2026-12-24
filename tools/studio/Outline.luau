--!strict
-- ~ prepkit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   Roblox Prepkit
--  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Measures the real outline of a model that is shown as a picture: the points on its surface that stick out the farthest.
-- Written into the attribute Hull. tools/client/Icon reads it, so every picture fills its frame and sits in the middle. Edit-time only.
local dirs = {}
for i = 0, 95 do
	local y = 1 - (i + 0.5) / 96 * 2
	local r, a = math.sqrt(1 - y * y), i * 2.39996
	table.insert(dirs, Vector3.new(math.cos(a) * r, y, math.sin(a) * r))
end
return function(src: Model): number
	local m = src:Clone()
	local parts = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanQuery = true, d.Transparency < 1
			table.insert(parts, d)
		end
	end
	m:PivotTo(CFrame.new(0, 4000, 0))
	m.Parent = workspace
	local cf, size = m:GetBoundingBox()
	local only = RaycastParams.new()
	only.FilterType, only.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { m }
	local pivot = m:GetPivot()
	local points: { Vector3 } = {}
	for _, d in parts do
		if d.Transparency < 1 and d:IsA("Part") and d.Shape == Enum.PartType.Block then
			for i = 0, 7 do
				local sign =
					Vector3.new(if i % 2 == 0 then 1 else -1, if i % 4 < 2 then 1 else -1, if i < 4 then 1 else -1)
				local corner: Vector3 = pivot:PointToObjectSpace((d.CFrame * CFrame.new(d.Size / 2 * sign)).Position)
				table.insert(points, corner)
			end
		end
	end
	local N = 34
	local half = size / 2 + Vector3.one * 0.05
	for axis, dir in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		local u = if axis == 1 then Vector3.yAxis else Vector3.xAxis
		local v = if axis == 3 then Vector3.yAxis else Vector3.zAxis
		local long = (half * dir).Magnitude
		for _, sign in { -1, 1 } do
			for i = 0, N do
				for j = 0, N do
					local from = dir * sign * (long + 0.5)
						+ u * ((i / N * 2 - 1) * (half * u).Magnitude)
						+ v * ((j / N * 2 - 1) * (half * v).Magnitude)
					local hit = workspace:Raycast(cf * from, cf:VectorToWorldSpace(-dir * sign * (2 * long + 1)), only)
					if hit then
						local spot: Vector3 = pivot:PointToObjectSpace(hit.Position)
						table.insert(points, spot)
					end
				end
			end
		end
	end
	m:Destroy()
	if #points < 8 then
		return 0
	end
	local words, seen = {}, {}
	for _, d in dirs do
		local best, which = -math.huge, 1
		for i, p in points do
			local far = p:Dot(d)
			if far > best then
				best, which = far, i
			end
		end
		if seen[which] then
			continue
		end
		seen[which] = true
		local p = points[which]
		table.insert(words, string.format("%.2f,%.2f,%.2f", p.X, p.Y, p.Z))
	end
	src:SetAttribute("Hull", table.concat(words, ";"))
	return #words
end
