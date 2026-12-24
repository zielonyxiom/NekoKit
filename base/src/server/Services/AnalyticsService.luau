--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	AnalyticsService (ours): thin, safe wrapper over Roblox AnalyticsService.

	Why: Discovery ranks games on D1 / D7 / D28 retention, session quality, co-play and spend.
	We cannot improve what we do not measure, so every game ships with:
	  * Onboarding funnel  (steps 1..N, first session only)  -> where new players quit
	  * Economy events     (every Source/Sink)               -> inflation, what people buy
	  * Custom events      (a short, fixed list)             -> core loop counts
	All calls are pcall-wrapped: analytics must never break gameplay.
]]
local RobloxAnalytics = game:GetService("AnalyticsService")

local AnalyticsService = {
	Name = "AnalyticsService",
	Priority = 95,
}

local function safe(label: string, fn: (...any) -> (), ...: any)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn(`[Analytics] {label} failed: {err}`)
	end
end

function AnalyticsService.Economy(
	_self: typeof(AnalyticsService),
	player: Player,
	flow: "Source" | "Sink",
	currency: string,
	amount: number,
	balance: number,
	transactionType: string,
	sku: string?
)
	local flowEnum = (Enum.AnalyticsEconomyFlowType :: any)[flow]
	local txName = (Enum.AnalyticsEconomyTransactionType :: any)[transactionType]
	local txValue = if txName then txName.Name else transactionType
	safe("Economy", function()
		RobloxAnalytics:LogEconomyEvent(player, flowEnum, currency, amount, balance, txValue, sku)
	end)
end

-- Step numbers start at 1 and only go up. Name them in the GDD's onboarding table.
function AnalyticsService.Onboarding(_self: typeof(AnalyticsService), player: Player, step: number, stepName: string)
	safe("Onboarding", function()
		RobloxAnalytics:LogOnboardingFunnelStepEvent(player, step, stepName)
	end)
end

function AnalyticsService.Custom(_self: typeof(AnalyticsService), player: Player, eventName: string, value: number?)
	safe("Custom", function()
		RobloxAnalytics:LogCustomEvent(player, eventName, value or 1)
	end)
end

return AnalyticsService
