--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Weighted drops with a promise: after `pity` tries without something rare, the next one is rare.
--
--	local table = { { id = "wood", weight = 90 }, { id = "gem", weight = 9 }, { id = "crown", weight = 1, rare = true } }
--	local id = Loot.roll(table, state, math.random(), 50, luck)
--	Loot.odds(table, luck)      -- { wood = 0.9, ... } for the sign next to the chest
--
-- Free drops only, unless you know the rules: paid random items need shown odds and are blocked in some regions.
-- Roll on the server. The client only gets the result.

local Loot = {}
export type Entry = { id: string, weight: number, rare: boolean? }
export type State = { dry: number }

function Loot.new(): State
	return { dry = 0 }
end

-- luck 1 is normal. 2 makes the rare ones twice as heavy, the common ones stay
local function heavy(entry: Entry, luck: number): number
	return if entry.rare then entry.weight * luck else entry.weight
end

function Loot.odds(entries: { Entry }, luck: number?): { [string]: number }
	local sum, out = 0, {} :: { [string]: number }
	for _, e in entries do
		sum += heavy(e, luck or 1)
	end
	for _, e in entries do
		out[e.id] = (out[e.id] or 0) + heavy(e, luck or 1) / sum
	end
	return out
end

-- random: 0 to 1, from math.random(). state and pity are for one kind of chest
function Loot.roll(entries: { Entry }, state: State, random: number, pity: number?, luck: number?): string
	local must = pity ~= nil and state.dry >= pity
	local pool: { Entry } = {}
	for _, e in entries do
		if not must or e.rare then
			table.insert(pool, e)
		end
	end
	if #pool == 0 then
		pool = entries
	end
	local sum = 0
	for _, e in pool do
		sum += heavy(e, luck or 1)
	end
	local at, got = random * sum, pool[#pool]
	for _, e in pool do
		at -= heavy(e, luck or 1)
		if at < 0 then
			got = e
			break
		end
	end
	state.dry = if got.rare then 0 else state.dry + 1
	return got.id
end

return Loot
