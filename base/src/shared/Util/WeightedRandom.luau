--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Weighted picks with optional luck and pity. Server only for anything that pays out.

	`rng` returns a float in [0, 1). On the server pass `function() return Random:NextNumber() end`
	from a Random you own; tests pass a fixed sequence.

	Luck multiplies the weight of every entry whose rank >= luckFromRank.
	Never show players a "chance" you did not compute here: `odds()` is the single source for the UI.
]]

export type Entry<T> = { value: T, weight: number, rank: number? }
export type Options = { luck: number?, luckFromRank: number? }

local WeightedRandom = {}

local function effectiveWeight<T>(entry: Entry<T>, options: Options?): number
	local w = entry.weight
	if options and options.luck and options.luckFromRank and (entry.rank or 0) >= options.luckFromRank then
		w *= options.luck
	end
	return w
end

function WeightedRandom.odds<T>(entries: { Entry<T> }, options: Options?): { number }
	local total = 0
	local weights = table.create(#entries, 0)
	for i, entry in entries do
		local w = effectiveWeight(entry, options)
		assert(w >= 0 and w == w, "weights must be finite and non-negative")
		weights[i] = w
		total += w
	end
	assert(total > 0, "WeightedRandom: total weight is zero")
	for i, w in weights do
		weights[i] = w / total
	end
	return weights
end

function WeightedRandom.pick<T>(entries: { Entry<T> }, rng: () -> number, options: Options?): (T, number)
	local odds = WeightedRandom.odds(entries, options)
	local roll = rng()
	local acc = 0
	for i, p in odds do
		acc += p
		if roll < acc then
			return entries[i].value, i
		end
	end
	-- Floating point tail: return the last entry with non-zero odds.
	for i = #odds, 1, -1 do
		if odds[i] > 0 then
			return entries[i].value, i
		end
	end
	error("unreachable")
end

--[[
	Pity: after `threshold` misses of rank >= pityRank, the next pick is forced from that tier.
	The caller stores `misses` in the profile so pity survives rejoining.
]]
function WeightedRandom.pickWithPity<T>(
	entries: { Entry<T> },
	rng: () -> number,
	misses: number,
	threshold: number,
	pityRank: number,
	options: Options?
): (T, number, number)
	if misses + 1 >= threshold then
		local pool: { Entry<T> } = {}
		local map: { number } = {}
		for i, entry in entries do
			if (entry.rank or 0) >= pityRank then
				table.insert(pool, entry)
				table.insert(map, i)
			end
		end
		if #pool > 0 then
			local value, j = WeightedRandom.pick(pool, rng, options)
			return value, map[j], 0
		end
	end
	local value, i = WeightedRandom.pick(entries, rng, options)
	local hit = (entries[i].rank or 0) >= pityRank
	return value, i, if hit then 0 else misses + 1
end

return table.freeze(WeightedRandom)
