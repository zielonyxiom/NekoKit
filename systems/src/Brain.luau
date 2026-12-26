--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- What an enemy does next. It only decides. Walking, animation and sound are your code.
--
--	local brain = Brain.new({ see = 60, lose = 90, reach = 6, notice = 0.8, windup = 0.5, rest = 1.2, home = 150 })
--	local change = Brain.think(brain, dt, { target = distance, sees = canSee, home = distanceFromHome })
--	if change == "notice" then turnHead() growl() elseif change == "strike" then hurtIfStillClose() end
--
-- notice and windup are the seconds in which the player can react. Without them an enemy feels unfair.
-- think about ten times a second is enough, not every frame.

local Brain = {}
export type Rules = {
	see: number, -- notices a player it can see from here
	lose: number, -- lets go beyond this
	reach: number,
	notice: number, -- seconds between seeing and running
	windup: number, -- seconds between lifting the arm and the hit
	rest: number, -- seconds after a hit
	home: number, -- never farther from home
	forget: number?, -- seconds without sight until it gives up, 4 if left out
}
export type Mood = "idle" | "notice" | "chase" | "windup" | "strike" | "rest" | "return"
export type State = { rules: Rules, mood: Mood, time: number, blind: number }
export type Facts = { target: number?, sees: boolean, home: number }

function Brain.new(rules: Rules): State
	return { rules = rules, mood = "idle", time = 0, blind = 0 }
end

local function go(state: State, mood: Mood): Mood
	state.mood, state.time = mood, 0
	return mood
end

-- target: distance to the player, nil when there is none. Returns the new mood when it changes
function Brain.think(state: State, dt: number, facts: Facts): Mood?
	local rules, mood = state.rules, state.mood
	state.time += dt
	state.blind = if facts.sees then 0 else state.blind + dt
	local far = facts.target or math.huge

	if mood == "idle" then
		if facts.sees and far <= rules.see then
			return go(state, "notice")
		end
	elseif mood == "return" then
		if facts.home <= 4 then
			return go(state, "idle")
		elseif facts.sees and far <= rules.see * 0.5 and facts.home < rules.home * 0.8 then
			return go(state, "chase")
		end
	elseif mood == "windup" then
		-- it finishes what it started. Running away in time is the way out
		if state.time >= rules.windup then
			return go(state, "strike")
		end
	elseif mood == "strike" then
		return go(state, "rest")
	elseif mood == "rest" and state.time < rules.rest then
		return nil
	elseif mood == "notice" and far <= rules.see and state.time < rules.notice then
		return nil
	else -- notice is over, chase, rest is over
		if far > rules.lose or facts.home > rules.home or state.blind > (rules.forget or 4) then
			return go(state, "return")
		elseif far <= rules.reach and facts.sees then
			return go(state, "windup")
		elseif mood ~= "chase" then
			return go(state, "chase")
		end
	end
	return nil
end

return Brain
