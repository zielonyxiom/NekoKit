--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Pure-logic tests. Run on any machine, no Studio:   lune run tests/run.luau
	(CI runs the same file.) Modules under test must not touch Roblox globals.
	Gameplay that needs the engine is tested by the QA agent in Studio (see docs/QA.md).
]]
local Guard = require("../src/shared/Util/Guard")
local Format = require("../src/shared/Util/Format")
local WeightedRandom = require("../src/shared/Util/WeightedRandom")
local RateLimiter = require("../src/shared/Util/RateLimiter")
local hex = require("../src/shared/Presets/Hex")
local Palettes = require("../src/shared/Presets/Palettes")
local Gradients = require("../src/shared/Presets/Gradients")
local Rigs = require("../src/shared/Presets/Lighting")
local Materials = require("../src/shared/Presets/Materials")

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

test("Guard.number rejects NaN and inf", function()
	local n = Guard.number(0, 10)
	eq((n(0 / 0)), false)
	eq((n(math.huge)), false)
	eq((n(5)), true)
	eq((n(11)), false)
end)

test("Guard.id blocks odd characters", function()
	local id = Guard.id(16)
	eq((id("egg_basic")), true)
	eq((id("egg basic")), false)
	eq((id("")), false)
	eq((id(string.rep("a", 17))), false)
end)

test("Guard.tuple rejects extra args", function()
	local t = Guard.tuple(Guard.integer(1, 3))
	eq((t({ 2 }, 1)), true)
	eq((t({ 2, 9 }, 2)), false)
	eq((t({ 2.5 }, 1)), false)
end)

test("Guard.string rejects text that a DataStore can't save", function()
	local s = Guard.string(20)
	eq((s("żółw 猫")), true)
	eq((s("\xff\xfe")), false)
	eq((s(string.rep("a", 21))), false)
end)

test("Guard.shape rejects smuggled keys", function()
	local s = Guard.shape({ a = Guard.boolean() })
	eq((s({ a = true })), true)
	eq((s({ a = true, price = 0 })), false)
end)

test("Format.abbreviate", function()
	eq(Format.abbreviate(999), "999")
	eq(Format.abbreviate(1000), "1K")
	eq(Format.abbreviate(1234), "1.23K")
	eq(Format.abbreviate(100000), "100K")
	eq(Format.abbreviate(15300000), "15.3M")
	eq(Format.abbreviate(-2500), "-2.5K")
	eq(Format.abbreviate(1150), "1.15K")
	eq(Format.abbreviate(999999), "999K")
	eq(Format.abbreviate(21950), "21.9K")
	eq(Format.abbreviate(999.9999), "999")
	eq(Format.abbreviate(0.29 * 100), "29")
	eq(Format.abbreviate(-0.4), "0")
	eq(Format.abbreviate(0 / 0), "0")
	eq(Format.abbreviate(5e36), "5000Dc") -- the last suffix has no next one
end)

test("Format: short numbers never promise too much and never start with 1000", function()
	local value = { [""] = 1, K = 1e3, M = 1e6, B = 1e9, T = 1e12, Qa = 1e15 }
	for power = 0, 16 do
		for _, head in { 1, 1.005, 1.15, 2.2, 4.35, 9.99, 9.995, 9.9999 } do
			for _, n in { math.floor(head * 10 ^ power), math.floor(head * 10 ^ power) + 1 } do
				local text = Format.abbreviate(n)
				local digits, suffix = text:match("^([%d%.]+)(%a*)$")
				local shown = tonumber(digits) :: number
				assert(shown < 1000, text)
				shown *= value[suffix]
				assert(shown <= n * (1 + 1e-9), `{text} is more than {n}`)
				assert(n - shown <= n * 0.01, `{text} is far from {n}`)
				eq(Format.exact(n), math.abs(shown - n) <= n * 1e-9)
			end
		end
	end
	eq(Format.exact(1250000), true)
	eq(Format.exact(1234567), false)
	eq(Format.exact(0), true)
end)

test("Format.plain", function()
	eq(Format.plain(3 * 0.1 * 100), "30")
	eq(Format.plain(1.25), "1.25")
	eq(Format.plain(1 / 3), "0.33")
	eq(Format.plain(1 / 3, 0), "0")
	eq(Format.plain(100, 0), "100")
	eq(Format.plain(-0.001), "0")
end)

