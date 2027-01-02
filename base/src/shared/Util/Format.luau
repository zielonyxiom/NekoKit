--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Number and time formatting for UI. Pure Luau.

local Format = {}

-- "1.50" -> "1.5", "2.00" -> "2", "100" -> "100" (only touches digits after a decimal point)
function Format.trimZeros(text: string): string
	if not string.find(text, ".", 1, true) then
		return text
	end
	local trimmed = string.gsub(text, "0+$", "")
	trimmed = string.gsub(trimmed, "%.$", "")
	return trimmed
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- 3 * 0.1 * 100 is 30.000000000000004 and 0.29 * 100 is 28.999999999999996. Both mean the whole number beside them
local function whole(n: number): number
	local near = math.round(n)
	return if math.abs(near - n) < 1e-9 then near else math.floor(n)
end

-- How many steps of 1000, and what is left with 3 digits: 1234 -> 1, 1.23
local function short(a: number): (number, number)
	local tier, scaled = 0, a
	while scaled >= 1000 - 1e-9 and tier < #SUFFIXES - 1 do
		scaled /= 1000
		tier += 1
	end
	local by = if tier == 0 or scaled >= 100 then 1 elseif scaled >= 10 then 10 else 100
	return tier, whole(scaled * by) / by
end

-- 1234 -> "1.23K", 999 -> "999", 1e15 -> "1Qa". Keeps 3 digits and always rounds down: nobody reads 22K and has 21.95K.
function Format.abbreviate(n: number): string
	if n ~= n then
		return "0"
	end
	local tier, scaled = short(math.abs(n))
	local text = Format.trimZeros(string.format(if scaled >= 1000 then "%.0f" else "%.2f", scaled))
	return (if n < 0 and text ~= "0" then "-" else "") .. text .. SUFFIXES[tier + 1]
end

-- Is the short text the whole truth? 1,250,000 yes, 1,234,567 no. For a test over every price and limit in Config
function Format.exact(n: number): boolean
	local a = math.abs(n)
	local tier, scaled = short(a)
	return math.abs(scaled * 1000 ^ tier - a) <= a * 1e-9
end

-- A number inside a sentence, never with a long tail: 30.000000000000004 -> "30", 1.25 -> "1.25", 1 / 3 -> "0.33"
function Format.plain(n: number, digits: number?): string
	local text = Format.trimZeros(string.format(`%.{digits or 2}f`, n))
	return if text == "-0" then "0" else text
end

-- 1234567 -> "1,234,567"
function Format.commas(n: number): string
	local s = string.format("%.0f", whole(math.abs(n))) -- tostring turns very big ones into 1e+21
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	out = string.gsub(out, "^,", "")
	return (if n < 0 and out ~= "0" then "-" else "") .. out
end

-- 75 -> "1:15", 3725 -> "1:02:05"
function Format.clock(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	local h, m, r = s // 3600, (s % 3600) // 60, s % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, r)
	end
	return string.format("%d:%02d", m, r)
end

-- 0.0123 -> "1.23%", 0.00001 -> "1 in 100,000"
function Format.chance(p: number): string
	if p <= 0 then
		return "0%"
	end
	if p < 0.0001 then
		return "1 in " .. Format.commas(math.floor(1 / p + 0.5))
	end
	local pct = p * 100
	local text = if pct >= 10 then string.format("%.1f", pct) else string.format("%.2f", pct)
	return Format.trimZeros(text) .. "%"
end

return table.freeze(Format)
