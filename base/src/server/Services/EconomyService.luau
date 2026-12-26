--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	EconomyService: the only writer of currencies.

		EconomyService:Grant(player, "Coins", 50, "Gameplay")   -> boolean
		EconomyService:Spend(player, "Coins", 30, "Shop", "sword_basic") -> boolean   (atomic check + subtract)
		EconomyService:Balance(player, "Coins") -> number

	Whole numbers only: a grant is rounded down, a price is rounded up, so nothing is ever free.
	The limit of a currency stops earning, never something that was paid with Robux.

	Amounts come from Config on the server, never from a client packet.
	Every change logs an AnalyticsService economy event, so sources and sinks show up on the Creator Hub.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local EconomyService = {
	Name = "EconomyService",
	Priority = 90,
	Modules = (nil :: any) :: { [string]: any },
}

local currencies = (Config.Economy.Currencies :: any) :: { [string]: { Max: number, StartWith: number } }
local reasons = (Config.Economy.Reasons :: any) :: { [string]: string }

local function valid(currency: string, amount: number, reason: string): boolean
	if currencies[currency] == nil then
		warn(`[Economy] unknown currency {currency}`)
		return false
	end
	if reasons[reason] == nil then
		warn(`[Economy] unknown reason {reason}; add it to Config.Economy.Reasons`)
		return false
	end
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount == math.huge then
		warn(`[Economy] bad amount {amount}`)
		return false
	end
	return true
end

function EconomyService.Balance(self: typeof(EconomyService), player: Player, currency: string): number
	local data = self.Modules.DataService:Get(player)
	return if data then (data.Currencies :: any)[currency] or 0 else 0
end

function EconomyService.Grant(
	self: typeof(EconomyService),
	player: Player,
	currency: string,
	amount: number,
	reason: string,
	sku: string?
): boolean
	if not valid(currency, amount, reason) then
		return false
	end
	local data = self.Modules.DataService:Get(player)
	if not data then
		return false
	end
	local whole = math.floor(amount)
	if whole < 1 then
		return false
	end
	local before = (data.Currencies :: any)[currency] or 0
	local limit = if reason == "Purchase" then math.huge else math.max(currencies[currency].Max, before)
	local after = math.min(before + whole, limit)
	if after == before then
		return true -- Full. Nothing changed, so nothing is logged.
	end
	self.Modules.DataService:Set(player, { "Currencies", currency }, after)
	self.Modules.AnalyticsService:Economy(player, "Source", currency, after - before, after, reasons[reason], sku)
	return true
end

function EconomyService.Spend(
	self: typeof(EconomyService),
	player: Player,
	currency: string,
	amount: number,
	reason: string,
	sku: string?
): boolean
	if not valid(currency, amount, reason) then
		return false
	end
	local data = self.Modules.DataService:Get(player)
	if not data then
		return false
	end
	local before = (data.Currencies :: any)[currency] or 0
	local cost = math.ceil(amount)
	if before < cost then
		return false
	end
	-- No yield between the check and the write: Luau runs this to completion, so it is atomic per server.
	local after = before - cost
	self.Modules.DataService:Set(player, { "Currencies", currency }, after)
	self.Modules.AnalyticsService:Economy(player, "Sink", currency, cost, after, reasons[reason], sku)
	return true
end

return EconomyService
