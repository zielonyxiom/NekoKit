--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- A goal for the whole server: break the giant egg, fill the pot, beat the boss. It grows with everybody who helps and shrinks when a helper leaves.
--
--	local goal = Together.new(function(helpers) return 40 * helpers end)   -- those who only watch don't make it harder
--	Together.join(goal, player.UserId)                          -- everybody who is there, and who comes later
--	if Together.help(goal, player.UserId, 1) then               -- true exactly once, at the last hit. The server checked the hit before
--		for _, id in Together.winners(goal) do give(id) end      -- those who helped and are still there
--	end
--	Together.leave(goal, player.UserId)                          -- never finishes the goal by itself, one more hit is always needed
-- In the last seconds pass 2 instead of 1, so a small server can still win.

local Together = {}
export type State = {
	need: number,
	done: number,
	over: boolean,
	here: { [number]: boolean },
	helped: { [number]: number },
	size: (helpers: number) -> number,
}

local function measure(state: State)
	if state.over then
		return
	end
	local count = 0
	for id in state.helped do
		if state.here[id] then
			count += 1
		end
	end
	state.need = math.max(math.ceil(state.size(math.max(count, 1))), state.done + 1)
end

function Together.new(size: (helpers: number) -> number): State
	local state: State = { need = 1, done = 0, over = false, here = {}, helped = {}, size = size }
	measure(state)
	return state
end

function Together.join(state: State, id: number)
	state.here[id] = true
	measure(state)
end

function Together.leave(state: State, id: number)
	state.here[id] = nil
	measure(state)
end

function Together.help(state: State, id: number, amount: number): boolean
	if state.over or not state.here[id] or amount ~= amount or amount <= 0 then
		return false
	end
	if not state.helped[id] then
		state.helped[id] = 0
		measure(state)
	end
	local counts = math.min(amount, state.need - state.done) -- a giant last hit doesn't make somebody the best helper
	state.helped[id] += counts
	state.done += counts
	state.over = state.done >= state.need
	return state.over
end

-- least: how much one must have done to count, so that a single tap at the end is not enough
function Together.winners(state: State, least: number?): { number }
	local out: { number } = {}
	for id, much in state.helped do
		if state.over and state.here[id] and much >= (least or 0) then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return out
end

return Together
