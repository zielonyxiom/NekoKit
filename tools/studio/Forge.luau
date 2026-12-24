--!strict
-- ~ prepkit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   Roblox Prepkit
--  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Forge: builds chunky low-poly shapes in Studio from point clouds.
-- Every shape is the convex hull of its points, cut out of a block, so nothing has to be uploaded.
-- Edit-time tool only. The game never requires this module.

local Forge = {}

export type Piece = { group: string, points: { Vector3 } }

-- Outward facing planes of the convex hull. Brute force is fine for the ~20 points we use.
function Forge.planes(points: { Vector3 }): { { n: Vector3, d: number } }
	local out = {}
	local count = #points
	for i = 1, count - 2 do
		for j = i + 1, count - 1 do
			for k = j + 1, count do
				local cross = (points[j] - points[i]):Cross(points[k] - points[i])
				if cross.Magnitude > 1e-4 then
					local n = cross.Unit
					local d = n:Dot(points[i])
					local above, below = false, false
					for _, p in points do
						local s = n:Dot(p) - d
						if s > 1e-3 then
							above = true
						elseif s < -1e-3 then
							below = true
						end
					end
					if above ~= below then
						if above then
							n, d = -n, -d
						end
						local known = false
						for _, q in out do
							if q.n:Dot(n) > 0.9995 and math.abs(q.d - d) < 0.02 then
								known = true
								break
							end
						end
						if not known then
							table.insert(out, { n = n, d = d })
						end
					end
				end
			end
		end
	end
	return out
end

