--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Building on a grid: what fits where, turning, taking away, saving.
--
--	local plot = Placement.new(20, 20)
--	local id = Placement.put(plot, SIZES, "sofa", x, z, turn)     -- turn: 0 to 3, a quarter each
--	if not id then showRed() end
--	local save = Placement.save(plot)
--
-- x and z are the corner with the smallest numbers, counted from 1. Client and server run the same code:
-- the client to color the preview, the server to decide.

local Placement = {}
export type Sizes = { [string]: { x: number, z: number } }
export type Thing = { name: string, x: number, z: number, turn: number }
export type Plot = { x: number, z: number, things: { [number]: Thing }, cells: { [number]: number }, last: number }

function Placement.new(x: number, z: number): Plot
	return { x = x, z = z, things = {}, cells = {}, last = 0 }
end

local function whole(n: any): boolean
	return type(n) == "number" and n == n and n % 1 == 0 and math.abs(n) < 1e6
end

local function each(plot: Plot, sizes: Sizes, thing: Thing, fn: (cell: number) -> boolean?): boolean
	local size = sizes[thing.name]
	local wide, deep = size.x, size.z
	if thing.turn % 2 == 1 then
		wide, deep = deep, wide
	end
	for x = thing.x, thing.x + wide - 1 do
		for z = thing.z, thing.z + deep - 1 do
			if x < 1 or z < 1 or x > plot.x or z > plot.z or fn((x - 1) * plot.z + z) == false then
				return false
			end
		end
	end
	return true
end

-- ignore: a thing that is being moved doesn't stand in its own way
function Placement.fits(
	plot: Plot,
	sizes: Sizes,
	name: string,
	x: number,
	z: number,
	turn: number,
	ignore: number?
): boolean
	if not sizes[name] or not (whole(x) and whole(z) and whole(turn)) then
		return false
	end
	return each(plot, sizes, { name = name, x = x, z = z, turn = turn }, function(cell)
		local there = plot.cells[cell]
		return there == nil or there == ignore
	end)
end

function Placement.put(plot: Plot, sizes: Sizes, name: string, x: number, z: number, turn: number): number?
	if not Placement.fits(plot, sizes, name, x, z, turn) then
		return nil
	end
	plot.last += 1
	local id = plot.last
	plot.things[id] = { name = name, x = x, z = z, turn = turn % 4 }
	each(plot, sizes, plot.things[id], function(cell)
		plot.cells[cell] = id
		return true
	end)
	return id
end

function Placement.take(plot: Plot, sizes: Sizes, id: number): Thing?
	local thing = plot.things[id]
	if not thing then
		return nil
	end
	each(plot, sizes, thing, function(cell)
		plot.cells[cell] = nil
		return true
	end)
	plot.things[id] = nil
	return thing
end

function Placement.move(plot: Plot, sizes: Sizes, id: number, x: number, z: number, turn: number): boolean
	local thing = plot.things[id]
	if not thing or not Placement.fits(plot, sizes, thing.name, x, z, turn, id) then
		return false
	end
	Placement.take(plot, sizes, id)
	plot.things[id] = { name = thing.name, x = x, z = z, turn = turn % 4 }
	each(plot, sizes, plot.things[id], function(cell)
		plot.cells[cell] = id
		return true
	end)
	return true
end

function Placement.save(plot: Plot): { { any } }
	local ids: { number } = {}
	for id in plot.things do
		table.insert(ids, id)
	end
	table.sort(ids)
	local out: { { any } } = {}
	for _, id in ids do
		local t = plot.things[id]
		table.insert(out, { t.name, t.x, t.z, t.turn } :: { any })
	end
	return out
end

-- Things that no longer exist or no longer fit come back in the second list. Give them back to the player
function Placement.load(x: number, z: number, sizes: Sizes, saved: { { any } }): (Plot, { string })
	local plot, lost = Placement.new(x, z), {} :: { string }
	for _, t in saved do
		if not Placement.put(plot, sizes, t[1], t[2], t[3], t[4]) then
			table.insert(lost, tostring(t[1]))
		end
	end
	return plot, lost
end

return Placement
