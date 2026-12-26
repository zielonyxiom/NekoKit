--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Loader: the only framework in this repo.

	Every Service (server) and Controller (client) is a ModuleScript that returns:

		local Thing = {
			Name = "Thing",
			Priority = 0,          -- optional; higher Init/Start first. Use only for real dependencies.
		}
		function Thing.Init(self: Thing) end   -- build state. Never yield. Never touch other modules.
		function Thing.Start(self: Thing) end  -- connect events, loops, players. May yield.
		return Thing

	Order:
	  1. Require every child module (sorted by Priority desc, then Name, so boot order is deterministic).
	  2. Inject the shared registry as `self.Modules` before Init, so siblings are reachable without
	     module-scope requires (no require cycles).
	  3. Init all modules in order, synchronously. One failure stops the boot loudly.
	  4. Start all modules, each in its own thread, so one slow Start never blocks the others.
	  5. Fire `Loader.Started` when every Start has returned.
]]

export type Module = {
	Name: string,
	Priority: number?,
	Init: ((self: any) -> ())?,
	Start: ((self: any) -> ())?,
	Modules: { [string]: any }?,
}

export type Booted = {
	Modules: { [string]: Module },
	Order: { Module },
	Started: BindableEvent,
	IsStarted: () -> boolean,
}

local Loader = {}

local SLOW_INIT_SECONDS = 0.05
local SLOW_START_WARN_SECONDS = 5

local function collect(containers: { Instance }): { Module }
	local list: { Module } = {}
	local seen: { [string]: Instance } = {}

	for _, container in containers do
		for _, child in container:GetChildren() do
			if not child:IsA("ModuleScript") then
				continue
			end
			local ok, result = pcall(require, child)
			if not ok then
				error(`[Loader] require failed for {child:GetFullName()}: {result}`, 0)
			end
			local module = result :: Module
			if type(module) ~= "table" or type(module.Name) ~= "string" or module.Name == "" then
				error(`[Loader] {child:GetFullName()} must return a table with a Name`, 0)
			end
			local clash = seen[module.Name]
			if clash then
				error(`[Loader] duplicate Name '{module.Name}' in {child:GetFullName()} and {clash:GetFullName()}`, 0)
			end
			seen[module.Name] = child
			table.insert(list, module)
		end
	end

	table.sort(list, function(a: Module, b: Module): boolean
		local pa, pb = a.Priority or 0, b.Priority or 0
		if pa ~= pb then
			return pa > pb
		end
		return a.Name < b.Name
	end)

	return list
end

function Loader.Boot(label: string, containers: { Instance }): Booted
	local order = collect(containers)
	local registry: { [string]: Module } = {}
	for _, module in order do
		registry[module.Name] = module
	end
	-- Freeze the registry: modules can read siblings but never add or replace one at runtime.
	table.freeze(registry)

	for _, module in order do
		module.Modules = registry
	end

	for _, module in order do
		local init = module.Init
		if init then
			local t0 = os.clock()
			local ok, err = pcall(init, module)
			if not ok then
				error(`[{label}] Init failed in {module.Name}: {err}`, 0)
			end
			local spent = os.clock() - t0
			if spent > SLOW_INIT_SECONDS then
				warn(`[{label}] {module.Name}.Init took {math.floor(spent * 1000)} ms. Move work to Start.`)
			end
		end
	end

	local started = Instance.new("BindableEvent")
	-- Counted before the first one runs. Counting while starting would say "all started" after the first quick one.
	local pending = 0
	for _, module in order do
		if module.Start then
			pending += 1
		end
	end
	local done = false

	local function finishOne()
		pending -= 1
		if pending == 0 and not done then
			done = true
			-- Deferred so a caller that connects right after Boot() returns never misses it.
			task.defer(function()
				started:Fire()
			end)
		end
	end

	for _, module in order do
		local start = module.Start
		if start then
			task.spawn(function()
				local t0 = os.clock()
				local ok, err = xpcall(start :: any, debug.traceback, module)
				if not ok then
					warn(`[{label}] Start failed in {module.Name}: {err}`)
				end
				local spent = os.clock() - t0
				if spent > SLOW_START_WARN_SECONDS then
					warn(`[{label}] {module.Name}.Start ran {math.floor(spent)} s before returning.`)
				end
				finishOne()
			end)
		end
	end

	if pending == 0 then
		done = true
		task.defer(function()
			started:Fire()
		end)
	end

	return {
		Modules = registry,
		Order = order,
		Started = started,
		IsStarted = function(): boolean
			return done
		end,
	}
end

return Loader
