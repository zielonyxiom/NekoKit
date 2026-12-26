--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	UIController: mounts every Vide screen once and owns their lifetimes.
	Screens get controller handles, never Net or DataStore access of their own.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local UI = script.Parent.Parent:WaitForChild("UI")
local Hud = require(UI:WaitForChild("Hud"))
local Toasts = require(UI:WaitForChild("Toasts"))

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
	table.insert(unmounts, Vide.mount(Toasts, playerGui))
end

return UIController
