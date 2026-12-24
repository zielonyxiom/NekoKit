--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
local freeze = require(script.Parent.Freeze)

export type CurrencyId = "Coins" | "Gems"

return freeze({
	Currencies = {
		Coins = { Max = 1e15, StartWith = 0 },
		Gems = { Max = 1e9, StartWith = 0 },
	},
	-- Every grant/spend carries a reason from this list. The value is the
	-- Enum.AnalyticsEconomyTransactionType name used for the Creator Hub economy dashboard.
	-- Add a reason here before using it in code.
	Reasons = {
		Gameplay = "Gameplay",
		Shop = "Shop",
		Purchase = "IAP",
		Reward = "TimedReward",
		Onboarding = "Onboarding",
		Admin = "Gameplay",
		Refund = "Gameplay",
	},
})
