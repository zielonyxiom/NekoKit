--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Feature flags: ship code dark, turn it on without a code change during the launch week.
	Read them with FlagService:Get(name). A Roblox Config with the same name (Creator Hub) wins while the game is live.
]]
local freeze = require(script.Parent.Freeze)

return freeze({
	Trading = false,
	DailyRewards = true,
	DebugPanel = false,
})
