--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Feature flags: ship code dark, turn it on without a code change during the launch week.
	Live values can be overridden at runtime with Roblox Configs (Creator Hub) once wired in FlagService.
]]
local freeze = require(script.Parent.Freeze)

return freeze({
	Trading = false,
	DailyRewards = true,
	DebugPanel = false,
})
