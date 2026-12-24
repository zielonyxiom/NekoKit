--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- One thing that goes wrong or comes late must never take the rest of the screen with it.
local Safe = {}

type Worker = { co: thread, idle: boolean }
local workers: { [string]: Worker } = {}
local told: { [string]: boolean } = {}
local function note(name: string, what: any)
	if told[name] then
		return
	end
	told[name] = true
	warn(name .. ": " .. tostring(what))
end

local function hire(name: string): Worker
	local w = { idle = true } :: any
	w.co = coroutine.create(function(f, p, q, r, s)
		while true do
			w.idle = false
			local ok, a = xpcall(f, debug.traceback, p, q, r, s)
			w.idle = true
			if not ok then
				note(name, a)
				a = nil
			end
			f, p, q, r, s = coroutine.yield(a)
		end
	end)
	workers[name] = w
	return w
end

-- For everything that runs every frame. An error is told once. While f waits for something, it is left out and the others go on.
function Safe.run(name: string, f: any, p: any?, q: any?, r: any?, s: any?): any
	local w = workers[name] or hire(name)
	if not w.idle then
		return nil
	end
	local _, a = coroutine.resume(w.co, f, p, q, r, s)
	return if w.idle then a else nil
end

-- For everything that starts once: whatever is not done after three seconds goes on by itself, the next one does not wait for it.
function Safe.start(name: string, f: any, ...: any)
	local over = false
	local list = table.pack(...)
	task.spawn(function()
		local ok, what = xpcall(f, debug.traceback, table.unpack(list, 1, list.n))
		over = true
		if not ok then
			warn(name .. ": " .. tostring(what))
		end
	end)
	local began = os.clock()
	while not over and os.clock() - began < 3 do
		task.wait()
	end
	if not over then
		warn(name .. " is late")
	end
end

return Safe
