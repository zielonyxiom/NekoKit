--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- What a player earned while they were away. The clock is the server's, the client never sends a time.
--
--	Offline.leave(state, os.time())                                    -- when the player leaves, and with every autosave
--	local coins, seconds = Offline.back(state, os.time(), perSecond, { most = 8 * 3600, share = 0.5, least = 60 })
--	if coins > 0 then show(coins, seconds) end                         -- back() already took them off the state, grant them now
--
-- share: half speed away keeps playing worth more than sleeping. most: a limit, or one long holiday breaks the economy.

local Offline = {}
export type State = { left: number }
export type Rules = { most: number, share: number?, least: number? }

function Offline.new(): State
	return { left = 0 }
end

function Offline.leave(state: State, now: number)
	state.left = now
end

-- Counts once: a second call gives nothing until the player leaves again. Returns coins and the seconds that counted
function Offline.back(state: State, now: number, perSecond: number, rules: Rules): (number, number)
	local left = state.left
	state.left = 0
	local away = now - left
	-- never left before, or a server whose clock is behind
	if left <= 0 or away < (rules.least or 60) then
		return 0, 0
	end
	local counted = math.min(away, rules.most)
	local coins = math.floor(counted * math.max(perSecond, 0) * (rules.share or 1))
	return coins, counted
end

return Offline
