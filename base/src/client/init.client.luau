--!strict
--[[
   ┌──────────────────────────────┐
   │  client boot              │
   └──────────────────────────────┘
	The only LocalScript. Controllers live under Controllers/, Vide screens under UI/.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Loader"))

local booted = Loader.Boot("Client", { script:WaitForChild("Controllers") })
booted.Started.Event:Once(function()
	print(`[Client] booted {#booted.Order} controllers`)
end)
