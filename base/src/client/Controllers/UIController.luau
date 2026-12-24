--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	UIController: mounts every Vide screen once and owns their lifetimes.
	Screens get controller handles, never Net or DataStore access of their own.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Hud = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Hud"))

local UIController = {
	Name = "UIController",
	Modules = (nil :: any) :: { [string]: any },
}

local unmounts: { () -> () } = {}

function UIController.Start(self: typeof(UIController))
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	table.insert(
		unmounts,
		Vide.mount(function()
			return Hud({ Data = self.Modules.DataController })
		end, playerGui)
	)
end

return UIController
