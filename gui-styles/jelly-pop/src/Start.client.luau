--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Start: builds every screen that is not in StarterGui already and brings them to life.
-- Put the whole folder into ReplicatedStorage. That is all.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

if script:IsDescendantOf(StarterPlayer) or script:IsDescendantOf(StarterGui) then
	return -- here lies the original, its copy in the player does the work
end

local Pop = script.Parent
local Live = require(Pop:WaitForChild("Live"))
local World = require(Pop:WaitForChild("World"))
local Screens = require(Pop:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
if gui:GetAttribute("JellyPop") then
	return -- the folder is in the place twice
end
gui:SetAttribute("JellyPop", true)
for _, name in Screens.Order do
	local screen = Screens[name]()
	if StarterGui:FindFirstChild(screen.Name) then
		gui:WaitForChild(screen.Name)
		screen:Destroy()
	else
		screen.Parent = gui
	end
end
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
Live.start(gui)
World.start(gui)
