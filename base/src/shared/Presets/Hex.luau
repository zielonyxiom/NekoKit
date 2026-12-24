--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
-- "#RRGGBB" -> r, g, b in 0..255. Pure; errors on malformed input so a bad preset fails loudly in tests.
local function hex(s: string): (number, number, number)
	local r, g, b = string.match(s, "^#(%x%x)(%x%x)(%x%x)$")
	if not r then
		error(`bad hex color '{s}'`, 2)
	end
	return tonumber(r, 16) :: number, tonumber(g, 16) :: number, tonumber(b, 16) :: number
end
return hex
