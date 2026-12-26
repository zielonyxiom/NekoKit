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

-- 1234 -> "1.23K", 999 -> "999", 1e15 -> "1Qa". Keeps 3 significant digits.
function Format.abbreviate(n: number): string
	if n ~= n then
		return "0"
	end
	local sign = if n < 0 then "-" else ""
	local a = math.abs(n)
	if a < 1000 then
		return sign .. tostring(math.floor(a))
	end
	local tier = math.min(math.floor(math.log10(a) / 3), #SUFFIXES - 1)
	local scaled = a / 10 ^ (tier * 3) + 1e-9 -- 1.15 is stored as 1.1499999, without this it shows 1.14
	local text
	if scaled >= 100 then
		text = string.format("%d", math.floor(scaled))
	elseif scaled >= 10 then
		text = string.format("%.1f", math.floor(scaled * 10) / 10)
	else
		text = string.format("%.2f", math.floor(scaled * 100) / 100)
	end
	text = Format.trimZeros(text)
	return sign .. text .. SUFFIXES[tier + 1]
end

-- 1234567 -> "1,234,567"
function Format.commas(n: number): string
	local s = string.format("%.0f", math.floor(math.abs(n))) -- tostring turns very big ones into 1e+21
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	out = string.gsub(out, "^,", "")
	return (if n < 0 then "-" else "") .. out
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
