--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	DataController: the client's read-only view of its own profile (via Replica).

		DataController:Get() -> ProfileData?            -- nil until the replica arrives
		DataController:Watch(path, fn) -> disconnect     -- fn(value) now and on every change
	UI never keeps its own copy of server numbers. It watches this.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)
local ReplicaClient = require(ReplicatedStorage:WaitForChild("ReplicaClient"))

type ProfileData = Types.ProfileData

local DataController = {
	Name = "DataController",
	Priority = 100,
	Ready = Instance.new("BindableEvent"),
}

local replica: any = nil

local function read(path: { string }): any
	local node: any = replica and replica.Data
	for _, key in path do
		if type(node) ~= "table" then
			return nil
		end
		node = node[key]
	end
	return node
end

function DataController.Start(_self: typeof(DataController))
	ReplicaClient.OnNew("PlayerData", function(newReplica)
		replica = newReplica
		DataController.Ready:Fire()
	end)
	ReplicaClient.RequestData()
end

function DataController.Get(_self: typeof(DataController)): ProfileData?
	return if replica then replica.Data :: any else nil
end

function DataController.Watch(_self: typeof(DataController), path: { string }, fn: (value: any) -> ()): () -> ()
	local connections: { any } = {}
	local alive = true

	local function bind()
		fn(read(path))
		local connection = replica:OnChange(function(_action, changedPath: { any })
			-- Fire when the change is on, above or below our path.
			local n = math.min(#changedPath, #path)
			for i = 1, n do
				if changedPath[i] ~= path[i] then
					return
				end
			end
			fn(read(path))
		end)
		table.insert(connections, connection)
	end

	if replica then
		bind()
	else
		table.insert(
			connections,
			DataController.Ready.Event:Once(function()
				if alive then
					bind()
				end
			end)
		)
	end

	return function()
		alive = false
		for _, c in connections do
			c:Disconnect()
		end
		table.clear(connections)
	end
end

return DataController
