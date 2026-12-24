--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
local freeze = require(script.Parent.Freeze)

return freeze({
	-- Bump when the game ships a breaking content change; shown in the settings panel and analytics.
	BuildVersion = "0.1.0",
	-- First-session target: the player must reach the core loop within this many seconds of spawning.
	-- QA fails a build that misses it on a low-end phone.
	TimeToFunSeconds = 20,
	-- Studio uses a mock DataStore so tests never touch live data.
	DataStoreName = "PlayerData_v1",
	AutosaveSeconds = 120,
	Net = {
		-- Default token bucket for every remote unless the channel overrides it.
		DefaultBurst = 10,
		DefaultPerSecond = 5,
		-- Strikes before a player is kicked for sending invalid packets.
		KickAfterInvalid = 25,
	},
})
