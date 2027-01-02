--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Tests of the ready systems. No Studio needed. In the kit, in base/:   lune run ../systems/run.luau   In a game:   lune run tools/systems/run.luau
local Board = require("./src/Board")
local Boosts = require("./src/Boosts")
local Brain = require("./src/Brain")
local Codes = require("./src/Codes")
local Daily = require("./src/Daily")
local Events = require("./src/Events")
local Falling = require("./src/Falling")
local Hits = require("./src/Hits")
local Inventory = require("./src/Inventory")
local Loot = require("./src/Loot")
local Moments = require("./src/Moments")
local Offline = require("./src/Offline")
local Placement = require("./src/Placement")
local Playtime = require("./src/Playtime")
local Quests = require("./src/Quests")
local Rounds = require("./src/Rounds")
local Runs = require("./src/Runs")
local Suspension = require("./src/Suspension")
local Together = require("./src/Together")
local Trade = require("./src/Trade")
local Upgrades = require("./src/Upgrades")
local Waves = require("./src/Waves")
local Wishes = require("./src/Wishes")

local CFrame, Vector3 = (require("@lune/roblox") :: any).CFrame, (require("@lune/roblox") :: any).Vector3
local passed, failed = 0, 0
local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {name}: {err}`)
	end
end
local function eq(a: any, b: any)
	if a ~= b then
		error(`expected {tostring(b)}, got {tostring(a)}`, 2)
	end
end
local function near(a: number, b: number, by: number)
	if not (math.abs(a - b) <= by) then
		error(`expected about {b}, got {a}`, 2)
	end
end
local DAY = 86400

test("Daily: once a day, a missed day doesn't reset, starts again after the last", function()
	local s = Daily.new()
	local r, gift = Daily.claim(s, 10 * DAY + 5, 3)
	eq(r, "ok")
	eq(gift, 1)
	eq((Daily.claim(s, 10 * DAY + 80000, 3)), "already")
	eq(Daily.wait(s, 10 * DAY + 80000), DAY - 80000)
	eq(select(2, Daily.claim(s, 11 * DAY, 3)), 2)
	eq(select(2, Daily.claim(s, 20 * DAY, 3)), 3)
	eq(select(2, Daily.claim(s, 21 * DAY, 3)), 1)
end)

test("Daily: a clock that goes back gives nothing", function()
	local s = Daily.new()
	Daily.claim(s, 10 * DAY, 7)
	eq((Daily.claim(s, 9 * DAY, 7)), "already")
end)

local QUESTS: Quests.Defs = {
	chop_10 = { event = "chop", goal = 10, reward = 1 },
	chop_50 = { event = "chop", goal = 50, reward = 1 },
	fish_3 = { event = "fish", goal = 3, reward = 1 },
	win_1 = { event = "win", goal = 1, reward = 1 },
	boss = { event = "boss", goal = 1, needs = 20, reward = 1 },
}

test("Quests: same day same quests, no two for one event, level is respected", function()
	local seen: { [string]: number } = {}
	for user = 1, 200 do
		local a, b = Quests.new(), Quests.new()
		Quests.refresh(a, QUESTS, 20000, user, 3, 5)
		Quests.refresh(b, QUESTS, 20000, user, 3, 5)
		eq(#a.list, 3)
		local events = {}
		for i, q in a.list do
			eq(q.id, b.list[i].id)
			eq(q.id ~= "boss", true)
			eq(events[QUESTS[q.id].event], nil)
			events[QUESTS[q.id].event] = true
			seen[q.id] = (seen[q.id] or 0) + 1
		end
	end
	near(seen.chop_10, seen.chop_50, 60)
end)

test("Quests: no pattern from day to day and from player to player", function()
	local defs: Quests.Defs = {}
	for i = 0, 7 do
		defs[`q{i}`] = { event = `e{i}`, goal = 1, reward = 1 }
	end
	local function first(day: number, user: number): number
		local s = Quests.new()
		Quests.refresh(s, defs, day, user, 1)
		eq(#s.list, 1)
		return tonumber(string.sub(s.list[1].id, 2)) :: number
	end
	-- the step from one to the next must not repeat. By pure chance each step comes 1 in 8 times
	for _, pick in
		{
			function(n: number)
				return first(20000 + n, 12345)
			end,
			function(n: number)
				return first(20000, 12345 + n)
			end,
		} :: { (number) -> number }
	do
		local steps, seen = table.create(8, 0), table.create(8, 0)
		for n = 1, 800 do
			local a, b = pick(n), pick(n + 1)
			steps[(b - a) % 8 + 1] += 1
			seen[a + 1] += 1
		end
		for i = 1, 8 do
			near(steps[i], 100, 45)
			near(seen[i], 100, 45)
		end
	end
end)

test("Quests: progress, claim once, new day", function()
	local s = Quests.new()
	Quests.refresh(s, QUESTS, 1, 7, 3)
	eq(Quests.refresh(s, QUESTS, 1, 7, 3), false)
	eq(Quests.claim(s, QUESTS, "fish_3"), "not_yet")
	eq(#Quests.event(s, QUESTS, "fish", 2), 0)
	eq(Quests.event(s, QUESTS, "fish", 5)[1], "fish_3")
	eq(#Quests.event(s, QUESTS, "fish", 5), 0)
	eq(#Quests.event(s, QUESTS, "win", 0 / 0), 0)
	eq(#Quests.event(s, QUESTS, "win", -5), 0)
	eq(Quests.claim(s, QUESTS, "fish_3"), "ok")
	eq(Quests.claim(s, QUESTS, "fish_3"), "already")
	eq(Quests.claim(s, QUESTS, "nonsense"), "unknown")
	eq(Quests.refresh(s, QUESTS, 2, 7, 3), true)
end)

test("Codes", function()
	local s: Codes.State = {}
	local defs = { WINTER = { reward = 1, from = 100, to = 200 }, HI = { reward = 1 } }
	eq((Codes.redeem(s, defs, "  win ter ", 150)), "ok")
	eq((Codes.redeem(s, defs, "WINTER", 151)), "already")
	eq((Codes.redeem({}, defs, "winter", 50)), "too_early")
	eq((Codes.redeem({}, defs, "winter", 200)), "over")
	eq((Codes.redeem(s, defs, "nope", 1)), "unknown")
	eq((Codes.redeem(s, defs, "", 1)), "unknown")
end)

test("Boosts: time adds, kinds stay apart, 2x and 3x are 4x", function()
	local s: Boosts.State = {}
	Boosts.add(s, "a", "coins", 2, 10)
	Boosts.add(s, "a", "coins", 2, 10, 15)
	eq(s[1].left, 15)
	Boosts.add(s, "b", "coins", 3, 5)
	Boosts.add(s, "c", "xp", 5, 100)
	eq(Boosts.of(s, "coins"), 4)
	eq(Boosts.of(s, "coins", "multiply"), 6)
	eq(#Boosts.tick(s, 6), 1)
	eq(#s, 2) -- what is over goes out of the save
	eq(Boosts.of(s, "coins"), 2)
	eq(Boosts.of(s, "nothing"), 1)
	Boosts.add(s, "a", "coins", 3, 10) -- the same one, but better now
	eq(Boosts.of(s, "coins"), 3)
end)

test("Boosts: a free one never touches the time of a bought one", function()
	local s: Boosts.State = {}
	local function left(id: string): number?
		for _, b in s do
			if b.id == id then
				return b.left
			end
		end
		return nil
	end
	Boosts.add(s, "cash:bought", "coins", 2, 600)
	Boosts.add(s, "cash:event", "coins", 2, 60)
	eq(Boosts.of(s, "coins"), 2) -- both together count once
	eq(Boosts.of(s, "coins", "multiply"), 2)
	eq(Boosts.drop(s, "cash:event"), true)
	eq(Boosts.drop(s, "cash:event"), false)
	eq(left("cash:bought"), 600)
	eq(Boosts.of(s, "coins"), 2)
	Boosts.add(s, "cash:event", "coins", 5, 60) -- again, stronger
	eq(Boosts.of(s, "coins"), 5)
	eq(table.concat(Boosts.tick(s, 60), " "), "cash:event")
	eq(left("cash:bought"), 540)
	eq(Boosts.of(s, "coins"), 2)
	Boosts.add(s, "pass", "coins", 3, 10)
	eq(Boosts.of(s, "coins"), 4)
end)

local ITEMS: Inventory.Items = { wood = { stack = 10 }, nail = { stack = 99 }, chair = {} }

test("Inventory: all or nothing", function()
	local bag = Inventory.new(3)
	eq(#bag.slots, 3)
	eq(bag.slots[3].n, 0) -- a free slot is there, or the save gets holes
	eq(Inventory.add(bag, ITEMS, "wood", 25), true)
	eq(Inventory.count(bag, "wood"), 25)
	eq(Inventory.add(bag, ITEMS, "wood", 6), false)
	eq(Inventory.count(bag, "wood"), 25)
	eq(Inventory.add(bag, ITEMS, "wood", 5), true)
	eq(Inventory.add(bag, ITEMS, "chair", 1), false)
	eq(Inventory.swap(bag, ITEMS, { wood = 10 }, { chair = 1 }), true)
	eq(Inventory.count(bag, "wood"), 20)
	eq(Inventory.count(bag, "chair"), 1)
	eq(Inventory.remove(bag, ITEMS, "wood", 21), false)
	for _, bad in { -1, 0, 0.5, 0 / 0, math.huge } do
		eq(Inventory.add(bag, ITEMS, "nail", bad), false)
		eq(Inventory.remove(bag, ITEMS, "wood", bad), false)
	end
	eq(Inventory.add(bag, ITEMS, "unknown", 1), false)
end)

test("Inventory: nothing appears or gets lost in 20,000 random moves", function()
	local bag = Inventory.new(8)
	local want = { wood = 0, nail = 0, chair = 0 } :: { [string]: number }
	local ids = { "wood", "nail", "chair" }
	math.randomseed(5)
	for _ = 1, 20000 do
		local id, n, what = ids[math.random(3)], math.random(1, 30), math.random(3)
		if what == 1 and Inventory.add(bag, ITEMS, id, n) then
			want[id] += n
		elseif what == 2 and Inventory.remove(bag, ITEMS, id, n) then
			want[id] -= n
		else
			Inventory.move(bag, ITEMS, math.random(0, 9), math.random(0, 9))
		end
		for _, slot in bag.slots do
			assert(slot.n >= 0 and (slot.n == 0 or slot.n <= (ITEMS[slot.id].stack or 1)))
			assert((slot.n == 0) == (slot.id == ""))
		end
	end
	for id, n in want do
		eq(Inventory.count(bag, id), n)
	end
end)

local CHEST: { Loot.Entry } =
	{ { id = "wood", weight = 90 }, { id = "gem", weight = 9 }, { id = "crown", weight = 1, rare = true } }

test("Loot: the shown odds are the real odds", function()
	math.randomseed(1)
	local odds, got = Loot.odds(CHEST, 5), {} :: { [string]: number }
	local state = Loot.new()
	for _ = 1, 200000 do
		local id = Loot.roll(CHEST, state, math.random(), nil, 5)
		got[id] = (got[id] or 0) + 1
	end
	for id, chance in odds do
		near(got[id] / 200000, chance, 0.004)
	end
end)

test("Loot: the promise holds", function()
	local state, longest, dry = Loot.new(), 0, 0
	for _ = 1, 20000 do
		if Loot.roll(CHEST, state, math.random(), 50) == "crown" then
			dry = 0
		else
			dry += 1
			longest = math.max(longest, dry)
		end
	end
	eq(longest, 50)
end)

test("Upgrades: many cost the same as one by one", function()
	local def: Upgrades.Def = { base = 10, growth = 1.15, most = 30, value = 1, add = 0.5 }
	local n, cost = Upgrades.many(def, 3, 1000)
	local one = 0
	for level = 3, 3 + n - 1 do
		one += Upgrades.price(def, level)
	end
	eq(cost, one)
	eq(cost <= 1000 and cost + Upgrades.price(def, 3 + n) > 1000, true)
	eq((Upgrades.many(def, 28, 1e12)), 2)
	eq((Upgrades.many(def, 0, 1e12, 5)), 5)
	eq((Upgrades.many(def, 0, 0 / 0)) <= 30, true)
	eq(Upgrades.value(def, 2), 2)
end)

test("Rounds: a whole evening", function()
	local r = Rounds.new({ least = 2, pause = 10, length = 60, result = 5, full = 8, short = 3 })
	eq(Rounds.tick(r, 1, 1), nil)
	eq(Rounds.tick(r, 1, 2), "pause")
	eq(Rounds.tick(r, 1, 1), "wait")
	Rounds.tick(r, 1, 2)
	eq(Rounds.tick(r, 1, 8), nil)
	eq(r.left, 3)
	eq(Rounds.tick(r, 3, 8), "play")
	eq(r.round, 1)
	eq(Rounds.finish(r), true)
	eq(Rounds.tick(r, 0.1, 8), "result")
	eq(Rounds.finish(r), false)
	eq(Rounds.tick(r, 5, 8), "pause")
	Rounds.tick(r, 10, 8)
	eq(r.phase, "play")
	eq(Rounds.tick(r, 0.1, 0), "result")
	eq(Rounds.tick(r, 5, 0), "wait")
end)

local KINDS: { [string]: Waves.Kind } = {
	zombie = { cost = 1, from = 1, weight = 3 },
	runner = { cost = 2, from = 3 },
	tank = { cost = 8, from = 6, most = 2 },
}

test("Waves: inside the budget, new kinds show up, limits hold", function()
	math.randomseed(3)
	for wave = 1, 40 do
		for players = 1, 6 do
			local cost, have = 0, {} :: { [string]: number }
			for _, id in Waves.make(KINDS, wave, players, math.random) do
				cost += KINDS[id].cost
				have[id] = (have[id] or 0) + 1
				assert(KINDS[id].from <= wave)
			end
			eq(cost, Waves.budget(wave, players))
			assert((have.tank or 0) <= 2)
			if wave == 3 then
				assert(have.runner)
			end
			if wave == 6 then
				assert(have.tank)
			end
		end
	end
	assert(Waves.budget(5, 1) > Waves.budget(6, 1))
	local first = 0
	for _ = 1, 100 do
		first += if Waves.make(KINDS, 3, 4, math.random)[1] == "runner" then 1 else 0
	end
	assert(first < 90, "mixed, the new kind doesn't always come first")
end)

local WOLF: Brain.Rules = { see = 60, lose = 90, reach = 6, notice = 0.8, windup = 0.5, rest = 1.2, home = 150 }

test("Brain: notices, runs, lifts the arm, strikes, rests", function()
	local b = Brain.new(WOLF)
	local moods, when, time = {}, {} :: { [string]: number }, 0
	local far = 50
	for _ = 1, 100 do
		time += 0.1
		if b.mood == "chase" then
			far -= 2
		end
		local change = Brain.think(b, 0.1, { target = far, sees = true, home = 10 })
		if change then
			table.insert(moods, change)
			when[change] = when[change] or time
		end
		if change == "rest" then
			break
		end
	end
	eq(table.concat(moods, " "), "notice chase windup strike rest")
	near(when.chase - when.notice, 0.8, 0.11)
	near(when.strike - when.windup, 0.5, 0.11)
end)

test("Brain: gives up out of sight, goes home, a vanished player is no problem", function()
	local b = Brain.new(WOLF)
	b.mood = "chase"
	for _ = 1, 45 do
		Brain.think(b, 0.1, { target = 30, sees = false, home = 40 })
	end
	eq(b.mood, "return")
	Brain.think(b, 0.1, { target = nil, sees = false, home = 2 })
	eq(b.mood, "idle")
	b.mood = "chase"
	eq(Brain.think(b, 0.1, { target = nil, sees = false, home = 2 }), "return")
	b.mood = "chase"
	eq(Brain.think(b, 0.1, { target = 5, sees = true, home = 151 }), "return")
end)

local SWORD: Hits.Weapon = { reach = 8, every = 0.5 }
local function at(x: number, y: number, z: number): any
	return { X = x, Y = y, Z = z }
end

test("Hits: near and in front yes, everything else no", function()
	local s = Hits.new()
	local me, look = at(0, 0, 0), at(0, 0, -1)
	eq((Hits.check(s, SWORD, 0, me, look, at(0, 0, -5), "a")), false)
	eq(Hits.swing(s, SWORD, 1), true)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(0, 0, -30), "a")), false)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(0, 0, 8), "a")), false)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(0 / 0, 0, 0), "a")), false)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(0, 0, -7), "a")), true)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(0, 0, -7), "a")), false)
	eq((Hits.check(s, SWORD, 1.1, me, look, at(1, 0, -7), "b")), false)
	eq(Hits.swing(s, SWORD, 1.2), false)
end)

test("Hits: always pressing early gives no extra swings", function()
	local s, n = Hits.new(), 0
	for i = 0, 1000 do
		if Hits.swing(s, SWORD, i / 100) then
			n += 1
		end
	end
	assert(n <= 21, `{n} swings in 10 seconds`)
end)

local SIZES: Placement.Sizes = { sofa = { x = 3, z = 1 }, lamp = { x = 1, z = 1 } }

test("Placement: edges, turning, moving, saving", function()
	local plot = Placement.new(5, 5)
	local sofa = Placement.put(plot, SIZES, "sofa", 3, 5, 0) :: number
	eq(sofa, 1)
	eq(Placement.put(plot, SIZES, "sofa", 4, 1, 0), nil)
	eq(Placement.put(plot, SIZES, "lamp", 5, 5, 0), nil)
	eq(Placement.put(plot, SIZES, "sofa", 1, 1, 1), 2)
	eq(Placement.put(plot, SIZES, "lamp", 1, 3, 0), nil)
	eq(Placement.move(plot, SIZES, sofa, 2, 5, 0), true)
	eq(Placement.move(plot, SIZES, sofa, 1, 3, 0), false)
	eq(Placement.put(plot, SIZES, "lamp", 2, 5, 0), nil) -- the new place is taken
	eq(Placement.fits(plot, SIZES, "lamp", 5, 5, 0), true)
	eq(Placement.fits(plot, SIZES, "lamp", 0 / 0, 1, 0), false)
	eq(Placement.fits(plot, SIZES, "lamp", 1.5, 1, 0), false)
	eq(Placement.fits(plot, SIZES, "lamp", math.huge, 1, 0), false)
	eq(Placement.fits(plot, SIZES, "ghost", 1, 1, 0), false)
	local saved = Placement.save(plot)
	local again, lost = Placement.load(5, 5, SIZES, saved)
	eq(#lost, 0)
	eq(#Placement.save(again), 2)
	local _, gone = Placement.load(2, 2, SIZES, saved)
	eq(#gone, 2)
	Placement.take(plot, SIZES, sofa)
	eq(Placement.fits(plot, SIZES, "sofa", 2, 5, 0), true)
	eq(#Placement.save(plot), 1)
	eq(Placement.take(plot, SIZES, sofa), nil) -- nobody gets it back twice
end)

test("Trade: every change takes the yes away", function()
	local t = Trade.new(1, 2, 5)
	Trade.offer(t, 1, { sword = 1 })
	eq(Trade.accept(t, 1, true, t.version), true)
	eq(Trade.accept(t, 2, true, t.version), true)
	eq(Trade.tick(t, 4.9), nil)
	local seen = t.version
	Trade.offer(t, 1, {})
	eq(Trade.tick(t, 10), nil)
	eq(Trade.accept(t, 2, true, seen), false)
	Trade.accept(t, 1, true, t.version)
	Trade.accept(t, 2, true, t.version)
	eq(Trade.tick(t, 5), "done")
	eq(Trade.tick(t, 5), nil)
	eq(Trade.offer(t, 1, { sword = 1 }), false)
	Trade.stop(t)
	eq(t.phase, "done")
end)

test("Trade: strangers and nonsense", function()
	local t = Trade.new(1, 2)
	eq(Trade.offer(t, 3, { a = 1 }), false)
	eq(Trade.accept(t, 3, true, 1), false)
	for _, n in { -1, 0, 0.5, 0 / 0, math.huge } do
		eq(Trade.offer(t, 1, { a = n }), false)
	end
	Trade.stop(t)
	eq(Trade.offer(t, 1, { a = 1 }), false)
	eq(Trade.tick(t, 100), nil)
end)

test("Suspension: a parked car stands still at every frame rate", function()
	for _, fps in { 240, 60, 30, 20, 15, 10 } do
		for _, load in { 0, 1.5 } do
			local k = 196.2 / 4 / 0.4
			local setup = { gravity = 196.2, k = k, c = math.sqrt(k), pitch = 14, roll = 4 }
			local up, pitch, roll = 0, 0, 0
			local h, a, b = 0.3, 0.03, -0.04 -- height above rest, nose up, right side up
			local dt, moved = 1 / fps, 0
			local push: { number } = {}
			for i = 1, fps * 8 do
				local wheels = {}
				for _, w in { { 3, 6 + load }, { -3, 6 + load }, { 3, -6 }, { -3, -6 } } do
					table.insert(wheels, { x = w[1], z = w[2], press = 0.4 - h - a * w[2] - b * w[1] })
				end
				up, pitch, roll, push = Suspension.step(wheels, up, pitch, roll, dt, setup)
				h += up * dt
				a += pitch * dt
				b += roll * dt
				if i > fps * 6 then
					moved = math.max(moved, math.abs(up), math.abs(pitch), math.abs(roll))
				end
			end
			assert(moved < 0.02, `{fps} fps still moves {moved}`)
			near(push[1] + push[2] + push[3] + push[4], 196.2, 0.5) -- together the wheels carry the car
			assert(math.abs(b) < 0.01 and math.abs(h) < 0.5, `{fps} fps stands wrong: {h} {b}`)
		end
	end
end)

test("Suspension: no wheel pulls, no push in the air", function()
	local setup = { gravity = 100, k = 60, c = 8, pitch = 14, roll = 4 }
	local up, pitch, roll, push =
		Suspension.step({ { x = 1, z = 1, press = 0 }, { x = -1, z = 1, press = 0.1 } }, 50, 0, 0, 1 / 60, setup)
	eq(push[1], 0)
	eq(push[2], 0)
	near(up, 50 - 100 / 60, 1e-9)
	eq(pitch, 0)
	eq(roll, 0)
end)

-- A made-up store that calls the function twice, like the real one does when servers collide
local clock = 1000
local data: { [string]: any } = {}
local down = false
local store = {
	UpdateAsync = function(_: any, key: string, change: (any) -> any)
		if down then
			error("store is down")
		end
		change(data[key])
		local new = change(data[key])
		if new then
			data[key] = new
		end
	end,
}
local function server(name: string): (any, any)
	local world = { night = 0, wood = 0 }
	local runs = Runs.new({
		store = store,
		server = name,
		clock = function()
			return clock
		end,
		fresh = 90,
	})
	runs:part("night", function()
		return world.night
	end, function(saved)
		world.night = saved or 1
	end)
	runs:part("wood", function()
		assert(world.wood >= 0, "broken")
		return world.wood
	end, function(saved)
		world.wood = saved or 0
	end)
	return runs, world
end

test("Runs: goes on in another server, one at a time", function()
	data, clock, down = {}, 1000, false
	local a, wa = server("A")
	local b, wb = server("B")
	eq(a:open("x"), "ok")
	eq(wa.night, 1)
	wa.night, wa.wood = 4, 30
	eq(a:save({ 11, 12 }), "ok")
	eq(b:open("x"), "taken")
	eq(a:close({ 11 }), "ok")
	eq(b:open("x"), "ok")
	eq(wb.night, 4)
	eq(wb.wood, 30)
	eq(b.people[1], 11)
	eq(a:save({}), "down") -- a has no run any more
end)

test("Runs: a silent server loses the run and can't write over the new one", function()
	data, clock, down = {}, 1000, false
	local a, wa = server("A")
	local b = server("B")
	a:open("x")
	wa.night = 2
	a:save({})
	clock += 91
	eq(b:open("x"), "ok")
	wa.night = 99
	eq(a:save({}), "taken")
	eq(data.rx.parts.night, 2)
end)

test("Runs: store down, broken part, finished run", function()
	data, clock, down = {}, 1000, false
	local a, wa = server("A")
	down = true
	eq(a:open("x"), "down")
	down = false
	a:open("x")
	wa.wood = 7
	a:save({})
	wa.wood, wa.night = -1, 5
	eq(a:save({}), "ok")
	eq(data.rx.parts.wood, 7)
	eq(data.rx.parts.night, 5)
	eq(a:finish(), "ok")
	eq(a:save({}), "down") -- no run any more
	eq(a:open("x"), "over")
	eq(a:quiet(), true)
end)

test("Quests: a server with a slow clock doesn't take today's progress", function()
	local s = Quests.new()
	Quests.refresh(s, QUESTS, 9, 7, 3)
	local first = s.list[1]
	first.have = 1
	eq(Quests.refresh(s, QUESTS, 8, 7, 3), false)
	eq(s.list[1], first)
	eq(s.day, 9)
end)

test("Inventory: a smaller bag throws nothing away and takes nothing new at the end", function()
	local items = { wood = { stack = 10 }, nail = { stack = 10 } }
	local bag = Inventory.new(4)
	eq(Inventory.add(bag, items, "wood", 40), true)
	bag.size = 2
	eq(Inventory.remove(bag, items, "wood", 5), true)
	eq(Inventory.count(bag, "wood"), 35)
	eq(Inventory.remove(bag, items, "wood", 15), true)
	eq(Inventory.count(bag, "wood"), 20)
	eq(Inventory.add(bag, items, "nail", 1), false)
	eq(Inventory.move(bag, items, 1, 4), false)
end)

test("Offline: half speed, a limit, counts once, a slow clock gives nothing", function()
	local s = Offline.new()
	local rules = { most = 3600, share = 0.5, least = 60 }
	eq((Offline.back(s, 5000, 10, rules)), 0)
	Offline.leave(s, 1000)
	eq((Offline.back(s, 1100, 10, rules)), 500)
	eq((Offline.back(s, 9000, 10, rules)), 0)
	Offline.leave(s, 1000)
	local coins, seconds = Offline.back(s, 900000, 10, rules)
	eq(coins, 18000)
	eq(seconds, 3600)
	Offline.leave(s, 1000)
	eq((Offline.back(s, 900, 10, rules)), 0)
	Offline.leave(s, 1000)
	eq((Offline.back(s, 1059, 10, rules)), 0)
end)

test("Playtime: only once a day, only after the time", function()
	local s, gifts = Playtime.new(), { 300, 900 }
	eq(Playtime.tick(s, 0, 50), true)
	eq(Playtime.claim(s, gifts, 1), "not_yet")
	eq(Playtime.wait(s, gifts, 1), 300)
	eq(Playtime.tick(s, 300, 50), false)
	eq(Playtime.claim(s, gifts, 1), "ok")
	eq(Playtime.claim(s, gifts, 1), "already")
	eq(Playtime.claim(s, gifts, 2), "not_yet")
	eq(Playtime.claim(s, gifts, 3), "unknown")
	eq(Playtime.tick(s, 1, 49), false)
	eq(Playtime.claim(s, gifts, 1), "already")
	eq(Playtime.tick(s, 1, 51), true)
	eq(Playtime.claim(s, gifts, 1), "not_yet")
end)

test("Board: a player leaves, or gets a new number, while the store is still writing", function()
	local saved: { [string]: number }, during = {}, nil :: (() -> ())?
	local board
	local store = {}
	function store.SetAsync(_: any, key: string, value: number)
		assert(value ~= nil, "nil doesn't go into a store")
		if during then
			during()
			during = nil
		end
		saved[key] = value
	end
	function store.GetSortedAsync()
		return {
			GetCurrentPage = function()
				return {}
			end,
		}
	end
	board = Board.new({
		store = store,
		clock = function()
			return 0
		end,
		every = 60,
		top = 3,
	})
	Board.step(board)
	-- leaves during the write
	Board.set(board, 1, 10)
	during = function()
		Board.gone(board, 1)
	end
	Board.step(board)
	Board.step(board)
	eq(#board.queue, 0)
	eq(next(board.want), nil)
	eq(next(board.left), nil)
	-- a new number during the write, then leaves
	Board.set(board, 2, 10)
	during = function()
		Board.set(board, 2, 11)
		Board.gone(board, 2)
	end
	Board.step(board)
	Board.step(board)
	Board.step(board)
	eq(saved["2"], 11)
	eq(#board.queue, 0)
	eq(next(board.want), nil)
	eq(next(board.left), nil)
	-- leaves with a waiting number and comes back with a better one
	Board.set(board, 3, 1)
	Board.gone(board, 3)
	Board.set(board, 3, 2)
	during = function()
		Board.set(board, 3, 5)
	end
	Board.step(board)
	Board.step(board)
	Board.step(board)
	eq(saved["3"], 5)
	eq(#board.queue, 0)
	eq(board.want[3], 5) -- came back, so not forgotten
	Board.gone(board, 3)
	eq(next(board.want), nil)
end)

test("Board: shows the best, the same number is the same place", function()
	local page = { { key = "7", value = 30 }, { key = "8", value = 30 }, { key = "9", value = 5 } }
	local store: any = {}
	function store.GetSortedAsync()
		return {
			GetCurrentPage = function()
				return page
			end,
		}
	end
	local board = Board.new({ store = store, clock = os.clock, every = 60, top = 3 })
	local rows = Board.step(board) :: { Board.Row }
	eq(#rows, 3)
	eq(rows[2].id, 8)
	eq(rows[2].place, 1)
	eq(rows[3].place, 3)
	eq(board.rows, rows) -- who joins later gets the last list
end)

test("Trade: what was put in is what the other one sees", function()
	local t = Trade.new(1, 2)
	local things = { sword = 1, gold = 50 }
	eq(Trade.offer(t, 1, things), true)
	things.gold = 1 -- changed afterwards, doesn't count
	eq(t.offers[1].gold, 50)
	eq(t.offers[1].sword, 1)
	eq(next(t.offers[2]), nil)
	eq(Trade.offer(t, 2, { pet = 2 }), true)
	eq(t.offers[2].pet, 2)
	eq(Trade.offer(t, 2, { pet = -2 }), false)
	eq(t.offers[2].pet, 2) -- a refused one leaves the old one
	eq(Trade.offer(t, 1, { gold = 5 }), true)
	eq(t.offers[1].sword, nil) -- taken out again
end)

-- The tests below close holes that `gamekit faults` found: small mistakes that no other test noticed

test("Trade: one yes is not enough, and bad offers change nothing", function()
	local fresh = Trade.new(1, 2)
	Trade.accept(fresh, 2, true, fresh.version)
	eq(fresh.phase, "open")
	local t = Trade.new(1, 2)
	eq(Trade.accept(t, 1, true, t.version), true)
	eq(t.phase, "open")
	eq(Trade.tick(t, 99), nil)
	eq(Trade.accept(t, 2, true, t.version), true)
	eq(t.phase, "count")
	eq(t.left, 5) -- the usual pause
	-- an offer takes both yes away and makes a new version
	local seen = t.version
	eq(Trade.offer(t, 1, { sword = 1 }), true)
	eq(t.version, seen + 1)
	eq(t.yes[1] or t.yes[2], false)
	eq(Trade.accept(t, 1, true, seen), false)
	for _, bad in { 0, -1, 1.5, 0 / 0, math.huge, 1e6 + 1, "5" } :: { any } do
		eq(Trade.offer(t, 1, { gem = bad }), false)
	end
	eq(Trade.offer(t, 1, { [7] = 1 } :: any), false)
	local many: { [string]: number } = {}
	for k = 1, 20 do
		many["i" .. k] = 1
	end
	eq(Trade.offer(t, 1, many), true)
	many.one_more = 1
	eq(Trade.offer(t, 1, many), false)
	eq(t.offers[1].one_more, nil)
	eq(Trade.offer(t, 1, { gem = 1e6 }), true)
	eq(Trade.offer(t, 3, { gem = 1 }), false) -- a stranger
end)

test("Hits: real places, reach to the stud, the edge of the opening, nobody twice", function()
	local sword = { reach = 6, every = 1, slack = 0, wide = 90, most = 3 }
	local from, look = { X = 100, Y = 50, Z = -20 }, { X = 0, Y = 0, Z = -1 }
	local function try(x: number, y: number, z: number): string
		local s = Hits.new()
		Hits.swing(s, sword, 10)
		local ok, why = Hits.check(s, sword, 10, from, look, { X = 100 + x, Y = 50 + y, Z = -20 + z }, "a")
		return if ok then "ok" else why :: string
	end
	eq(try(0, 0, -6), "ok")
	eq(try(0, 0, -6.1), "too_far")
	eq(try(0, 5, -5), "too_far")
	eq(try(0, 0, 5), "behind")
	eq(try(0, 0, 2.5), "ok") -- so close that the angle means nothing
	eq(try(4, 0, -4), "ok") -- 45 degrees
	eq(try(5, 0, -2), "behind") -- 68 degrees, 45 + 15 are allowed
	local s = Hits.new()
	eq(Hits.swing(s, sword, 10), true)
	eq(Hits.swing(s, sword, 10.5), false)
	eq(Hits.swing(s, sword, 10.95), true)
	local here = { X = 100, Y = 50, Z = -22 }
	eq((Hits.check(s, sword, 11, from, look, here, "a")), true)
	eq(select(2, Hits.check(s, sword, 11, from, look, here, "a")), "twice")
	eq((Hits.check(s, sword, 11, from, look, here, nil)), false)
	eq(select(2, Hits.check(s, sword, 13, from, look, here, "b")), "no_swing")
end)

test("Inventory: moving says what happened and never makes things out of nothing", function()
	local items = { wood = { stack = 10 }, axe = {} }
	local bag = Inventory.new(3)
	eq(Inventory.add(bag, items, "wood", 10), true)
	eq(Inventory.add(bag, items, "axe", 1), true)
	eq(Inventory.move(bag, items, 1, 1), false)
	eq(Inventory.move(bag, items, 3, 1), false) -- an empty hand
	eq(Inventory.move(bag, items, 1, 4), false)
	eq(Inventory.move(bag, items, 1, 3), true)
	eq(bag.slots[3].id, "wood")
	eq(Inventory.add(bag, items, "wood", 4), true)
	eq(Inventory.move(bag, items, 1, 3), false) -- the other stack is full
	eq(Inventory.move(bag, items, 3, 1), true)
	eq(bag.slots[1].n, 10)
	eq(bag.slots[3].n, 4)
	eq(Inventory.count(bag, "wood"), 14)
	eq(Inventory.add(bag, items, "wood", 2 ^ 31), false)
end)

test("Daily, Playtime and Codes: the change of day can be moved, waits are exact, a code starts on time", function()
	local s = Daily.new()
	eq(Daily.today(5 * DAY, -5), 4)
	eq(Daily.today(5 * DAY - 3600, 2), 5)
	Daily.claim(s, 5 * DAY + 100, 7, -5) -- still day 4 there
	eq(Daily.wait(s, 5 * DAY + 100, -5), 5 * 3600 - 100)
	local p = Playtime.new()
	Playtime.tick(p, 100, 1)
	eq(Playtime.wait(p, { 300 }, 1), 200)
	local codes = { NEW = { reward = 1, from = 100, to = 200 } }
	eq((Codes.redeem({}, codes, "new", 99)), "too_early")
	eq((Codes.redeem({}, codes, "new", 100)), "ok")
	eq((Codes.redeem({}, codes, "new", 199)), "ok")
	eq((Codes.redeem({}, codes, "new", 200)), "over")
end)

test("Placement: each edge of a plot that is not square", function()
	local sizes = { sofa = { x = 2, z = 1 } }
	local plot = Placement.new(4, 3)
	for _, bad in { { 0, 1 }, { 1, 0 }, { 4, 1 }, { 1, 4 } } do
		eq(Placement.fits(plot, sizes, "sofa", bad[1], bad[2], 0), false)
	end
	-- fills the plot with single rows: any wrong cell number would collide
	for z = 1, 3 do
		for _, x in { 1, 3 } do
			eq(type(Placement.put(plot, sizes, "sofa", x, z, 0)), "number")
		end
	end
	for x = 1, 3 do
		for z = 1, 3 do
			eq(Placement.fits(plot, sizes, "sofa", x, z, 0), false)
		end
	end
end)

test("Upgrades, Waves, Offline: the exact numbers", function()
	local def = { base = 10, growth = 1.5, value = 2, add = 1, times = 2 }
	eq(Upgrades.price(def, 0), 10)
	eq(Upgrades.price(def, 1), 15)
	eq(Upgrades.price(def, 2), 23) -- 22.5
	eq(Upgrades.price(def, 3), 34) -- 33.75
	eq(Upgrades.value(def, 3), 40) -- (2 + 3) * 2 ^ 3
	eq((Upgrades.many(def, 0, 25)), 2) -- exactly enough
	local r = { start = 10, more = 4, player = 0.5, hard = 5 }
	eq(Waves.budget(1, 1, r), 10)
	eq(Waves.budget(3, 1, r), 18)
	eq(Waves.budget(3, 3, r), 36)
	eq(Waves.budget(3, 0, r), 18) -- never less than one player
	eq(Waves.budget(5, 1, r), 36) -- 26 * 1.4 = 36.4
	eq(Waves.budget(6, 1, r), 21) -- 30 * 0.7, the rest after the hard one
	eq(Waves.budget(7, 1, r), 34)
	local o = Offline.new()
	Offline.leave(o, 1000)
	local coins = Offline.back(o, 1000 + 61, 0.5, { most = 100, least = 61 })
	eq(coins, 30) -- 30.5, rounded down
end)

test("Waves: a new kind always shows up, a limit holds, and mixing loses nobody", function()
	local kinds =
		{ zombie = { cost = 1, from = 1 }, boss = { cost = 10, from = 3, most = 1 }, ghost = { cost = 0, from = 1 } }
	local r = { start = 10, more = 0, player = 0 }
	for seed = 0, 9 do
		local at = seed / 10
		local function random(): number
			at = (at * 7 + 0.137) % 1
			return at
		end
		local list = Waves.make(kinds, 3, 1, random, r)
		eq(#list, 1)
		eq(list[1], "boss")
		eq(#Waves.make(kinds, 4, 1, function()
			return 0.99
		end, r), 10)
		local mixed = Waves.make({ a = { cost = 1, from = 1, most = 3 }, b = { cost = 1, from = 1 } }, 2, 1, random, r)
		eq(#mixed, 10)
		for i = 1, 10 do
			eq(mixed[i] == "a" or mixed[i] == "b", true)
		end
	end
	-- the weight decides: 9 of 10 are heavy ones
	local at, heavy = 0, 0
	for _ = 1, 100 do
		at += 0.0099
		local one = Waves.make({ a = { cost = 6, from = 1, weight = 9 }, b = { cost = 6, from = 1 } }, 2, 1, function()
			return at
		end, r)
		heavy += if one[1] == "a" then 1 else 0
	end
	near(heavy, 90, 2)
end)

test("Rounds: a full server starts sooner, a server with too few waits", function()
	local round = Rounds.new({ least = 2, pause = 15, length = 100, result = 5, full = 4, short = 3 })
	eq(Rounds.tick(round, 1, 2), "pause")
	Rounds.tick(round, 1, 2)
	eq(round.left, 14)
	Rounds.tick(round, 1, 4)
	eq(round.left, 3)
	eq(Rounds.tick(round, 3, 2), "play")
	Rounds.finish(round)
	eq(Rounds.tick(round, 1, 2), "result")
	eq(Rounds.tick(round, 5, 2), "pause")
	eq(Rounds.tick(round, 1, 1), "wait")
	local simple = Rounds.new({ least = 1, pause = 15, length = 100, result = 5 })
	eq(Rounds.tick(simple, 1, 1), "pause")
	Rounds.tick(simple, 1, 50)
	eq(simple.left, 14)
end)

test("Loot: luck makes the rare one heavier, not lighter", function()
	local chest = { { id = "wood", weight = 98 }, { id = "crown", weight = 1, rare = true } }
	near(Loot.odds(chest, 2).crown, 0.02, 1e-9)
end)

test("Board: one call per step, the newest number wins, a broken store loses nothing", function()
	local saved: { [string]: number }, calls, broken = {}, 0, false
	local time = 0
	local store = {}
	function store.SetAsync(_: any, key: string, value: number)
		calls += 1
		if broken then
			error("no")
		end
		saved[key] = value
	end
	function store.GetSortedAsync(_: any, up: boolean, top: number)
		calls += 1
		assert(not up, "the best come first")
		local list = {}
		for key, value in saved do
			table.insert(list, { key = key, value = value })
		end
		table.sort(list, function(a, b)
			return if a.value == b.value then a.key < b.key else a.value > b.value
		end)
		return {
			GetCurrentPage = function()
				return table.move(list, 1, math.min(top, #list), 1, {})
			end,
		}
	end
	local board = Board.new({
		store = store,
		clock = function()
			return time
		end,
		every = 60,
		top = 3,
	})
	eq(#(Board.step(board) :: any), 0)
	for i = 1, 100 do
		Board.set(board, 1, i)
	end
	Board.set(board, 2, 100)
	Board.set(board, 3, 7.9)
	Board.set(board, 4, 0 / 0)
	calls = 0
	eq(Board.step(board), nil)
	eq(calls, 1)
	eq(saved["1"], 100)
	broken = true
	Board.step(board)
	eq(saved["2"], nil)
	broken = false
	Board.gone(board, 2)
	for _ = 1, 4 do
		Board.step(board)
	end
	eq(saved["2"], 100)
	eq(saved["3"], 7)
	eq(saved["4"], nil)
	eq(board.want[2], nil)
	time = 61
	local rows = Board.step(board) :: { Board.Row }
	eq(#rows, 3)
	eq(rows[2].place, 1)
	eq(rows[3].place, 3)
	eq(rows[3].id, 3)
end)

test("Events: everything goes back, in the opposite order, also when the event breaks", function()
	local world = { gravity = 196, light = 2, log = "" }
	local all: any = world
	local function set(key: string, value: number, undo: (() -> ()) -> ())
		local before = all[key]
		undo(function()
			all[key] = before
			world.log ..= key .. " "
		end)
		all[key] = value
	end
	local defs: Events.Defs = {
		Calm = {
			seconds = 60,
			start = function(undo)
				set("gravity", 60, undo)
				set("light", 5, undo)
				set("gravity", 30, undo)
			end,
		},
		Broken = {
			seconds = 60,
			start = function(undo)
				set("light", 9, undo)
				error("oh no")
			end,
		},
		BadBack = {
			seconds = 5,
			start = function(undo)
				set("light", 7, undo)
				undo(function()
					error("stuck")
				end)
			end,
		},
	}
	local s = Events.new()
	eq(Events.start(s, defs, "Nothing", 0), "unknown")
	eq(Events.start(s, defs, "Calm", 100), "ok")
	eq(world.gravity, 30)
	eq(Events.start(s, defs, "BadBack", 101), "busy")
	eq(Events.step(s, 159), nil)
	eq(world.light, 5)
	eq(Events.step(s, 160), "Calm")
	eq(world.gravity, 196)
	eq(world.light, 2)
	eq(world.log, "gravity light gravity ")
	eq(Events.step(s, 161), nil)
	eq(Events.start(s, defs, "Broken", 200), "broken")
	eq(world.light, 2)
	eq(#s.errors, 1)
	eq(Events.start(s, defs, "BadBack", 300), "ok")
	eq(Events.step(s, 305), "BadBack")
	eq(world.light, 2)
	eq(#s.errors, 2)
	eq(Events.stop(s), nil)
end)

test("Events: several together, the end of one never ends another", function()
	local w = Wishes.new({ Gravity = 196, Cash = 1 })
	local function event(id: string, seconds: number, wants: { [string]: number }): Events.Def
		return {
			seconds = seconds,
			start = function(undo)
				undo(function()
					Wishes.drop(w, id)
				end)
				for key, value in wants do
					Wishes.want(w, key, id, value)
				end
				if id == "Broken" then
					error("oh no")
				end
			end,
		}
	end
	local defs: Events.Defs = {
		Moon = event("Moon", 60, { Gravity = 60, Cash = 2 }),
		Gold = event("Gold", 30, { Cash = 3 }),
		Rush = event("Rush", 30, { Cash = 9 }),
		Broken = event("Broken", 30, { Cash = 50 }),
	}
	local all = Events.many(3)
	eq(Events.add(all, defs, "Nothing", 0), "unknown")
	eq(Events.add(all, defs, "Moon", 0), "ok")
	eq(Events.add(all, defs, "Moon", 1), "busy")
	eq(Events.add(all, defs, "Gold", 10), "ok")
	eq(Wishes.sum(w, "Cash", 5), 4)
	eq(Events.add(all, defs, "Broken", 10), "broken")
	eq(#all.errors, 1)
	eq(Wishes.sum(w, "Cash", 5), 4)
	eq(Events.add(all, defs, "Rush", 10), "ok")
	eq(Wishes.sum(w, "Cash", 5), 5)
	eq(table.concat(Events.running(all), " "), "Moon Gold Rush")
	defs.More = event("More", 5, {})
	eq(Events.add(all, defs, "More", 11), "busy") -- three run
	eq(#Events.stepAll(all, 39), 0)
	eq(table.concat(Events.stepAll(all, 40), " "), "Gold Rush") -- both in the same second
	eq(Wishes.of(w, "Gravity"), 60)
	eq(Wishes.sum(w, "Cash", 5), 2)
	eq(Events.add(all, defs, "Gold", 41), "ok")
	eq(Events.drop(all, "Moon"), true)
	eq(Events.drop(all, "Moon"), false)
	eq(Wishes.of(w, "Gravity"), 196)
	eq(Wishes.sum(w, "Cash", 5), 3)
	Events.stopAll(all)
	eq(#Events.running(all), 0)
	eq(Wishes.sum(w, "Cash", 5), 1)
end)

test("Wishes: the strongest counts, any order of leaving ends at the normal value", function()
	local normal = { Gravity = 196, Music = 0.5 }
	for _, order in { { "a", "b", "c" }, { "c", "b", "a" }, { "b", "c", "a" } } do
		local s = Wishes.new(normal)
		eq(Wishes.of(s, "Gravity"), 196)
		Wishes.want(s, "Gravity", "a", 60)
		Wishes.want(s, "Gravity", "b", 150, 2)
		eq(Wishes.of(s, "Gravity"), 150)
		Wishes.want(s, "Gravity", "c", 90)
		eq(Wishes.of(s, "Gravity"), 150)
		Wishes.want(s, "Music", "a", 0)
		eq(Wishes.of(s, "Music"), 0)
		for _, who in order do
			local keys = Wishes.drop(s, who)
			eq(table.concat(keys, " "), if who == "a" then "Gravity Music" else "Gravity")
		end
		eq(Wishes.of(s, "Gravity"), 196)
		eq(Wishes.of(s, "Music"), 0.5)
	end
	local s = Wishes.new(normal)
	Wishes.want(s, "Gravity", "a", 60)
	Wishes.want(s, "Gravity", "c", 90)
	eq(Wishes.of(s, "Gravity"), 90) -- equally strong: the newer one
	Wishes.want(s, "Gravity", "a", 70)
	eq(Wishes.of(s, "Gravity"), 70)
	Wishes.drop(s, "a")
	eq(Wishes.of(s, "Gravity"), 90)
	eq(#Wishes.drop(s, "a"), 0)
	eq((pcall(Wishes.want, s, "Gravty", "a", 1)), false)
end)

test("Together: grows and shrinks with those who help, ends once, leaving never ends it", function()
	local goal = Together.new(function(helpers)
		return 10 * helpers
	end)
	eq(goal.need, 10)
	eq(Together.help(goal, 1, 1), false) -- not here yet
	eq(goal.done, 0)
	for id = 1, 5 do
		Together.join(goal, id)
	end
	eq(goal.need, 10) -- five watch, nobody helped
	eq(Together.help(goal, 1, 9), false)
	eq(goal.need, 10)
	eq(Together.help(goal, 2, 9), false)
	eq(goal.need, 20)
	eq(Together.help(goal, 2, -5), false)
	eq(Together.help(goal, 2, 0 / 0), false)
	eq(#Together.winners(goal), 0)
	eq(Together.help(goal, 3, 5), false)
	eq(goal.need, 30)
	-- 23 are done, for one helper 10 would be enough: still one more hit
	Together.leave(goal, 5) -- only watched
	eq(goal.need, 30)
	Together.leave(goal, 2)
	eq(goal.need, 24)
	Together.leave(goal, 3)
	eq(goal.need, 24)
	eq(goal.over, false)
	Together.join(goal, 3)
	eq(goal.need, 24)
	eq(Together.help(goal, 4, 2), false) -- a third helper: 30 again
	eq(goal.need, 30)
	eq(Together.help(goal, 3, 99), true)
	eq(goal.done, 30)
	eq(goal.helped[3], 10)
	eq(Together.help(goal, 1, 1), false)
	Together.join(goal, 5)
	eq(goal.need, 30)
	-- 2 helped but left, 5 only watched
	eq(table.concat(Together.winners(goal), " "), "1 3 4")
	eq(table.concat(Together.winners(goal, 9), " "), "1 3")
	eq(table.concat(Together.winners(goal, 10), " "), "3")
end)

test("Moments: one after the other, small gains add up, big ones wait for a calm second", function()
	local s = Moments.new()
	local gain = { size = "small" :: Moments.Size, key = "Coins", amount = 5 }
	Moments.add(s, gain)
	Moments.add(s, { size = "big", key = "Pet", amount = 1 })
	Moments.add(s, gain)
	Moments.add(s, { size = "small", key = "Gems", amount = 1 })
	eq(gain.amount, 5) -- the caller's table stays as it was
	eq(#s.queue, 3)
	local first, over = Moments.step(s, 10, true)
	eq((first :: Moments.Moment).amount, 10)
	eq(over, nil)
	eq((Moments.step(s, 11.1, true)), nil)
	-- busy: the big one waits, the next small one passes it
	first, over = Moments.step(s, 11.25, true)
	eq((first :: Moments.Moment).key, "Gems")
	eq((over :: Moments.Moment).key, "Coins")
	first, over = Moments.step(s, 13, true)
	eq(first, nil)
	eq((over :: Moments.Moment).key, "Gems")
	first, over = Moments.step(s, 14, false)
	eq((first :: Moments.Moment).key, "Pet")
	eq(over, nil)
end)

test("Moments: a tap ends one moment, not too early and never two", function()
	local s = Moments.new()
	eq(Moments.skip(s, 0), false)
	Moments.add(s, { size = "big", key = "A", amount = 1 })
	Moments.add(s, { size = "big", key = "B", amount = 1 })
	Moments.step(s, 1, false)
	eq(Moments.skip(s, 1.25), false)
	eq((Moments.step(s, 1.35, false)), nil)
	eq(Moments.skip(s, 1.45), true)
	eq(Moments.skip(s, 1.46), true)
	eq((Moments.step(s, 1.5, false) :: Moments.Moment).key, "B")
	eq(Moments.skip(s, 1.6), false)
	eq((Moments.step(s, 7.4, false)), nil)
	local first, over = Moments.step(s, 7.6, false)
	eq(first, nil)
	eq((over :: Moments.Moment).key, "B")
	eq((Moments.step(s, 9, false)), nil)
	Moments.add(s, { size = "big", key = "Later", amount = 1 })
	Moments.add(s, { size = "big", key = "Now", amount = 1, first = true })
	eq((Moments.step(s, 9.1, true) :: Moments.Moment).key, "Now")
	eq((select(2, Moments.step(s, 20, true)) :: Moments.Moment).key, "Now")
	table.clear(s.queue)
	Moments.add(s, { size = "medium", key = "C", amount = 1 })
	Moments.step(s, 30, false)
	eq((select(2, Moments.step(s, 32, false))), nil)
	eq((select(2, Moments.step(s, 32.7, false)) :: Moments.Moment).key, "C")
end)

test("Falling: same places for everybody, nothing on top of anything", function()
	local area = { x = 60, z = 40, apart = 8, lying = 20, blocked = { { x = 0, z = 0, r = 12 } } }
	for seed = 1, 30 do
		local server, client, late = Falling.new(seed, area), Falling.new(seed, area), Falling.new(seed, area)
		Falling.skip(late, 50)
		for n = 1, 80 do
			local x, z, turn = Falling.next(server)
			local cx, cz, cturn = Falling.next(client)
			eq(cx, x)
			eq(cz, z)
			eq(cturn, turn)
			if n > 50 then
				eq((Falling.next(late)), x)
			end
			eq(math.abs(x) <= 60 and math.abs(z) <= 40 and turn >= 0 and turn <= math.pi * 2, true)
			eq(x * x + z * z >= 16 * 16, true)
			for i, a in server.spots do
				for j = 1, i - 1 do
					local b = server.spots[j]
					eq((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 >= 64, true)
				end
			end
		end
		eq(#server.spots, 20)
		eq(server.tight, 0)
	end
	-- no room: still a place, and it says so
	local full = Falling.new(1, { x = 5, z = 5, apart = 20, lying = 10 })
	Falling.skip(full, 10)
	eq(full.tight, 9)
	-- seeds next to each other are not places next to each other
	local a, b = Falling.next(Falling.new(100, area)), Falling.next(Falling.new(101, area))
	eq(math.abs(a - b) > 1, true)
end)

test("Falling: the lowest corner touches the ground at every angle", function()
	local size, box = Vector3.new(4, 2, 6), CFrame.new(0, 1, 0.5) -- the pivot is at the bottom
	near(Falling.lift(size, box, CFrame.new()), 0, 1e-5)
	near(Falling.lift(size, box, CFrame.Angles(math.pi, 0, 0)), 2, 1e-5)
	for n = 1, 200 do
		local turn = CFrame.new(50, 9, 3) * CFrame.Angles(n * 0.7, n * 1.3, n * 2.1)
		local at = CFrame.new(0, Falling.lift(size, box, turn), 0) * turn.Rotation * box
		local low = math.huge
		for i = 0, 7 do
			local corner =
				Vector3.new(if i % 2 == 0 then 2 else -2, if i % 4 < 2 then 1 else -1, if i < 4 then 3 else -3)
			low = math.min(low, (at * corner).Y)
		end
		near(low, 0, 1e-4)
	end
end)

test("Falling: less pay after the limit, never nothing", function()
	eq(Falling.pay(10, 100, 10, 5), 100)
	eq(Falling.pay(11, 100, 10, 5), 50)
	eq(Falling.pay(12, 100, 10, 5), 33)
	eq(Falling.pay(500, 100, 10, 5), 5)
	eq(Falling.pay(500, 3, 10, 5), 3)
end)

print(`{passed} passed, {failed} failed`)
if failed > 0 then
	error("tests failed", 0)
end
