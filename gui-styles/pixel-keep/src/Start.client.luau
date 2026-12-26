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

local Keep = script.Parent
local Live = require(Keep:WaitForChild("Live"))
local Screens = require(Keep:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
if gui:GetAttribute("PixelKeep") then
	return -- the folder is in the place twice
end
gui:SetAttribute("PixelKeep", true)

-- the screens live in a folder of their own, so they never mix with your other screens
local mine = StarterGui:FindFirstChild("PixelKeep")
local folder: any = if mine then gui:WaitForChild("PixelKeep") else Instance.new("Folder")
folder.Name = "PixelKeep"
for _, name in Screens.Order do
	if mine and mine:FindFirstChild(name) then
		folder:WaitForChild(name)
	else
		Screens[name]().Parent = folder
	end
end
folder.Parent = gui
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
Live.start(folder)
