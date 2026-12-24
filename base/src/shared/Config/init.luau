--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Config: every tunable number lives under here. Services never hold magic numbers.
	Each child module returns a deep-frozen table. Designers change numbers here, nowhere else.
]]
local Config = {
	Game = require(script.Game),
	Economy = require(script.Economy),
	Products = require(script.Products),
	Flags = require(script.Flags),
	ProfileTemplate = require(script.ProfileTemplate),
}
return table.freeze(Config)