local function block(size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end
Forge.block = block

-- One convex solid at its real position.
-- upright: turns the part's own frame so wood grain runs up the trunk.
function Forge.convex(points: { Vector3 }, scratch: Instance, upright: boolean?): BasePart
	local lo, hi = points[1], points[1]
	for _, p in points do
		lo = lo:Min(p)
		hi = hi:Max(p)
	end
	local size = hi - lo
	local base = if upright
		then block(Vector3.new(size.Y, size.X, size.Z), CFrame.new((lo + hi) / 2) * CFrame.Angles(0, 0, math.pi / 2))
		else block(size, CFrame.new((lo + hi) / 2))
	base.Parent = scratch
	local reach = (hi - lo).Magnitude * 2.2
	local cutters = {}
	for _, q in Forge.planes(points) do
		if math.max(math.abs(q.n.X), math.abs(q.n.Y), math.abs(q.n.Z)) < 0.9999 then
			local mid = (lo + hi) / 2
			local onPlane = mid + q.n * (q.d - q.n:Dot(mid))
			local up = if math.abs(q.n.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
			table.insert(cutters, block(Vector3.one * reach, CFrame.lookAlong(onPlane + q.n * reach / 2, q.n, up)))
		end
	end
	if #cutters == 0 then
		return base
	end
	local solid = base:SubtractAsync(cutters, Enum.CollisionFidelity.Hull, Enum.RenderFidelity.Automatic)
	base:Destroy()
	solid.Parent = scratch
	return solid
end

-- Joins solids into one part. The parts passed in are destroyed.
function Forge.join(solids: { BasePart }, collision: Enum.CollisionFidelity?): BasePart
	local first = solids[1]
	if #solids == 1 then
		return first
	end
	local rest = table.move(solids, 2, #solids, 1, {})
	local u = first:UnionAsync(rest, collision or Enum.CollisionFidelity.Hull, Enum.RenderFidelity.Automatic)
	u.Parent = first.Parent
	for _, s in solids do
		s:Destroy()
	end
	return u
end

function Forge.finish(part: BasePart, name: string, color: string, material: Enum.Material): BasePart
	part.Name = name
	part.Anchored = true
	if part:IsA("PartOperation") then
		part.UsePartColor = true
		part.SmoothingAngle = 0
	end
	part.Color = Color3.fromHex(color)
	part.Material = material
	return part
end

function Forge.ring(c: Vector3, r: number, k: number, axis: Vector3?, rot: number?): { Vector3 }
	local frame = CFrame.new(c)
	if axis and axis.Unit:Dot(Vector3.yAxis) < 0.9999 then
		frame = CFrame.fromRotationBetweenVectors(Vector3.yAxis, axis.Unit) + c
	end
	local out = {}
	for i = 0, k - 1 do
		local a = (rot or 0) + i * 2 * math.pi / k
		table.insert(out, frame * Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
	end
	return out
end

local function append(a: { Vector3 }, b: { Vector3 }): { Vector3 }
	return table.move(b, 1, #b, #a + 1, table.clone(a))
end

function Forge.limb(out: { Piece }, group: string, pts: { Vector3 }, rad: { number }, k: number)
	local rings = {}
	for i, p in pts do
		local axis = pts[math.min(i + 1, #pts)] - pts[math.max(i - 1, 1)]
		rings[i] = Forge.ring(p, rad[i], k, axis, if k == 4 then math.pi / 4 else 0)
	end
	for i = 1, #rings - 1 do
		table.insert(out, { group = group, points = append(rings[i], rings[i + 1]) })
	end
end

-- Trunk with flat rings. The part between y0 and y1 becomes the notch zone.
function Forge.trunk(out: { Piece }, pts: { Vector3 }, rad: { number }, y0: number, y1: number)
	local function at(y: number): (Vector3, number)
		for i = 1, #pts - 1 do
			if y >= pts[i].Y - 1e-6 and y <= pts[i + 1].Y + 1e-6 then
				local t = (y - pts[i].Y) / (pts[i + 1].Y - pts[i].Y)
				return pts[i]:Lerp(pts[i + 1], t), rad[i] + (rad[i + 1] - rad[i]) * t
			end
		end
		error("height outside trunk")
	end
	local ys = { y0, y1 }
	for _, p in pts do
		table.insert(ys, p.Y)
	end
	table.sort(ys)
	for i = 1, #ys - 1 do
		if ys[i + 1] - ys[i] > 1e-3 then
			local ca, ra = at(ys[i])
			local cb, rb = at(ys[i + 1])
			local group = if ys[i + 1] <= y0 + 1e-6 then "Base" elseif ys[i] >= y1 - 1e-6 then "Upper" else "Notch"
			table.insert(out, { group = group, points = append(Forge.ring(ca, ra, 6), Forge.ring(cb, rb, 6)) })
		end
	end
	local cLo, rLo = at(y0)
	local cHi, rHi = at(y1)
	return cLo, rLo, cHi, rHi
end

function Forge.roots(out: { Piece }, rng: Random, n: number, r: number, len: number, h: number)
	local a0 = rng:NextNumber(0, 6)
	for i = 0, n - 1 do
		local a = a0 + i * 2 * math.pi / n + rng:NextNumber(-0.25, 0.25)
		local l = len * rng:NextNumber(0.8, 1.15)
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		Forge.limb(out, "Base", {
			d * r * 0.3 + Vector3.yAxis * h,
			d * (r + 0.35 * l) + Vector3.yAxis * h * 0.33,
			d * (r + l) + Vector3.yAxis * 0.05,
		}, { r * 0.42, r * 0.36, 0.16 }, 4)
	end
end

-- Crumpled leaf block: hull of jittered points on a rounded box.
function Forge.clump(out: { Piece }, rng: Random, group: string, c: Vector3, s: Vector3)
	local frame = CFrame.new(c)
		* CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
		* CFrame.Angles(rng:NextNumber(-0.35, 0.35), 0, 0)
	local points = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local v = Vector3.new(
					sx * rng:NextNumber(0.58, 0.95),
					sy * rng:NextNumber(0.55, 0.92),
					sz * rng:NextNumber(0.58, 0.95)
				)
				table.insert(points, frame * (v * s))
			end
		end
	end
	-- a few bulges so the faces crumple instead of staying a box
	for _, d in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis, Vector3.yAxis } do
		local v = d * rng:NextNumber(0.95, 1.1)
			+ Vector3.new(rng:NextNumber(-0.35, 0.35), rng:NextNumber(-0.3, 0.3), rng:NextNumber(-0.35, 0.35))
		table.insert(points, frame * (v * s))
	end
	table.insert(out, { group = group, points = points })
end

return Forge
