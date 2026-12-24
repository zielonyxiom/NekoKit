--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Developer products and passes. Ids are filled in after the owner creates them on the Creator Hub.
	Id 0 = not created yet: the purchase prompt is hidden and the receipt handler rejects it.
	Grants are declarative so ReceiptService can apply them without per-product code.
]]
local freeze = require(script.Parent.Freeze)

export type Grant = { Currency: string, Amount: number }
export type Product = { Id: number, Grant: Grant }
export type Pass = { Id: number, Perk: string }

return freeze({
	Products = {
		Gems_Small = { Id = 0, Grant = { Currency = "Gems", Amount = 100 } },
		Gems_Medium = { Id = 0, Grant = { Currency = "Gems", Amount = 550 } },
	} :: { [string]: Product },
	Passes = {
		DoubleCoins = { Id = 0, Perk = "DoubleCoins" },
	} :: { [string]: Pass },
})
