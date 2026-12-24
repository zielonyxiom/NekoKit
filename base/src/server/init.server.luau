--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
   ┌──────────────────────────────┐
   │  server boot              │
   └──────────────────────────────┘
	The only Script on the server. Everything else is a ModuleScript under Services/.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Loader"))

local booted = Loader.Boot("Server", { script:WaitForChild("Services") })
booted.Started.Event:Once(function()
	print(`[Server] booted {#booted.Order} services`)
end)
