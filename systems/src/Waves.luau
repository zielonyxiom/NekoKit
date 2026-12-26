--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Buys enemies for a wave from a budget. More players and later waves mean a bigger budget, and new kinds show up over time.
--
--	local list = Waves.make(KINDS, wave, #players, math.random)
--	-- { "zombie", "zombie", "runner", ... } mixed, spawn them one by one
--
-- Every 5th wave is a hard one, the wave after it is easy. Tension needs a rest.

local Waves = {}
export type Kind = { cost: number, from: number, most: number?, weight: number? }
export type Rules = { start: number, more: number, player: number, hard: number? }

local RULES: Rules = { start = 10, more = 4, player = 0.7, hard = 5 }

function Waves.budget(wave: number, players: number, rules: Rules?): number
	local r = rules or RULES
	local b = (r.start + r.more * (wave - 1)) * (1 + r.player * (math.max(players, 1) - 1))
	if r.hard then
		if wave % r.hard == 0 then
			b *= 1.4
		elseif wave > r.hard and wave % r.hard == 1 then
			b *= 0.7
		end
	end
	return math.floor(b)
end

function Waves.make(
	kinds: { [string]: Kind },
	wave: number,
	players: number,
	random: () -> number,
	rules: Rules?
): { string }
	local left = Waves.budget(wave, players, rules)
	local ids: { string } = {}
	for id, kind in kinds do
		if kind.from <= wave and kind.cost > 0 then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	local out: { string }, have = {}, {} :: { [string]: number }
	-- a kind that is new in this wave always shows up, so players notice it
	for _, id in ids do
		if kinds[id].from == wave and kinds[id].cost <= left then
			table.insert(out, id)
			have[id] = 1
			left -= kinds[id].cost
		end
	end
	local full = false
	while not full do -- ends when nothing affordable is left, every kind costs at least something
		local sum, can = 0, {} :: { string }
		for _, id in ids do
			local kind = kinds[id]
			if kind.cost <= left and (have[id] or 0) < (kind.most or math.huge) then
				table.insert(can, id)
				sum += kind.weight or 1
			end
		end
		full = #can == 0
		if full then
			break
		end
		local at, pick = random() * sum, can[#can]
		for _, id in can do
			at -= kinds[id].weight or 1
			if at < 0 then
				pick = id
				break
			end
		end
		table.insert(out, pick)
		have[pick] = (have[pick] or 0) + 1
		left -= kinds[pick].cost
	end
	for i = #out, 2, -1 do
		local j = math.min(i, math.floor(random() * i) + 1)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

return Waves
