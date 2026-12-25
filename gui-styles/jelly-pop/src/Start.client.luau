--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Start: builds every screen that is not in StarterGui already and brings them to life.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Pop = ReplicatedStorage:WaitForChild("JellyPop")
local Live = require(Pop:WaitForChild("Live"))
local Screens = require(Pop:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
for _, name in Screens.Order do
	local screen = Screens[name]()
	local old = gui:FindFirstChild(screen.Name)
	if old then
		screen:Destroy()
	else
		screen.Parent = gui
	end
end
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
Live.start(gui)
