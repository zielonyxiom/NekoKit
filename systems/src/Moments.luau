--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Reward moments in three sizes, one after the other: gains, unlocks, purchases. Runs on the client, it only shows what the server granted.
--
--	Moments.add(state, { size = "small", key = "Coins", amount = 25 })     -- the same small gain again adds up instead of queueing
--	Moments.add(state, { size = "big", key = "Pet", amount = 1, thanks = true }) -- after the server said that the item is there, never from the prompt
--	local now, over = Moments.step(state, os.clock(), busy)                -- every frame. busy = the player aims, fights or is in a scene
--	if over then hide(over) end
--	if now then show(now) end                                              -- comes once per moment: sound, picture, confetti
--	Moments.skip(state, os.clock())                                        -- a tap
--
-- first = true: comes next and doesn't wait for a calm second, for something the player just asked for.
-- small: a line on the HUD, also while busy. medium: a card. big: the whole screen, dark and blurred behind. Both wait until the player is free.

local Moments = {}
export type Size = "small" | "medium" | "big"
export type Moment = { size: Size, key: string, amount: number, thanks: boolean?, first: boolean?, data: any? }
export type Rules = { small: number, medium: number, big: number, hold: number }
export type State = { queue: { Moment }, now: Moment?, since: number, rules: Rules, skipped: boolean }

function Moments.new(rules: Rules?): State
	return {
		queue = {},
		now = nil :: Moment?,
		since = 0,
		-- seconds on the screen. hold: this long a tap does nothing, it still belonged to the game
		rules = rules or { small = 1.2, medium = 2.6, big = 6, hold = 0.4 },
		skipped = false,
	}
end

function Moments.add(state: State, moment: Moment)
	if moment.size == "small" then
		for _, waiting in state.queue do
			if waiting.size == "small" and waiting.key == moment.key then
				waiting.amount += moment.amount
				return
			end
		end
	end
	table.insert(state.queue, if moment.first then 1 else #state.queue + 1, table.clone(moment))
end

local function length(rules: Rules, size: Size): number
	return if size == "small" then rules.small elseif size == "medium" then rules.medium else rules.big
end

-- Returns the moment that starts now, and the one that just ended
function Moments.step(state: State, now: number, busy: boolean): (Moment?, Moment?)
	local over: Moment? = nil
	local current = state.now
	if current then
		if not state.skipped and now - state.since < length(state.rules, current.size) then
			return nil, nil
		end
		over, state.now, state.skipped = current, nil, false
	end
	for i, waiting in state.queue do
		if waiting.size == "small" or waiting.first or not busy then
			table.remove(state.queue, i)
			state.now, state.since = waiting, now
			return waiting, over
		end
	end
	return nil, over
end

-- One tap ends one moment, so that nobody taps past a purchase without seeing it. true: it counted
function Moments.skip(state: State, now: number): boolean
	if not state.now or now - state.since < state.rules.hold then
		return false
	end
	state.skipped = true
	return true
end

return Moments
