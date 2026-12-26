--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- A long run goes on after a restart or a lost connection. One record per crew, and only one server may write it.
-- The why, the traps and the move to another server: guide 38. Server only.
--
--	local runs = Runs.new({ store = DataStoreService:GetDataStore("Runs"), server = game.JobId, clock = os.time, fresh = 90 })
--	runs:part("clock", function() return left end, function(saved) left = saved or 600 end)
--	runs:open(id)                  -- "ok", "taken", "over" or "down"
--	runs:save(people)              -- every 30 s, and when somebody leaves
--	runs:close(people)             -- the last one left, or the server closes
--	runs:finish()                  -- won or lost: nobody continues this one
--
-- store needs only UpdateAsync, so a table can play the store in a test.

local Runs = {}
Runs.__index = Runs
local say: (...any) -> () = (warn :: any) or print -- plain Luau, where the tests run, has no warn

type Record = { open: string?, t: number, over: boolean?, parts: { [string]: any }, people: { any } }
export type Setup = { store: any, server: string, clock: () -> number, fresh: number }
export type Answer = "ok" | "taken" | "over" | "down"
type Part = { save: () -> any, load: (saved: any) -> () }
export type Runs = typeof(setmetatable(
	{} :: {
		setup: Setup,
		parts: { [string]: Part },
		order: { string },
		id: string?,
		busy: number,
		people: { any },
	},
	Runs
))

function Runs.new(setup: Setup): Runs
	return setmetatable({ setup = setup, parts = {}, order = {}, id = nil, busy = 0, people = {} }, Runs) :: any
end

-- load gets nil when the record has nothing for this part, for example after an update
function Runs.part(self: Runs, name: string, save: () -> any, load: (saved: any) -> ())
	assert(not self.parts[name], `part {name} exists already`)
	self.parts[name] = { save = save, load = load }
	table.insert(self.order, name)
end

local function update(self: Runs, id: string, change: (old: Record?) -> Record?): boolean
	self.busy += 1
	local ok, err = pcall(function()
		self.setup.store:UpdateAsync("r" .. id, change)
	end)
	self.busy -= 1
	if not ok then
		say(`[Runs] {err}`)
	end
	return ok
end

local function foreign(self: Runs, old: Record?): boolean
	return old ~= nil
		and old.open ~= nil
		and old.open ~= self.setup.server
		and self.setup.clock() - old.t < self.setup.fresh
end

-- Takes the lock first, then loads. A new id starts a new run, the parts get nil
function Runs.open(self: Runs, id: string): Answer
	local answer: Answer = "down"
	local found: Record? = nil
	local ok = update(self, id, function(old)
		if foreign(self, old) then
			answer = "taken"
			return nil
		elseif old and old.over then
			answer = "over"
			return nil
		end
		answer, found = "ok", old
		return {
			open = self.setup.server,
			t = self.setup.clock(),
			parts = if old then old.parts else {},
			people = if old then old.people else {},
		}
	end)
	if not ok then
		return "down"
	elseif answer ~= "ok" then
		return answer
	end
	self.id = id
	self.people = if found then (found :: Record).people else {}
	local parts = if found then (found :: Record).parts else {}
	for _, name in self.order do
		local fine, err: any = pcall(self.parts[name].load :: any, parts[name])
		if not fine then
			say(`[Runs] loading {name}: {err}`)
		end
	end
	return "ok"
end

local function write(self: Runs, people: { any }, open: string?, over: boolean?): Answer
	local id = self.id
	if not id then
		return "down"
	end
	-- Collected before the call: the function below may run several times and must not wait
	local parts: { [string]: any }, failed = {}, {} :: { string }
	for _, name in self.order do
		local fine, got = pcall(self.parts[name].save)
		if fine then
			parts[name] = got
		else
			say(`[Runs] saving {name}: {got}`)
			table.insert(failed, name)
		end
	end
	local answer = "down" :: Answer
	local ok = update(self, id, function(old)
		if foreign(self, old) then
			answer = "taken"
			return nil
		elseif old and old.over then
			answer = "over"
			return nil
		end
		-- a part that broke keeps its last good save
		for _, name in failed do
			parts[name] = if old then old.parts[name] else nil
		end
		answer = "ok"
		return { open = open, t = self.setup.clock(), over = over, parts = parts, people = people }
	end)
	if not ok then
		return "down"
	end
	return answer
end

-- "taken": another server has this run now. Go on under a new id, never overwrite
function Runs.save(self: Runs, people: { any }): Answer
	return write(self, people, self.setup.server)
end

function Runs.close(self: Runs, people: { any }): Answer
	local answer = write(self, people, nil)
	if answer == "ok" then
		self.id = nil
	end
	return answer
end

function Runs.finish(self: Runs): Answer
	local answer = write(self, {}, nil, true)
	if answer == "ok" then
		self.id = nil
	end
	return answer
end

-- For BindToClose: while not runs:quiet() do task.wait() end
function Runs.quiet(self: Runs): boolean
	return self.busy == 0
end

return Runs
