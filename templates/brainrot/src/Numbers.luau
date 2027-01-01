--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Numbers: the shape of the economy. EXAMPLE values: change them, then run  gamekit economy  and play it.
-- Rolls themselves: ready system Loot. Offline money: Offline. Price steps: Upgrades.
local Numbers = {}

Numbers.Players = 6 -- six pens in one row, the whole server can see each other
Numbers.Gap = 6 -- a zone pays about six times the zone before it
Numbers.Zones = 12

-- The place in this list is what a save stores, so it never changes: a new rarity goes to the END, with a Rank between the others.
-- Sort and compare with Numbers.rarer, never with the place in the list.
-- Mult: income against a common one. Weight: how often. Speed: studs a second, rare ones are harder to hit
Numbers.Rarities = {
	{ Name = "Common", Rank = 10, Mult = 1, Weight = 52, Speed = 5 },
	{ Name = "Uncommon", Rank = 20, Mult = 1.5, Weight = 27, Speed = 7 },
	{ Name = "Rare", Rank = 30, Mult = 3, Weight = 14, Speed = 9 },
	{ Name = "Epic", Rank = 40, Mult = 6, Weight = 5.5, Speed = 11 },
	{ Name = "Legendary", Rank = 50, Mult = 15, Weight = 1.5, Speed = 13 },
}
-- The giant swims alone, slowly, and everybody sees it. Chance for each new creature
Numbers.Giant = { Mult = 75, Chance = 1 / 400, Speed = 4 }

-- A second roll on every catch. One in so many
Numbers.Variants = {
	{ Name = "Golden", Mult = 2, OneIn = 50 },
	{ Name = "Crystal", Mult = 4, OneIn = 500 },
	{ Name = "Rainbow", Mult = 10, OneIn = 10e3 },
}
Numbers.Sizes = {
	{ Name = "Chonky", Mult = 1.5, OneIn = 40, Scale = 1.25 },
	{ Name = "Mega", Mult = 3, OneIn = 1e3, Scale = 1.6 },
	{ Name = "Titan", Mult = 8, OneIn = 50e3, Scale = 2.1 },
}

Numbers.Sell = 120 -- seconds of its income. Selling clears space, it is no second income
Numbers.Away = { Share = 0.1, Hours = 2 } -- offline money
Numbers.Idle = { After = 10, Share = 0.2 } -- who trains without moving the aim gets a fifth

function Numbers.base(zone: number): number
	return Numbers.Gap ^ (zone - 1)
end

function Numbers.rarer(a: number, b: number): boolean
	return Numbers.Rarities[a].Rank > Numbers.Rarities[b].Rank
end

-- Money a second of one creature
function Numbers.income(zone: number, rarity: number, variant: number?, size: number?): number
	local v = if variant then Numbers.Variants[variant].Mult else 1
	local s = if size then Numbers.Sizes[size].Mult else 1
	return Numbers.base(zone) * Numbers.Rarities[rarity].Mult * v * s
end

return Numbers
