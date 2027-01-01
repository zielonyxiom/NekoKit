--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Things that multiply for a while: 2x coins for 10 minutes. The time only runs while the player plays.
--
--	Boosts.add(state, "coins2x", "coins", 2, 600)
--	Boosts.tick(state, dt)                       -- once a second, on the server
--	local pay = 10 * Boosts.of(state, "coins")
--
-- The same boost bought and for free (an event, an admin) gets two entries, the word before ":" is the same:
--	Boosts.add(state, "coins2x:bought", "coins", 2, 600)
--	Boosts.add(state, "coins2x:event", "coins", 2, 120)
--	Boosts.drop(state, "coins2x:event")          -- the bought time stays as it was
-- Together they count once, 2x. With one shared end, stopping the free one would take away what somebody paid for.
--
-- The same boost twice adds time. Different boosts of one kind add up: 2x and 3x are 4x, not 6x.
-- That keeps the economy from running away. Want them to multiply? Pass "multiply" to Boosts.of.

local Boosts = {}
export type Boost = { id: string, kind: string, times: number, left: number }
export type State = { Boost }

function Boosts.add(state: State, id: string, kind: string, times: number, seconds: number, most: number?)
	for _, b in state do
		if b.id == id then
			b.left = math.min(b.left + seconds, most or math.huge)
			b.times = times
			return
		end
	end
	table.insert(state, { id = id, kind = kind, times = times, left = math.min(seconds, most or math.huge) })
end

-- Ends this entry only. false: it wasn't there
function Boosts.drop(state: State, id: string): boolean
	for i, b in state do
		if b.id == id then
			table.remove(state, i)
			return true
		end
	end
	return false
end

-- Returns the ids that ended
function Boosts.tick(state: State, dt: number): { string }
	local over: { string } = {}
	for i = #state, 1, -1 do
		state[i].left -= dt
		if state[i].left <= 0 then
			table.insert(over, state[i].id)
			table.remove(state, i)
		end
	end
	return over
end

function Boosts.of(state: State, kind: string, how: ("add" | "multiply")?): number
	local best: { [string]: number } = {} -- one per word before ":", the strongest
	for _, b in state do
		if b.kind == kind and b.left > 0 then
			local name = b.id:match("^[^:]*") :: string
			best[name] = math.max(best[name] or b.times, b.times)
		end
	end
	local total = 1
	for _, times in best do
		total = if how == "multiply" then total * times else total + times - 1
	end
	return total
end

return Boosts
