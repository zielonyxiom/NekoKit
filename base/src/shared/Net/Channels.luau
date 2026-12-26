--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Every network message in the game is declared here, in one place, so a reviewer can audit the whole
	attack surface by reading one file.

	ToServer channels MUST have `args` (a Guard.tuple). The server drops any call that fails it.
	Send ids and small integers, never prices, damage, rewards or positions the server can compute.

	Unreliable = true uses UnreliableRemoteEvent (cosmetic FX only, ~900 byte limit, may drop).
]]
local Guard = require(script.Parent.Parent.Util.Guard)
local Products = require(script.Parent.Parent.Config.Products)

export type Direction = "ToServer" | "ToClient"
export type Channel = {
	Direction: Direction,
	Args: ((args: { unknown }, count: number) -> (boolean, string?))?,
	Burst: number?,
	PerSecond: number?,
	Unreliable: boolean?,
}

local Channels: { [string]: Channel } = {
	-- Client asks to buy a developer product by its catalog key.
	["Shop.Prompt"] = {
		Direction = "ToServer",
		Args = Guard.tuple(Guard.oneOf(Products.Products)),
		Burst = 3,
		PerSecond = 1,
	},
	["Shop.PromptPass"] = {
		Direction = "ToServer",
		Args = Guard.tuple(Guard.oneOf(Products.Passes)),
		Burst = 3,
		PerSecond = 1,
	},
	-- Client reports onboarding progress. The server only accepts the next step, never a jump.
	["Funnel.Step"] = {
		Direction = "ToServer",
		Args = Guard.tuple(Guard.integer(1, 50)),
		Burst = 5,
		PerSecond = 2,
	},
	["Settings.Volume"] = {
		Direction = "ToServer",
		Args = Guard.tuple(Guard.oneOf({ Music = true, Sfx = true }), Guard.number(0, 1)),
	},
	["Settings.ReduceMotion"] = {
		Direction = "ToServer",
		Args = Guard.tuple(Guard.boolean()),
	},
	-- Server -> client toasts and reward popups (text keys, not free text).
	["Ui.Notify"] = { Direction = "ToClient" },
	["Fx.Burst"] = { Direction = "ToClient", Unreliable = true },
}

return table.freeze(Channels)
