--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	DataService: the only module that loads, saves and replicates player data.

	* One ProfileStore session per player (session-locked: no dupes across servers).
	* Versioned migrations run before Reconcile, so renamed keys are carried over, not lost.
	* A Replica of the profile is subscribed to its owner only, so the client UI reads real state.
	* Other services write through `DataService:Set(player, path, value)` (saves + replicates at once)
	  or through a service that owns the key (EconomyService owns Currencies).

	Public API (all return without throwing):
		DataService:Get(player): ProfileData?             -- read-only view; nil until loaded
		DataService:Set(player, path, value): boolean
		DataService:WaitFor(player, timeout?): ProfileData?
		DataService:SaveAndWait(player, timeout?): boolean
		DataService:Saved(player): ProfileData?           -- what the DataStore has confirmed, for receipts
		DataService.Loaded: BindableEvent  (player)       -- fires once the profile and replica exist
		DataService:OnClosing(fn)                          -- last chance to write into the data before the final save
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Types = require(Shared.Types)

local ProfileStore = require(ServerScriptService.Vendor.ProfileStore)
local ReplicaServer = require(ServerScriptService.ReplicaServer)

type ProfileData = Types.ProfileData
type Profile = ProfileStore.Profile<ProfileData>

-- MIGRATIONS[n] upgrades data saved at version n-1 to version n. Never edit a shipped migration.
local MIGRATIONS: { [number]: (data: { [string]: any }) -> () } = {
	-- [2] = function(data) data.Currencies.Gems = data.Currencies.Diamonds or 0; data.Currencies.Diamonds = nil end,
}

local DataService = {
	Name = "DataService",
	Priority = 100,
	Loaded = Instance.new("BindableEvent"),
}

local store: ProfileStore.ProfileStore<ProfileData>
local profiles: { [Player]: Profile } = {}
local replicas: { [Player]: ReplicaServer.Replica } = {}
local closing: { (Player, ProfileData) -> () } = {}
local replicaToken = ReplicaServer.Token("PlayerData")

local function migrate(data: { [string]: any })
	local target = Config.ProfileTemplate.Version
	local current = data.Version or 1
	while current < target do
		current += 1
		local step = MIGRATIONS[current]
		if step then
			step(data)
		end
		data.Version = current
	end
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(
		`Player_{player.UserId}`,
		{
			Cancel = function()
				return player.Parent ~= Players
			end,
		} :: any
	)

	if profile == nil then
		-- Another server holds the lock or DataStores are down. Never let the player play unsaved.
		player:Kick("Your data could not be loaded. Please rejoin in a moment.")
		return
	end

	profile:AddUserId(player.UserId) -- GDPR erasure requests find the key by user id.
	migrate(profile.Data :: any)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		local replica = replicas[player]
		replicas[player] = nil
		if replica then
			replica:Destroy()
		end
		if player.Parent == Players then
			player:Kick("Your session ended in another server. Please rejoin.")
		end
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	local data = profile.Data
	data.Stats.Joins += 1
	if data.Stats.FirstJoin == 0 then
		data.Stats.FirstJoin = os.time()
	end

	profiles[player] = profile
	local replica =
		ReplicaServer.New({ Token = replicaToken :: any, Tags = { UserId = player.UserId }, Data = data :: any })
	replicas[player] = replica
	-- Replica only accepts Subscribe once the client's ReplicaClient has asked for data. Subscribing
	-- earlier is dropped with a warning and the client never gets its profile (a join-order race).
	if ReplicaServer.ReadyPlayers[player] then
		replica:Subscribe(player)
	else
		local connection: any
		connection = ReplicaServer.NewReadyPlayer:Connect(function(ready: Player)
			if ready ~= player then
				return
			end
			connection:Disconnect()
			if replicas[player] == replica then
				replica:Subscribe(player)
			end
		end)
	end

	DataService.Loaded:Fire(player)
end

function DataService.Init(_self: typeof(DataService))
	local base = ProfileStore.New(Config.Game.DataStoreName, Config.ProfileTemplate :: any)
	-- Studio never touches live data unless someone flips this on purpose.
	store = if RunService:IsStudio() then base.Mock :: any else base
end

function DataService.Start(_self: typeof(DataService))
	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			for _, fn in closing do
				local ok, err = pcall(fn, player, profile.Data)
				if not ok then
					warn(`[DataService] closing hook failed: {err}`)
				end
			end
			profile:EndSession()
		end
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

-- fn runs when the player leaves, before the final save. It must not yield.
function DataService.OnClosing(_self: typeof(DataService), fn: (Player, ProfileData) -> ())
	table.insert(closing, fn)
end

function DataService.Get(_self: typeof(DataService), player: Player): ProfileData?
	local profile = profiles[player]
	return if profile then profile.Data else nil
end

function DataService.WaitFor(self: typeof(DataService), player: Player, timeout: number?): ProfileData?
	local deadline = os.clock() + (timeout or 30)
	while player.Parent == Players and os.clock() < deadline do
		local data = self:Get(player)
		if data then
			return data
		end
		task.wait(0.1)
	end
	return nil
end

-- Write a value at `path` and replicate it to the owner. Path keys must already exist in the template.
function DataService.Set(_self: typeof(DataService), player: Player, path: { string }, value: any): boolean
	local replica = replicas[player]
	if not replica then
		return false
	end
	replica:Set(path, value) -- Replica writes into profile.Data (same table), so it is saved too.
	return true
end

-- The data as it was in the last save that the DataStore confirmed. Read only.
function DataService.Saved(_self: typeof(DataService), player: Player): ProfileData?
	local profile = profiles[player]
	return if profile then profile.LastSavedData :: any else nil
end

-- Force a save and wait for it (used by ReceiptService before telling Roblox a purchase is granted).
function DataService.SaveAndWait(_self: typeof(DataService), player: Player, timeout: number?): boolean
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return false
	end
	local saved = false
	local connection = profile.OnAfterSave:Connect(function()
		saved = true
	end)
	profile:Save()
	local deadline = os.clock() + (timeout or 15)
	while not saved and os.clock() < deadline and profile:IsActive() do
		task.wait(0.1)
	end
	connection:Disconnect()
	return saved
end

return DataService
