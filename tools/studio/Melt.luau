--!nocheck
-- ~ prepkit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   Roblox Prepkit
--  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Melt: joins everything of one color and material in a model (fewer parts, same look).
-- Joining cut shapes is heavy: one or two models per call, never while a playtest runs, save the place first.
-- Things that players touch need CollisionFidelity PreciseConvexDecomposition afterwards, or they become one big invisible wall.
-- Models named in OWN and tagged Spin keep their parts to themselves.
local Forge = require(script.Parent.Forge)
-- Parts with these names are never joined (put your own marker parts here: spawn spots, screens, lights).
local KEEP = { Spot = true, Screen = true, Light = true }
return function(m, own, keep)
	own, keep = own or {}, keep or {}
	local groups, n = {}, 0
	for _, p in m:GetDescendants() do
		if
			p:IsA("BasePart")
			and not p:IsA("Seat")
			and not KEEP[p.Name]
			and not keep[p.Name]
			and p.Transparency < 1
			and #p:GetChildren() == 0
		then
			local top = p.Parent
			while top ~= m and not own[top.Name] and not game.CollectionService:HasTag(top, "Spin") do
				top = top.Parent
			end
			local k = top:GetDebugId()
				.. p.Color:ToHex()
				.. p.Material.Name
				.. tostring(p.Transparency)
				.. tostring(p.CanCollide)
			groups[k] = groups[k] or { top = top }
			table.insert(groups[k], p)
		end
	end
	for _, g in groups do
		local a = g[1]
		local c, mt, nm, col, sh = a.Color:ToHex(), a.Material, a.Name, a.CanCollide, a.CastShadow
		for i = 1, #g, 40 do
			local part = {}
			for k = i, math.min(#g, i + 39) do
				part[#part + 1] = g[k]
			end
			if #part > 1 then
				local j = Forge.finish(Forge.join(part), nm, c, mt)
				j.CanCollide, j.CastShadow, j.Anchored, j.Parent = col, sh, true, g.top
				task.wait(0.05)
			end
			n += 1
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("Model") and #d:GetChildren() == 0 then
			d:Destroy()
		end
	end
	return n
end
