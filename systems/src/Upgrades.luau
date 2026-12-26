--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Prices that grow, buying many at once, and what a level is worth.
--
--	local def: Upgrades.Def = { base = 10, growth = 1.15, most = 100, value = 1, add = 0.5 }
--	Upgrades.price(def, level)               -- the next level
--	Upgrades.many(def, level, money)         -- how many you can pay, and what they cost together
--	Upgrades.value(def, level)               -- 1, 1.5, 2 ...
--
-- growth 1.07 to 1.15 is usual. How long players wait for each level: `gamekit economy`.

local Upgrades = {}
export type Def = { base: number, growth: number, most: number?, value: number, add: number?, times: number? }

function Upgrades.price(def: Def, level: number): number
	return math.floor(def.base * def.growth ^ level + 0.5)
end

function Upgrades.full(def: Def, level: number): boolean
	return def.most ~= nil and level >= def.most
end

-- The price is counted level by level, so the button and the bill are always the same number
function Upgrades.many(def: Def, level: number, money: number, wanted: number?): (number, number)
	local n, cost = 0, 0
	while n < (wanted or 1000) and not Upgrades.full(def, level + n) do
		local price = Upgrades.price(def, level + n)
		if cost + price > money or price <= 0 then
			break
		end
		cost += price
		n += 1
	end
	return n, cost
end

function Upgrades.value(def: Def, level: number): number
	return (def.value + (def.add or 0) * level) * (def.times or 1) ^ level
end

return Upgrades
