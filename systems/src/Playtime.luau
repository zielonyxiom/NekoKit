--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Gifts for minutes played today: after 5, 15, 30. Only time in the game counts, and it starts again every day.
--
--	local GIFTS = { 300, 900, 1800 }                     -- seconds
--	Playtime.tick(state, dt, Daily.today(os.time()))     -- once a second, on the server
--	if Playtime.claim(state, GIFTS, 2) == "ok" then give(REWARDS[2]) end
--
-- Keep the last gift near the length of a normal visit. Gifts for five hours a day are not kind to anybody.

local Playtime = {}
export type State = { day: number, played: number, got: { [string]: boolean } }

function Playtime.new(): State
	return { day = -1, played = 0, got = {} }
end

-- Says true when a new day began
function Playtime.tick(state: State, dt: number, day: number): boolean
	local fresh = day > state.day -- not ~=, a server whose clock is behind must not start the day again
	if fresh then
		state.day, state.played, state.got = day, 0, {}
	end
	state.played += math.max(dt, 0)
	return fresh
end

-- Seconds until this gift, 0 when it is there
function Playtime.wait(state: State, gifts: { number }, i: number): number
	return math.max(0, (gifts[i] or math.huge) - state.played)
end

-- got uses text as keys: a list with holes gets lost when it is saved
function Playtime.claim(state: State, gifts: { number }, i: number): "ok" | "not_yet" | "already" | "unknown"
	if not gifts[i] then
		return "unknown"
	elseif state.got[tostring(i)] then
		return "already"
	elseif state.played < gifts[i] then
		return "not_yet"
	end
	state.got[tostring(i)] = true
	return "ok"
end

return Playtime
