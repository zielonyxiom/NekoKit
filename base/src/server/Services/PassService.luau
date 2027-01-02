--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	PassService: who has which game pass. Everything else asks here, never the client.

		PassService:Owns(player, "DoubleCoins") -> boolean     -- has it now: bought, or trying it for free
		PassService:Bought(player, "DoubleCoins") -> boolean   -- paid for it. Only this may give something that stays
		PassService.Changed.Event:Connect(function(player, key, has) end)   -- bought right now, found on join, or gone
		player:GetAttribute("Pass_DoubleCoins")                -- for the client's screens only

	* From the first moment the saved answer counts. So a limit that a pass makes larger (storage, team, slots) is right
	  before anything is sorted or trimmed, and a paying player loses nothing while Roblox is still thinking.
	* The purchase window's "finished" event is only a hint: it also comes when a free trial starts, and a cheater may
	  fake it. So it gives nothing. It makes us ask Roblox, again and again with longer waits, until the answer is yes.
	* Only bought passes are saved. A trial ends with the visit, so it lives in this table and not in the save.
	* When Roblox is down, a pass the player bought before still works.
	* Passes with Id 0 don't exist yet: nobody owns them.
]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local TRIES = 6 -- waits 1, 2, 4, 8 and 16 seconds between them

local PassService = {
	Name = "PassService",
	Priority = 45,
	Modules = (nil :: any) :: { [string]: any },
	Changed = Instance.new("BindableEvent"),
}

local passes = Config.Products.Passes

local has: { [Player]: { [string]: boolean } } = {}
local asking: { [Player]: { [string]: boolean } } = {} -- a purchase we are waiting for, once per pass

-- has it now, and paid for it. nil: no answer
local function ask(player: Player, id: number): (boolean?, boolean?)
	local ok, active = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, id)
	if not ok then
		return nil, nil
	elseif not active then
		return false, false
	end
	local fine, pass = pcall(MarketplaceService.GetPassOwnershipAsync, MarketplaceService, player, id)
	return true, if fine then pass.Owned == true else nil
end

-- wanted: a purchase was reported, so "no" can still become "yes" in a few seconds
local function check(self: typeof(PassService), player: Player, key: string, id: number, wanted: boolean): boolean
	local Data = self.Modules.DataService
	for try = 1, TRIES do
		local active, bought = ask(player, id)
		local data = Data:Get(player)
		if player.Parent ~= Players or not data then
			return false
		end
		if active ~= nil and (active or not wanted) then
			local before = self:Owns(player, key)
			if bought ~= nil and bought ~= self:Bought(player, key) then
				Data:Set(player, { "Purchases", "Passes", key }, bought)
			end
			if not has[player] then
				has[player] = {}
			end
			has[player][key] = active
			player:SetAttribute(`Pass_{key}`, active)
			if before ~= active then
				PassService.Changed:Fire(player, key, active)
			end
			return active
		end
		if try < TRIES then
			task.wait(2 ^ (try - 1))
		end
	end
	warn(`[Pass] {key}: no {if wanted then "purchase" else "answer"} found for {player.UserId}, nothing changed`)
	return false
end

function PassService.Bought(self: typeof(PassService), player: Player, key: string): boolean
	local data = self.Modules.DataService:Get(player)
	return data ~= nil and data.Purchases.Passes[key] == true
end

function PassService.Owns(self: typeof(PassService), player: Player, key: string): boolean
	local now = has[player] and has[player][key]
	return if now ~= nil then now else self:Bought(player, key)
end

function PassService.Start(self: typeof(PassService))
	local Data = self.Modules.DataService
	local function joined(player: Player)
		for key, pass in passes do
			if pass.Id ~= 0 then
				player:SetAttribute(`Pass_{key}`, self:Bought(player, key))
				task.spawn(check, self, player, key, pass.Id, false)
			end
		end
	end
	Data.Loaded.Event:Connect(joined)
	for _, player in Players:GetPlayers() do
		if Data:Get(player) then
			joined(player)
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		has[player], asking[player] = nil, nil
	end)

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, id: number, bought: boolean)
		if not bought then
			return
		end
		for key, pass in passes do
			local open = asking[player] or {}
			if pass.Id == id and id ~= 0 and not open[key] and player.Parent == Players then
				asking[player] = open
				open[key] = true
				local yes = check(self, player, key, id, true)
				open[key] = false
				if yes and self:Bought(player, key) then
					Net.fire("Ui.Notify", player, "purchase_ok", key)
				end
			end
		end
	end)

	Net.handle("Shop.PromptPass", function(player: Player, key: string)
		local id = passes[key].Id
		if id ~= 0 and not self:Bought(player, key) then -- who is trying it may still buy it
			MarketplaceService:PromptGamePassPurchase(player, id)
		end
	end)
end

return PassService
