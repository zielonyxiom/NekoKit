--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Daily gift that counts days, not hours. A missed day never punishes: the player goes on where they stopped.
--
--	local result, day = Daily.claim(state, os.time(), 7)
--	if result == "ok" then give(REWARDS[day]) end
--
-- state is saved per player. New player: Daily.new()

local Daily = {}
export type State = { last: number, count: number }

local DAY = 86400

function Daily.new(): State
	return { last = -1, count = 0 }
end

-- Days since 1970 in UTC. shift moves the change of day, in hours, for example -5
function Daily.today(now: number, shift: number?): number
	return math.floor((now + (shift or 0) * 3600) / DAY)
end

-- Seconds until the next gift. 0 means: there is one now
function Daily.wait(state: State, now: number, shift: number?): number
	local today = Daily.today(now, shift)
	if state.last < today then
		return 0
	end
	return (state.last + 1) * DAY - (now + (shift or 0) * 3600)
end

-- Which gift comes next, 1 to length. After the last one it starts again
function Daily.next(state: State, length: number): number
	return state.count % length + 1
end

function Daily.claim(state: State, now: number, length: number, shift: number?): ("ok" | "already", number)
	if Daily.wait(state, now, shift) > 0 then
		return "already", 0
	end
	local gift = Daily.next(state, length)
	state.count += 1
	state.last = Daily.today(now, shift)
	return "ok", gift
end

return Daily
