--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- The clock of a round game: wait for players, count down, play, show the result, again.
--
--	local round = Rounds.new({ least = 2, pause = 15, length = 180, result = 8 })
--	RunService.Heartbeat:Connect(function(dt)
--		local change = Rounds.tick(round, dt, #Players:GetPlayers())
--		if change == "play" then loadMap() elseif change == "result" then showWinner() end
--	end)
--	Rounds.finish(round)        -- somebody won
--
-- Nobody waits long: with a full server the countdown gets short. Alone? Set least = 1 and let the player practise.

local Rounds = {}
export type Phase = "wait" | "pause" | "play" | "result"
export type Rules = { least: number, pause: number, length: number, result: number, full: number?, short: number? }
export type State = { rules: Rules, phase: Phase, left: number, round: number }

function Rounds.new(rules: Rules): State
	return { rules = rules, phase = "wait", left = 0, round = 0 }
end

local function go(state: State, phase: Phase, left: number): Phase
	state.phase, state.left = phase, left
	return phase
end

-- Returns the new phase in the moment it changes, otherwise nil
function Rounds.tick(state: State, dt: number, players: number): Phase?
	local rules = state.rules
	state.left = math.max(0, state.left - dt)
	if state.phase == "wait" then
		if players >= rules.least then
			return go(state, "pause", rules.pause)
		end
	elseif state.phase == "pause" then
		if players < rules.least then
			return go(state, "wait", 0)
		end
		if rules.full and players >= rules.full then
			state.left = math.min(state.left, rules.short or 5)
		end
		if state.left <= 0 then
			state.round += 1
			return go(state, "play", rules.length)
		end
	elseif state.phase == "play" then
		if state.left <= 0 or players == 0 then
			return go(state, "result", rules.result)
		end
	elseif state.left <= 0 then
		return if players >= rules.least then go(state, "pause", rules.pause) else go(state, "wait", 0)
	end
	return nil
end

-- Ends the round now. Says false when none is running, so two winners in one frame count once
function Rounds.finish(state: State): boolean
	if state.phase ~= "play" then
		return false
	end
	state.left = 0
	return true
end

return Rounds
