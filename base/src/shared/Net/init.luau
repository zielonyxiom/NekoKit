--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Net: one RemoteEvent (+ one UnreliableRemoteEvent) for the whole game, multiplexed by channel index.

	Why not a folder of RemoteEvents? Every remote is an entry point for exploiters. Here every
	ToServer call passes through one gate that does: known channel -> rate limit -> Guard -> handler,
	and counts strikes for invalid traffic. Handlers can never be reached with unchecked arguments.

	Server:
		Net.handle("Shop.Prompt", function(player, productKey) ... end)
		Net.fire("Ui.Notify", player, "coins_earned", 50)
		Net.fireAll("Fx.Burst", position)
	Client:
		Net.send("Shop.Prompt", "Gems_Small")
		Net.listen("Ui.Notify", function(key, amount) ... end)
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Channels = require(script.Channels)
local RateLimiter = require(script.Parent.Util.RateLimiter)
local GameConfig = require(script.Parent.Config.Game)

local IS_SERVER = RunService:IsServer()
local FOLDER_NAME = "_Net"

-- Deterministic channel numbering: both sides sort the same names.
local names: { string } = {}
for name in Channels do
	table.insert(names, name)
end
table.sort(names)
local indexOf: { [string]: number } = {}
for i, name in names do
	indexOf[name] = i
end

local reliable: RemoteEvent
local unreliable: UnreliableRemoteEvent

if IS_SERVER then
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	reliable = Instance.new("RemoteEvent")
	reliable.Name = "Reliable"
	reliable.Parent = folder
	unreliable = Instance.new("UnreliableRemoteEvent")
	unreliable.Name = "Unreliable"
	unreliable.Parent = folder
	folder.Parent = ReplicatedStorage
else
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	reliable = folder:WaitForChild("Reliable") :: RemoteEvent
	unreliable = folder:WaitForChild("Unreliable") :: UnreliableRemoteEvent
end

local Net = {}

local function channelOf(name: string): (Channels.Channel, number)
	local channel = Channels[name]
	local index = indexOf[name]
	if not channel or not index then
		error(`[Net] unknown channel '{name}'`, 3)
	end
	return channel, index
end

local function remoteFor(channel: Channels.Channel): RemoteEvent | UnreliableRemoteEvent
	return if channel.Unreliable then unreliable else reliable
end

if IS_SERVER then
	type Handler = (player: Player, ...any) -> ()
	local handlers: { [number]: Handler } = {}
	local limiters: { [number]: RateLimiter.RateLimiter } = {}
	local strikes: { [Player]: number } = {}

	for i, name in names do
		local channel = Channels[name]
		if channel.Direction == "ToServer" then
			assert(channel.Args, `[Net] ToServer channel '{name}' must declare Args`)
			limiters[i] = RateLimiter.new(
				channel.Burst or GameConfig.Net.DefaultBurst,
				channel.PerSecond or GameConfig.Net.DefaultPerSecond
			)
		end
	end

	local function strike(player: Player, why: string)
		local count = (strikes[player] or 0) + 1
		strikes[player] = count
		if count == 1 or count % 10 == 0 then
			warn(`[Net] {player.Name} ({player.UserId}) invalid packet #{count}: {why}`)
		end
		if count >= GameConfig.Net.KickAfterInvalid then
			player:Kick("Connection error. Please rejoin.")
		end
	end

	local function onEvent(player: Player, index: unknown, ...: unknown)
		if type(index) ~= "number" then
			strike(player, "non-number channel")
			return
		end
		local name = names[index :: number]
		local channel = name and Channels[name]
		if not channel or channel.Direction ~= "ToServer" then
			strike(player, "bad channel")
			return
		end
		local i = index :: number
		if not limiters[i]:take(player) then
			return -- Over the rate: drop quietly. Spam is not proof of cheating (lag bursts).
		end
		local count = select("#", ...)
		local args = { ... }
		local ok, why = (channel.Args :: any)(args, count)
		if not ok then
			strike(player, `{name}: {why}`)
			return
		end
		local handler = handlers[i]
		if handler then
			handler(player, table.unpack(args, 1, count))
		end
	end

	reliable.OnServerEvent:Connect(onEvent)
	unreliable.OnServerEvent:Connect(onEvent)

	Players.PlayerRemoving:Connect(function(player)
		strikes[player] = nil
		for _, limiter in limiters do
			limiter:forget(player)
		end
	end)

	function Net.handle(name: string, handler: Handler)
		local channel, index = channelOf(name)
		assert(channel.Direction == "ToServer", `[Net] '{name}' is not a ToServer channel`)
		assert(handlers[index] == nil, `[Net] '{name}' already has a handler`)
		handlers[index] = handler
	end

	function Net.fire(name: string, player: Player, ...: any)
		local channel, index = channelOf(name)
		assert(channel.Direction == "ToClient", `[Net] '{name}' is not a ToClient channel`)
		local remote: any = remoteFor(channel)
		remote:FireClient(player, index, ...)
	end

	function Net.fireAll(name: string, ...: any)
		local channel, index = channelOf(name)
		assert(channel.Direction == "ToClient", `[Net] '{name}' is not a ToClient channel`)
		local remote: any = remoteFor(channel)
		remote:FireAllClients(index, ...)
	end
else
	type Listener = (...any) -> ()
	local listeners: { [number]: { Listener } } = {}

	local function onEvent(index: number, ...: any)
		local list = listeners[index]
		if list then
			for _, listener in list do
				task.spawn(listener, ...)
			end
		end
	end

	reliable.OnClientEvent:Connect(onEvent)
	unreliable.OnClientEvent:Connect(onEvent)

	function Net.send(name: string, ...: any)
		local channel, index = channelOf(name)
		assert(channel.Direction == "ToServer", `[Net] '{name}' is not a ToServer channel`)
		local remote: any = remoteFor(channel)
		remote:FireServer(index, ...)
	end

	function Net.listen(name: string, listener: Listener): () -> ()
		local channel, index = channelOf(name)
		assert(channel.Direction == "ToClient", `[Net] '{name}' is not a ToClient channel`)
		local list = listeners[index] or {}
		listeners[index] = list
		table.insert(list, listener)
		return function()
			local at = table.find(list, listener)
			if at then
				table.remove(list, at)
			end
		end
	end
end

return Net
