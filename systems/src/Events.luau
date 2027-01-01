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
--
-- Several that may run together (at most 4 here). Each has its own end and its own way back:
--	local all = Events.many(4)
--	Events.add(all, EVENTS, "LowGravity", os.clock())              -- "busy": it runs already, or 4 run
--	for _, over in Events.stepAll(all, os.clock()) do              -- the names of those that ended just now
--	Events.running(all)                                            -- the names, the newest last: one small sign each
--	Events.drop(all, "LowGravity")     Events.stopAll(all)
-- Then never undo with "before". Set the value through Wishes under the event's name, and undo with Wishes.drop.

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

export type Many = { list: { State }, max: number, errors: { string } }

function Events.many(max: number): Many
	return { list = {}, max = max, errors = {} }
end

local function find(all: Many, id: string): number?
	for i, state in all.list do
		if state.id == id then
			return i
		end
	end
	return nil
end

function Events.running(all: Many): { string }
	local names: { string } = {}
	for _, state in all.list do
		table.insert(names, state.id :: string)
	end
	return names
end

function Events.add(all: Many, defs: Defs, id: string, now: number): "ok" | "busy" | "unknown" | "broken"
	if defs[id] and (find(all, id) or #all.list >= all.max) then
		return "busy"
	end
	local state = Events.new()
	state.errors = all.errors -- one list for all of them
	local answer = Events.start(state, defs, id, now)
	if answer == "ok" then
		table.insert(all.list, state)
	end
	return answer
end

-- Ends this one only. false: it wasn't running
function Events.drop(all: Many, id: string): boolean
	local i = find(all, id)
	if not i then
		return false
	end
	Events.stop(table.remove(all.list, i) :: State)
	return true
end

function Events.stepAll(all: Many, now: number): { string }
	local over: { string } = {}
	for _, state in all.list do
		if now >= state.ends then
			table.insert(over, state.id :: string)
		end
	end
	for _, id in over do
		Events.drop(all, id)
	end
	return over
end

-- The newest goes first
function Events.stopAll(all: Many)
	while #all.list > 0 do
		Events.stop(table.remove(all.list) :: State)
	end
end

return Events
