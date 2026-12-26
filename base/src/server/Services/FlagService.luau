--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	FlagService: switch parts of the live game on and off without publishing it again.

		FlagService:Get("Trading") -> boolean
		FlagService.Changed.Event:Connect(function(name, on) end)

	* The normal value is in Config.Flags. A Roblox Config with the same name (Creator Hub > your game > Configs,
	  type boolean) wins over it, on all servers, about a minute after you publish it there.
	* Roblox gives no answer? The values of Config.Flags are used, and we ask again.
	* It also tells the players when Roblox announces a restart of this server.

	* A game that is not published yet has no Configs: the values of Config.Flags are used, nothing is asked.

	Try it in Studio once the game is published, in the command bar on the server:
		game:GetService("ConfigService"):SetTestingValue("Trading", true)
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local TRIES = 3

local FlagService = {
	Name = "FlagService",
	Priority = 98,
	Changed = Instance.new("BindableEvent"),
}

local normal = Config.Flags :: any
local now: { [string]: boolean } = table.clone(normal)

function FlagService.Get(_self: typeof(FlagService), name: string): boolean
	local on = now[name]
	if on == nil then
		error(`[Flags] '{name}' is not in Config.Flags`, 2)
	end
	return on
end

local function read(snapshot: any)
	for name, usual in normal do
		local ok, live = pcall(snapshot.GetValue, snapshot, name)
		local on = usual
		if ok and type(live) == "boolean" then
			on = live
		elseif ok and live ~= nil then
			warn(`[Flags] the Config '{name}' is a {type(live)}, it has to be a boolean`)
		end
		if now[name] ~= on then
			now[name] = on
			FlagService.Changed:Fire(name, on)
		end
	end
end

local function connect()
	if game.GameId == 0 then
		return -- not published: Roblox would let us wait half a minute for a "no"
	end
	-- GetService by name inside a pcall: a place without the service still runs.
	for try = 1, TRIES do
		local ok, snapshot = pcall(function(): any
			return (game :: any):GetService("ConfigService"):GetConfigAsync()
		end)
		if ok and snapshot then
			snapshot.UpdateAvailable:Connect(function()
				snapshot:Refresh()
				read(snapshot)
			end)
			read(snapshot)
			return
		end
		if try == TRIES then
			warn(`[Flags] no live values, using Config.Flags: {snapshot}`)
			return
		end
		task.wait(2 ^ try)
	end
end

function FlagService.Start(_self: typeof(FlagService))
	game.ServerRestartScheduled:Connect(function(restart: DateTime)
		local seconds = restart.UnixTimestamp - DateTime.now().UnixTimestamp
		for _, player in Players:GetPlayers() do
			Net.fire("Ui.Notify", player, "restart", math.max(1, math.ceil(seconds / 60)))
		end
	end)
	task.spawn(connect)
end

return FlagService
