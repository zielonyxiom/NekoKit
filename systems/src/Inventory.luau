--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- A bag with slots, stacks and a limit. All or nothing: either everything fits, or nothing changes.
--
--	local bag = Inventory.new(20)
--	if Inventory.add(bag, ITEMS, "wood", 30) then ... end
--	if Inventory.swap(bag, ITEMS, { wood = 20, nail = 5 }, { chair = 1 }) then ... end   -- crafting
--
-- Every slot is { id, n }. A free one has n = 0, never nil: holes in a list get lost when it is saved.

local Inventory = {}
export type Items = { [string]: { stack: number? } }
export type Slot = { id: string, n: number }
export type Bag = { size: number, slots: { Slot } }

function Inventory.new(size: number): Bag
	local slots: { Slot } = {}
	for i = 1, size do
		slots[i] = { id = "", n = 0 }
	end
	return { size = size, slots = slots }
end

local function whole(n: number): boolean
	return n == n and n > 0 and n < 2 ^ 31 and n % 1 == 0
end

function Inventory.count(bag: Bag, id: string): number
	local n = 0
	for _, slot in bag.slots do
		if slot.id == id then
			n += slot.n
		end
	end
	return n
end

-- Also makes a bag longer when size was raised, for example by an upgrade.
-- Got it smaller? What lies beyond the end stays until the player takes it out, nothing is thrown away
local function copy(bag: Bag): { Slot }
	local out: { Slot } = {}
	for i = 1, math.max(bag.size, #bag.slots) do
		local slot = bag.slots[i]
		out[i] = if slot then { id = slot.id, n = slot.n } else { id = "", n = 0 }
	end
	return out
end

local function put(slots: { Slot }, size: number, stack: number, id: string, n: number): boolean
	for _, slot in slots do
		if slot.id == id and slot.n > 0 and slot.n < stack then
			local more = math.min(n, stack - slot.n)
			slot.n += more
			n -= more
		end
	end
	for i, slot in slots do
		if n > 0 and slot.n == 0 and i <= size then
			local more = math.min(n, stack)
			slot.id, slot.n = id, more
			n -= more
		end
	end
	return n == 0
end

local function take(slots: { Slot }, id: string, n: number): boolean
	for i = #slots, 1, -1 do
		local slot = slots[i]
		if slot.id == id then
			local less = math.min(n, slot.n)
			slot.n -= less
			n -= less
			if slot.n == 0 then
				slot.id = ""
			end
		end
	end
	return n == 0
end

-- Take some things and get others, in one step
function Inventory.swap(bag: Bag, items: Items, less: { [string]: number }, more: { [string]: number }): boolean
	local slots = copy(bag)
	for id, n in less do
		if not whole(n) or not take(slots, id, n) then
			return false
		end
	end
	for id, n in more do
		local item = items[id]
		if not item or not whole(n) or not put(slots, bag.size, item.stack or 1, id, n) then
			return false
		end
	end
	bag.slots = slots
	return true
end

function Inventory.add(bag: Bag, items: Items, id: string, n: number): boolean
	return Inventory.swap(bag, items, {}, { [id] = n })
end

function Inventory.remove(bag: Bag, items: Items, id: string, n: number): boolean
	return Inventory.swap(bag, items, { [id] = n }, {})
end

-- Drag and drop: the same thing fills up, other things change places
function Inventory.move(bag: Bag, items: Items, from: number, to: number): boolean
	local a, b = bag.slots[from], bag.slots[to]
	if from == to or not a or not b or a.n == 0 or to > bag.size then
		return false
	end
	if b.id ~= a.id then
		bag.slots[from], bag.slots[to] = b, a
		return true
	end
	local item = items[a.id]
	local more = math.min(a.n, (if item then item.stack or 1 else 1) - b.n)
	if more <= 0 then
		return false
	end
	b.n += more
	a.n -= more
	if a.n == 0 then
		a.id = ""
	end
	return true
end

return Inventory
