--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Guard: runtime validators for anything that crosses the network.

	Types are erased at runtime, so the server must check every argument a client sends.
	A guard is a function `(value: unknown) -> (boolean, string?)`. Compose them:

		local check = Guard.tuple(Guard.id(32), Guard.integer(1, 99))
		local ok, why = check({ "egg_basic", 3 })

	Rules:
	  * Reject NaN and +/-inf on every number (they poison math and DataStores).
	  * Strings have a max length and must be valid UTF-8: one broken character in a profile and the
	    DataStore refuses every save of that player. Ids are [%w_] only.
	  * Tables are checked by shape; extra keys are rejected (no smuggled fields).
	Pure Luau: no Roblox globals, so tests run under the standalone `luau` CLI.
]]

export type Check = (value: unknown) -> (boolean, string?)

local Guard = {}

local function isFiniteNumber(value: unknown): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Guard.number(min: number?, max: number?): Check
	return function(value: unknown): (boolean, string?)
		if not isFiniteNumber(value) then
			return false, "expected finite number"
		end
		local n = value :: number
		if min and n < min then
			return false, `number below {min}`
		end
		if max and n > max then
			return false, `number above {max}`
		end
		return true, nil
	end
end

function Guard.integer(min: number?, max: number?): Check
	local base = Guard.number(min, max)
	return function(value: unknown): (boolean, string?)
		local ok, why = base(value)
		if not ok then
			return false, why
		end
		if math.floor(value :: number) ~= value then
			return false, "expected integer"
		end
		return true, nil
	end
end

function Guard.boolean(): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "boolean" then
			return false, "expected boolean"
		end
		return true, nil
	end
end

function Guard.string(maxLength: number): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "string" then
			return false, "expected string"
		end
		if #(value :: string) > maxLength then
			return false, `string longer than {maxLength}`
		end
		if not utf8.len(value :: string) then
			return false, "broken text"
		end
		return true, nil
	end
end

-- Identifier used as a key into Config tables: letters, digits, underscore.
function Guard.id(maxLength: number): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "string" then
			return false, "expected id string"
		end
		local s = value :: string
		if #s == 0 or #s > maxLength then
			return false, "bad id length"
		end
		if string.find(s, "[^%w_]") then
			return false, "bad id characters"
		end
		return true, nil
	end
end

-- Value must be a key of `set` (for example a Config catalog). This is the main anti-exploit check:
-- clients send ids, the server looks up the real numbers.
function Guard.oneOf(set: { [string]: any }): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "string" or set[value :: string] == nil then
			return false, "unknown id"
		end
		return true, nil
	end
end

function Guard.optional(inner: Check): Check
	return function(value: unknown): (boolean, string?)
		if value == nil then
			return true, nil
		end
		return inner(value)
	end
end

-- Positional arguments, exact count.
function Guard.tuple(...: Check): (args: { unknown }, count: number) -> (boolean, string?)
	local checks = { ... }
	return function(args: { unknown }, count: number): (boolean, string?)
		if count > #checks then
			return false, `expected at most {#checks} args, got {count}`
		end
		for i, check in checks do
			local ok, why = check(args[i])
			if not ok then
				return false, `arg {i}: {why}`
			end
		end
		return true, nil
	end
end

-- Table with exactly these keys (optional keys allowed to be nil), nothing else.
function Guard.shape(fields: { [string]: Check }): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "table" then
			return false, "expected table"
		end
		local t = value :: { [any]: unknown }
		for key in t do
			if type(key) ~= "string" or fields[key] == nil then
				return false, `unexpected key {tostring(key)}`
			end
		end
		for key, check in fields do
			local ok, why = check(t[key])
			if not ok then
				return false, `{key}: {why}`
			end
		end
		return true, nil
	end
end

-- Array of items, bounded length (never let a client send a 1e6-element table).
function Guard.array(item: Check, maxLength: number): Check
	return function(value: unknown): (boolean, string?)
		if type(value) ~= "table" then
			return false, "expected array"
		end
		local t = value :: { [any]: unknown }
		local count = 0
		for key in t do
			count += 1
			if type(key) ~= "number" or count > maxLength then
				return false, "bad array"
			end
		end
		for i = 1, count do
			local ok, why = item(t[i])
			if not ok then
				return false, `[{i}]: {why}`
			end
		end
		return true, nil
	end
end

return table.freeze(Guard)
