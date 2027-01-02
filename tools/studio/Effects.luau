--!strict
-- ~ nekokit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   NekoKit
--  (__/ \__)             github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	Effects: what particles cost, before a phone finds out. Changes nothing.

	A phone pays for the painted area, not for the number of particles: thirty small sparks cost less than one big soft cloud.
	Painted area = Rate x average Lifetime x average Size squared, in square studs that are drawn all the time.

	In the command bar or through the Studio MCP:
	local Effects = require(path.Effects)
	print(Effects.report(workspace.Boss))               -- every emitter, the dearest first, and what looks wrong
	print(Effects.compare(oldModel, newModel))          -- did the new look get dearer?

	EmitCount and other attributes of your own scripts are not read: bursts count as if they ran with their Rate.
]]
local Effects = {}

export type One = { name: string, area: number, alive: number, wrong: { string } }

-- The size along the life goes in straight lines from key to key. This is the average of its square
function Effects.square(size: NumberSequence): number
	local keys, sum = size.Keypoints, 0
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		sum += (b.Time - a.Time) * (a.Value * a.Value + a.Value * b.Value + b.Value * b.Value) / 3
	end
	return sum
end

local function clear(sequence: NumberSequence): boolean
	for _, key in sequence.Keypoints do
		if key.Value < 0.98 then
			return false
		end
	end
	return true
end

function Effects.of(dots: ParticleEmitter): One
	local alive = dots.Rate * (dots.Lifetime.Min + dots.Lifetime.Max) / 2
	local wrong = {}
	if dots.Texture == "" then
		table.insert(wrong, "no Texture, nothing is drawn")
	elseif clear(dots.Transparency) then
		table.insert(wrong, "fully clear, costs and shows nothing")
	end
	if dots.LightEmission > 0.8 then
		table.insert(wrong, "LightEmission near 1 vanishes before a bright sky")
	end
	return { name = dots:GetFullName(), area = alive * Effects.square(dots.Size), alive = alive, wrong = wrong }
end

function Effects.list(root: Instance): { One }
	local all: { One } = {}
	local function add(thing: Instance)
		if thing:IsA("ParticleEmitter") then
			table.insert(all, Effects.of(thing))
		end
	end
	add(root)
	for _, thing in root:GetDescendants() do
		add(thing)
	end
	table.sort(all, function(a, b)
		return a.area > b.area
	end)
	return all
end

function Effects.sum(root: Instance): (number, number)
	local area, alive = 0, 0
	for _, one in Effects.list(root) do
		area += one.area
		alive += one.alive
	end
	return area, alive
end

function Effects.report(root: Instance): string
	local area, alive = Effects.sum(root)
	local list = Effects.list(root)
	local lines =
		{ string.format("Effects: %d emitters, %.0f square studs painted, %.0f particles alive", #list, area, alive) }
	for i, one in list do
		if i <= 15 or #one.wrong > 0 then
			local more = if #one.wrong > 0 then "  ! " .. table.concat(one.wrong, ", ") else ""
			table.insert(lines, string.format("%7.1f  %5.0f alive  %s%s", one.area, one.alive, one.name, more))
		end
	end
	return table.concat(lines, "\n")
end

function Effects.compare(old: Instance, new: Instance): string
	local a, many = Effects.sum(old)
	local b, more = Effects.sum(new)
	local say = if a <= 0 then "there was nothing before" else string.format("%.0f%% of the old area", b / a * 100)
	return string.format(
		"Effects: %.0f square studs before, %.0f now: %s. Particles alive: %.0f before, %.0f now",
		a,
		b,
		say,
		many,
		more
	)
end

return Effects
