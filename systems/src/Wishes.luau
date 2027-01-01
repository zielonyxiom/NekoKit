--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- One value, many who want to change it: gravity, light, music volume, walking speed. The strongest wish counts, the last one to go brings the normal value back.
--
--	local state = Wishes.new({ Gravity = 196.2, Music = 0.5 })       -- the normal values, from Config
--	Wishes.want(state, "Gravity", "LowGravity", 60)                   -- key, who, value, and how strong (1 if you leave it out)
--	Wishes.want(state, "Gravity", "GiantBoss", 150, 2)
--	for _, key in Wishes.drop(state, "GiantBoss") do                  -- all wishes of one show, returns the keys it had
--		apply(key, Wishes.of(state, key))                             -- 60 again, not whatever was there before the boss
--	end
--
-- Boosts that add up: normal 1, two events that want 2 and 3 make 4, and never more than the cap. One that ends takes only its own part:
--	local cash = Wishes.sum(state, "Cash", 5)
--
-- Never "remember what I found": the second show finds the value of the first and brings that back forever.

local Wishes = {}
type Wish = { who: string, value: any, strong: number }
export type State = { normal: { [string]: any }, wishes: { [string]: { Wish } } }

function Wishes.new(normal: { [string]: any }): State
	return { normal = table.clone(normal), wishes = {} }
end

local function forget(list: { Wish }, who: string): boolean
	for i, wish in list do
		if wish.who == who then
			table.remove(list, i)
			return true
		end
	end
	return false
end

-- The same one again replaces its old wish. Two equally strong ones: the newer counts
function Wishes.want(state: State, key: string, who: string, value: any, strong: number?)
	if state.normal[key] == nil then
		error(`Wishes: no normal value for {key}, give it to Wishes.new`, 2)
	end
	local list = state.wishes[key] or {}
	state.wishes[key] = list
	forget(list, who)
	table.insert(list, { who = who, value = value, strong = strong or 1 })
end

function Wishes.drop(state: State, who: string): { string }
	local keys: { string } = {}
	for key, list in state.wishes do
		if forget(list, who) then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	return keys
end

function Wishes.of(state: State, key: string): any
	local best: Wish? = nil
	for _, wish in state.wishes[key] or {} do
		if not best or wish.strong >= best.strong then
			best = wish
		end
	end
	return if best then best.value else state.normal[key]
end

-- For numbers: what each wish adds to the normal value, all together, at most cap. "strong" plays no role here
function Wishes.sum(state: State, key: string, cap: number): number
	local all = state.normal[key]
	for _, wish in state.wishes[key] or {} do
		all += wish.value - state.normal[key]
	end
	return math.min(all, cap)
end

return Wishes