test("Format.commas / clock / chance", function()
	eq(Format.commas(1234567), "1,234,567")
	eq(Format.commas(100), "100")
	eq(Format.commas(0.29 * 100), "29")
	eq(Format.commas(1e21), "1,000,000,000,000,000,000,000")
	eq(Format.commas(-0.4), "0")
	eq(Format.clock(75), "1:15")
	eq(Format.clock(59.9), "0:59")
	eq(Format.clock(3725), "1:02:05")
	eq(Format.chance(0.5), "50%")
	eq(Format.chance(0.0123), "1.23%")
	eq(Format.chance(0.00001), "1 in 100,000")
end)

local entries = {
	{ value = "common", weight = 90, rank = 1 },
	{ value = "rare", weight = 9, rank = 2 },
	{ value = "mythic", weight = 1, rank = 3 },
}

test("WeightedRandom.odds sum to 1 and luck boosts", function()
	local o = WeightedRandom.odds(entries)
	eq(math.abs(o[1] + o[2] + o[3] - 1) < 1e-9, true)
	local lucky = WeightedRandom.odds(entries, { luck = 2, luckFromRank = 3 })
	eq(lucky[3] > o[3], true)
end)

test("WeightedRandom.pick boundaries", function()
	eq((WeightedRandom.pick(entries, function()
		return 0
	end)), "common")
	eq((WeightedRandom.pick(entries, function()
		return 0.999999
	end)), "mythic")
end)

test("WeightedRandom.pickWithPity forces the tier", function()
	local low = function()
		return 0
	end
	local v, _, misses = WeightedRandom.pickWithPity(entries, low, 8, 10, 3)
	eq(v, "common")
	eq(misses, 9)
	local place
	v, place, misses = WeightedRandom.pickWithPity(entries, low, 9, 10, 3)
	eq(v, "mythic")
	eq(place, 3) -- its place in the whole list, not among the rare ones
	eq(misses, 0)
end)

test("RateLimiter burst then refill", function()
	local t = 0
	local r = RateLimiter.new(2, 1, function()
		return t
	end)
	eq(r:take("p"), true)
	eq(r:take("p"), true)
	eq(r:take("p"), false)
	t = 1
	eq(r:take("p"), true)
	eq(r:take("p"), false) -- the same second counts once
	r:forget("p")
	eq(r:take("p", 2), true) -- new, so full
	local slow = RateLimiter.new(1, 0.1, function()
		return t
	end)
	eq(slow:take("p"), true)
	t += 5
	eq(slow:take("p"), false) -- half a token
	t += 5
	eq(slow:take("p"), true)
end)

test("Presets: every palette has 5 valid colors", function()
	for name, p in Palettes do
		assert(#p.hex == 5, name)
		for _, h in p.hex do
			hex(h)
		end
	end
end)

test("Presets: gradient stops start at 0, end at 1, increase", function()
	for name, g in Gradients do
		local stops = g.stops
		assert(#stops >= 2, name)
		eq(stops[1][1], 0)
		eq(stops[#stops][1], 1)
		for i = 2, #stops do
			assert((stops[i][1] :: number) > (stops[i - 1][1] :: number), name)
		end
		for _, s in stops do
			hex(s[2] :: string)
		end
	end
end)

test("Presets: lighting and material colors parse", function()
	for _, rig in Rigs do
		for _, section in { rig.lighting, rig.atmosphere or {}, rig.color or {} } :: { { [string]: any } } do
			for _, v in section do
				if type(v) == "string" and string.sub(v, 1, 1) == "#" then
					hex(v)
				end
			end
		end
	end
	for _, m in Materials do
		hex(m.color)
	end
end)

test("Presets: hex rejects bad input", function()
	eq((pcall(hex, "#12345")), false)
	eq((pcall(hex, "red")), false)
	local r, g, b = hex("#FF7AA8")
	eq(r, 255)
	eq(g, 122)
	eq(b, 168)
end)

print(`{passed} passed, {failed} failed`)
if failed > 0 then
	error("tests failed")
end
