--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Quests that change every day. The same player gets the same quests on every server, without saving a list.
--
--	Quests.refresh(state, DEFS, Daily.today(os.time()), player.UserId, 3)   -- on join, and when the day changes
--	Quests.event(state, DEFS, "chop", 1)                                    -- the game says what happened
--	if Quests.claim(state, DEFS, "chop_50") == "ok" then give(DEFS.chop_50.reward) end
--
-- Send events from the server only, or players finish quests by themselves.

local Quests = {}
export type Def = { event: string, goal: number, weight: number?, needs: number?, reward: any }
export type Defs = { [string]: Def }
export type State = { day: number, list: { { id: string, have: number, done: boolean } } }

function Quests.new(): State
	return { day = -1, list = {} }
end

-- Small number generator, so the choice doesn't depend on Random or on the server
-- Days and players are close numbers. Without mixing, the choice walks through the list in steps instead of jumping
local function mixed(day: number, userId: number): number
	local h = bit32.bxor(day * 1664525 % 2 ^ 32, userId % 2 ^ 32)
	for _ = 1, 3 do
		h = bit32.bxor(h, bit32.rshift(h, 15)) * 1103515 % 2 ^ 32
		h = bit32.bxor(h, bit32.rshift(h, 13))
	end
	return h
end

local function numbers(seed: number): () -> number
	local s = seed % 2147483647
	if s <= 0 then
		s += 2147483646
	end
	return function()
		s = s * 48271 % 2147483647
		return s / 2147483647
	end
end

-- level: quests with a higher `needs` stay away. Two quests of one day never want the same event
function Quests.refresh(state: State, defs: Defs, day: number, userId: number, count: number, level: number?): boolean
	-- An older day comes from a server whose clock is a little behind. It must not throw today's progress away
	if day <= state.day then
		return false
	end
	local pool: { string } = {}
	for id, def in defs do
		if (def.needs or 0) <= (level or 0) then
			table.insert(pool, id)
		end
	end
	table.sort(pool)
	local roll = numbers(mixed(day, userId))
	state.day, state.list = day, {}
	while #state.list < count and #pool > 0 do
		local sum = 0
		for _, id in pool do
			sum += defs[id].weight or 1
		end
		local at, pick = roll() * sum, pool[#pool]
		for _, id in pool do
			at -= defs[id].weight or 1
			if at < 0 then
				pick = id
				break
			end
		end
		table.insert(state.list, { id = pick, have = 0, done = false })
		for i = #pool, 1, -1 do
			if defs[pool[i]].event == defs[pick].event then
				table.remove(pool, i)
			end
		end
	end
	return true
end

-- Returns the ids that were finished by this event, for a sound and a message
function Quests.event(state: State, defs: Defs, event: string, amount: number): { string }
	local finished: { string } = {}
	if amount ~= amount or amount <= 0 then
		return finished
	end
	for _, quest in state.list do
		local def = defs[quest.id]
		if def and def.event == event and quest.have < def.goal then
			quest.have = math.min(def.goal, quest.have + amount)
			if quest.have >= def.goal then
				table.insert(finished, quest.id)
			end
		end
	end
	return finished
end

function Quests.claim(state: State, defs: Defs, id: string): "ok" | "not_yet" | "already" | "unknown"
	for _, quest in state.list do
		if quest.id == id and defs[id] then
			if quest.done then
				return "already"
			elseif quest.have < defs[id].goal then
				return "not_yet"
			end
			quest.done = true
			return "ok"
		end
	end
	return "unknown"
end

return Quests
