--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	PassService: who owns which game pass. Everything else asks here, never the client.

		PassService:Owns(player, "DoubleCoins") -> boolean
		PassService.Changed.Event:Connect(function(player, key) end)   -- bought right now, or found on join

	* Checked on join and after a purchase. Roblox answers slowly sometimes, so a failed check is tried again.
	* The answer is remembered in the profile. When Roblox is down, a pass the player had before still works.
	* The purchase window's "finished" event says only that the window closed. After it says yes we give the
	  pass for this visit and ask Roblox again on the next join.
	* Passes with Id 0 don't exist yet: nobody owns them.
]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local TRIES = 4

local PassService = {
	Name = "PassService",
	Priority = 45,
	Modules = (nil :: any) :: { [string]: any },
	Changed = Instance.new("BindableEvent"),
}

local passes = Config.Products.Passes

local function set(self: typeof(PassService), player: Player, key: string, owned: boolean)
	local Data = self.Modules.DataService
	local data = Data:Get(player)
	if not data or (data.Purchases.Passes[key] == true) == owned then
		return
	end
	Data:Set(player, { "Purchases", "Passes", key }, owned)
	if owned then
		PassService.Changed:Fire(player, key)
	end
end

local function check(self: typeof(PassService), player: Player, key: string, id: number)
	for try = 1, TRIES do
		local ok, owned = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, id)
		if player.Parent ~= Players then
			return
		end
		if ok then
			set(self, player, key, owned)
			return
		end
		task.wait(2 ^ try)
	end
	warn(`[Pass] {key}: no answer for {player.UserId}, keeping what was saved`)
end

function PassService.Owns(self: typeof(PassService), player: Player, key: string): boolean
	local data = self.Modules.DataService:Get(player)
	return data ~= nil and data.Purchases.Passes[key] == true
end

function PassService.Start(self: typeof(PassService))
	local Data = self.Modules.DataService
	local function joined(player: Player)
		for key, pass in passes do
			if pass.Id ~= 0 then
				task.spawn(check, self, player, key, pass.Id)
			end
		end
	end
	Data.Loaded.Event:Connect(joined)
	for _, player in Players:GetPlayers() do
		if Data:Get(player) then
			joined(player)
		end
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, id: number, bought: boolean)
		if not bought then
			return
		end
		for key, pass in passes do
			if pass.Id == id and id ~= 0 then
				set(self, player, key, true)
				Net.fire("Ui.Notify", player, "purchase_ok", key)
			end
		end
	end)

	Net.handle("Shop.PromptPass", function(player: Player, key: string)
		local id = passes[key].Id
		if id ~= 0 and not self:Owns(player, key) then
			MarketplaceService:PromptGamePassPurchase(player, id)
		end
	end)
end

return PassService
