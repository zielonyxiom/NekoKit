--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- PassService of the starter game with a pretend Roblox: slow answers, fake events, free trials, leaving. In base/:   lune run ../tests/passes.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function signal(): any
	local list = {}
	local event: any = {}
	function event.Connect(_: any, fn: (...any) -> ())
		table.insert(list, fn)
	end
	function event.Fire(_: any, ...: any)
		for _, fn in list do
			coroutine.wrap(fn)(...)
		end
	end
	event.Event = event
	return event
end

local source = fs.readFile("src/server/Services/PassService.luau")

-- One server with one player. answers: what Roblox says, one after the other, the last one stays
local function server(saved: boolean, answers: { { ok: boolean?, active: boolean?, owned: boolean?, blind: boolean? } })
	local w: any = { waits = {}, changed = {}, notes = {}, asked = 0, told = {}, prompts = 0, sleeping = {} }
	local function answer(): any
		return answers[math.min(math.max(w.asked, 1), #answers)]
	end
	local data = { Purchases = { Passes = { Double = saved or nil } } }
	w.data = data
	local players: any = { PlayerRemoving = signal() }
	local player: any = { UserId = 7, Parent = players, attributes = {} }
	function player.SetAttribute(_: any, name: string, value: any)
		player.attributes[name] = value
	end
	function players.GetPlayers()
		return {}
	end
	local market: any = { PromptGamePassPurchaseFinished = signal() }
	function market.UserOwnsGamePassAsync()
		w.asked += 1
		assert(answer().ok ~= false, "Roblox is down")
		return answer().active == true
	end
	function market.GetPassOwnershipAsync()
		assert(not answer().blind, "not now")
		return { Owned = answer().owned == true, Active = answer().active == true }
	end
	function market.PromptGamePassPurchase()
		w.prompts += 1
	end
	local shared: any = { Config = "Config", Net = "Net" }
	local modules: any = {
		Config = { Products = { Passes = { Double = { Id = 11 }, Later = { Id = 0 } } } },
		Net = {
			fire = function(_: string, _: any, what: string, key: string)
				table.insert(w.notes, what .. " " .. key)
			end,
			handle = function(_: string, fn: any)
				w.prompt = fn
			end,
		},
	}
	local services: any = {
		MarketplaceService = market,
		Players = players,
		ReplicatedStorage = {
			WaitForChild = function()
				return shared
			end,
		},
	}
	local run = luau.load(source, {
		debugName = "PassService",
		environment = {
			game = {
				GetService = function(_: any, name: string)
					return services[name]
				end,
			},
			require = function(what: string)
				return modules[what]
			end,
			Instance = { new = signal },
			warn = function(text: string)
				table.insert(w.told, text)
			end,
			task = {
				spawn = function(fn: any, ...: any)
					coroutine.wrap(fn)(...)
				end,
				wait = function(n: number)
					table.insert(w.waits, n)
					table.insert(w.sleeping, coroutine.running())
					coroutine.yield()
				end,
			},
		},
	}) :: any
	local pass = run()
	local store: any = { Loaded = signal() }
	function store.Get()
		return if player.Parent then data else nil
	end
	function store.Set(_: any, _: any, path: { string }, value: any)
		assert(table.concat(path, ".") == "Purchases.Passes.Double", "path")
		data.Purchases.Passes.Double = value
	end
	pass.Modules = { DataService = store }
	pass.Changed.Event:Connect(function(_: any, key: string, now: boolean)
		table.insert(w.changed, `{key} {now}`)
	end)
	pass:Start()
	w.pass, w.player = pass, player
	function w.join()
		store.Loaded:Fire(player)
	end
	function w.event(bought: boolean)
		market.PromptGamePassPurchaseFinished:Fire(player, 11, bought)
	end
	function w.sleep() -- everybody who waits wakes up once
		local now = w.sleeping
		w.sleeping = {}
		for _, thread in now do
			coroutine.resume(thread)
		end
	end
	function w.leave()
		players.PlayerRemoving:Fire(player)
		player.Parent = nil
	end
	function w.state(): string
		local a = player.attributes.Pass_Double
		return `has {pass:Owns(player, "Double")} paid {pass:Bought(player, "Double")} sign {a}`
	end
	return w
end
local function same(got: any, want: any, what: string)
	assert(got == want, `{what}: expected {want}, got {got}`)
end
local YES, NO, DOWN = { active = true, owned = true }, { active = false }, { ok = false }
local TRIAL = { active = true, owned = false }

-- bought before, Roblox is slow: it works from the first moment, also before this service has heard of the player
local w = server(true, { DOWN, DOWN, YES })
same(w.pass:Owns(w.player, "Double"), true, "from the save")
w.join()
same(w.state(), "has true paid true sign true", "while Roblox is down")
w.sleep()
w.sleep()
same(w.state(), "has true paid true sign true", "answered")
same(#w.changed, 0, "nothing changed")
same(w.pass:Owns(w.player, "Later"), false, "a pass without an id")

-- never an answer: what was bought stays
w = server(true, { DOWN })
w.join()
for _ = 1, 9 do
	w.sleep()
end
same(w.state(), "has true paid true sign true", "down for good")
same(table.concat(w.waits, " "), "1 2 4 8 16", "longer and longer")
same(#w.told, 1, "says so")

-- a fake "bought" gives nothing, however often it comes
w = server(false, { NO })
w.join()
for _ = 1, 20 do
	w.event(true)
end
same(w.asked, 2, "one question at a time")
for _ = 1, 9 do
	w.sleep()
end
same(w.state(), "has false paid false sign false", "fake purchase")
same(#w.changed + #w.notes, 0, "no thanks for nothing")

-- a real one: the yes comes a little later
w = server(false, { NO, NO, YES })
w.join()
w.event(false)
same(w.asked, 1, "closed without buying")
w.event(true)
same(w.state(), "has false paid false sign false", "not yet")
w.sleep()
same(w.state(), "has true paid true sign true", "bought")
same(table.concat(w.changed, ","), "Double true", "told once")
same(table.concat(w.notes, ","), "purchase_ok Double", "thanks")
w.prompt(w.player, "Double")
w.prompt(w.player, "Later")
same(w.prompts, 0, "nobody pays twice")

-- a free trial works, is not saved, and can still be bought
w = server(false, { NO, TRIAL, YES })
w.join()
w.event(true)
same(w.state(), "has true paid false sign true", "trial")
same(#w.notes, 0, "nothing was paid")
w.prompt(w.player, "Double")
same(w.prompts, 1, "may buy it")
w.event(true)
same(w.state(), "has true paid true sign true", "bought after the trial")
same(#w.notes, 1, "thanks")

-- money back: gone. Who can't say whether it was paid changes no save
w = server(true, { NO })
w.join()
same(w.state(), "has false paid false sign false", "refund")
same(table.concat(w.changed, ","), "Double false", "told")
w = server(false, { { active = true, blind = true } })
w.join()
same(w.state(), "has true paid false sign true", "half an answer")
w = server(true, { { active = true, blind = true } })
w.join()
same(w.state(), "has true paid true sign true", "half an answer keeps the save")

w = server(false, { YES })
w.join()
w.data.Purchases.Passes.Double = nil
w.leave()
same(w.pass:Owns(w.player, "Double"), false, "nothing stays behind after leaving")

-- leaves while we ask
w = server(false, { NO, YES })
w.join()
w.leave()
w.event(true)
w.sleep()
same(#w.notes + #w.changed, 0, "gone")
print("passes: slow answers, fake purchases, trials, refunds and leaving are fine")
