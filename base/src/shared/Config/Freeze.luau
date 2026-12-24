--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Deep freeze for config tables, so a stray write errors instead of silently changing game balance.
local function deepFreeze<T>(t: T): T
	local tbl = t :: any
	if type(tbl) ~= "table" or table.isfrozen(tbl) then
		return t
	end
	for _, v in tbl do
		if type(v) == "table" then
			deepFreeze(v)
		end
	end
	return table.freeze(tbl) :: any
end
return deepFreeze
