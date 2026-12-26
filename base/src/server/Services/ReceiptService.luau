--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	ReceiptService: the one ProcessReceipt handler. Developer products only (passes are checked on join).

	Correctness rules (Robux is real money, a bug here is a refund ticket or a dupe):
	  1. Unknown product id      -> NotProcessedYet (log it; never grant something we did not define).
	  2. Player not in server    -> NotProcessedYet (Roblox retries when they rejoin).
	  3. Receipt id already in the profile -> never grant again (Roblox may deliver twice).
	  4. Grant + remember the id in the profile, save, and say PurchaseGranted only when the id is in
	     data that the DataStore has confirmed. A failed save means NotProcessedYet: Roblox asks again,
	     rule 3 stops a second grant, and we try to save again.
]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local MAX_REMEMBERED = 100

local ReceiptService = {
	Name = "ReceiptService",
	Priority = 50,
	Modules = (nil :: any) :: { [string]: any },
}

local byProductId: { [number]: string } = {}

local function processReceipt(self: typeof(ReceiptService), receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local key = byProductId[receipt.ProductId]
	if not key then
		warn(`[Receipt] unknown product {receipt.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local Data = self.Modules.DataService
	local data = Data:WaitFor(player, 10)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local receipts = data.Purchases.Receipts
	local id = tostring(receipt.PurchaseId)
	local function confirmed(): boolean
		local saved = Data:Saved(player)
		return saved ~= nil and table.find(saved.Purchases.Receipts, id) ~= nil
	end

	if not table.find(receipts, id) then
		local grant = Config.Products.Products[key].Grant
		local granted = self.Modules.EconomyService:Grant(player, grant.Currency, grant.Amount, "Purchase", key)
		if not granted then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		table.insert(receipts, id)
		while #receipts > MAX_REMEMBERED do
			table.remove(receipts, 1)
		end
	elseif confirmed() then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	if not (Data:SaveAndWait(player) and confirmed()) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	Net.fire("Ui.Notify", player, "purchase_ok", key)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function ReceiptService.Init(_self: typeof(ReceiptService))
	for key, product in Config.Products.Products do
		if product.Id ~= 0 then
			assert(byProductId[product.Id] == nil, `[Receipt] product id {product.Id} used twice`)
			byProductId[product.Id] = key
		end
	end
end

function ReceiptService.Start(self: typeof(ReceiptService))
	MarketplaceService.ProcessReceipt = function(receipt)
		return processReceipt(self, receipt :: any)
	end

	Net.handle("Shop.Prompt", function(player: Player, key: string)
		local product = Config.Products.Products[key]
		if product.Id == 0 then
			return -- Not created on the Creator Hub yet.
		end
		MarketplaceService:PromptProductPurchase(player, product.Id)
	end)
end

return ReceiptService
