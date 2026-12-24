--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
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
