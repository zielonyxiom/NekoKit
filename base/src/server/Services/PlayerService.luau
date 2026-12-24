--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	PlayerService: settings, onboarding funnel and play-time stats.
	Small things every game needs, kept out of gameplay services.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

-- Onboarding step names. Keep in sync with the GDD's onboarding table. Index = step number.
local ONBOARDING_STEPS = {
	"Spawned",
	"FirstAction",
	"FirstReward",
	"FirstUpgrade",
	"LoopComplete",
}

local PlayerService = {
	Name = "PlayerService",
	Modules = (nil :: any) :: { [string]: any },
}

local joinedAt: { [Player]: number } = {}

function PlayerService.Start(self: typeof(PlayerService))
	local Data = self.Modules.DataService
	local Analytics = self.Modules.AnalyticsService

	-- Advance onboarding by exactly one step. Used by gameplay services (server truth) and by the
	-- client for UI-only steps; the server ignores jumps and repeats.
	local function advance(player: Player, step: number)
		local data = Data:Get(player)
		if not data or step ~= data.Funnel.Onboarding + 1 or step > #ONBOARDING_STEPS then
			return
		end
		Data:Set(player, { "Funnel", "Onboarding" }, step)
		Analytics:Onboarding(player, step, ONBOARDING_STEPS[step])
	end
	self.Advance = advance

	Data.Loaded.Event:Connect(function(player: Player)
		joinedAt[player] = os.clock()
		advance(player, 1)
	end)

	-- Not PlayerRemoving: by then the final save may already have been sent, and the time would be lost.
	Data:OnClosing(function(player: Player, data: any)
		local t0 = joinedAt[player]
		if t0 then
			data.Stats.PlaySeconds += math.floor(os.clock() - t0)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		joinedAt[player] = nil
	end)

	Net.handle("Funnel.Step", advance)

	Net.handle("Settings.Volume", function(player: Player, which: string, value: number)
		Data:Set(player, { "Settings", which }, value)
	end)

	Net.handle("Settings.ReduceMotion", function(player: Player, value: boolean)
		Data:Set(player, { "Settings", "ReduceMotion" }, value)
	end)
end

PlayerService.Advance = function(_player: Player, _step: number) end

return PlayerService
