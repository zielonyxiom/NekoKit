--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	The saved shape of a player. Changing it:
	  1. Bump Version.
	  2. Add a migration in DataService.MIGRATIONS[newVersion].
	  3. Update Types.ProfileData to match.
	Never rename or delete a key without a migration: ProfileStore Reconcile only adds missing keys.
]]
local freeze = require(script.Parent.Freeze)

return freeze({
	Version = 1,
	Currencies = { Coins = 0, Gems = 0 },
	Stats = { Joins = 0, PlaySeconds = 0, FirstJoin = 0 },
	Settings = { Music = 0.6, Sfx = 0.8, ReduceMotion = false },
	Funnel = { Onboarding = 0 },
	Purchases = { Passes = {} :: { [string]: boolean }, Receipts = {} :: { string } },
	NextSerial = 1,
	Systems = {} :: { [string]: any }, -- SystemsService: quests, daily gift, bag ...
})
