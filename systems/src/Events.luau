--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Live events with a promised end: low gravity, golden hour, boss night. Everything goes back, also when the event's own code breaks.
--
--	local EVENTS: Events.Defs = {
--		LowGravity = { seconds = 60, start = function(undo)
--			local before = workspace.Gravity
--			undo(function() workspace.Gravity = before end)      -- first how to go back, then the change
--			workspace.Gravity = 60
--		end },
--	}
--	Events.start(state, EVENTS, "LowGravity", os.clock())          -- "ok", "busy", "unknown" or "broken"
--	local over = Events.step(state, os.clock())                    -- once a second, on the server
--	Events.stop(state)                                             -- by hand, and in game:BindToClose
--
-- One event at a time, so two of them never save each other's changes as "before". start may not wait.
-- Shows that overlap, or a value that other things change too: set it through Wishes and undo with Wishes.drop.

local Events = {}
export type Def = { seconds: number, start: (undo: (back: () -> ()) -> ()) -> () }
export type Defs = { [string]: Def }
export type State = { id: string?, ends: number, back: { () -> () }, errors: { string } }

function Events.new(): State
	return { id = nil :: string?, ends = 0, back = {}, errors = {} }
end

-- Goes back in the opposite order. One step that breaks doesn't keep the others from running. Read state.errors now and then
function Events.stop(state: State): string?
	local id, back = state.id, state.back
	state.id, state.back = nil, {}
	for i = #back, 1, -1 do
		local fine, why = pcall(back[i])
		if not fine then
			table.insert(state.errors, `{id} going back: {why}`)
		end
	end
	return id
end

function Events.start(state: State, defs: Defs, id: string, now: number): "ok" | "busy" | "unknown" | "broken"
	local def = defs[id]
	if not def then
		return "unknown"
	elseif state.id then
		return "busy"
	end
	state.id, state.ends = id, now + def.seconds
	local back = state.back
	local fine, why = pcall(def.start, function(step: () -> ())
		table.insert(back, step)
	end)
	if not fine then
		table.insert(state.errors, `{id} start: {why}`)
		Events.stop(state)
		return "broken"
	end
	return "ok"
end

-- Returns the event that ended just now
function Events.step(state: State, now: number): string?
	if state.id and now >= state.ends then
		return Events.stop(state)
	end
	return nil
end

return Events
