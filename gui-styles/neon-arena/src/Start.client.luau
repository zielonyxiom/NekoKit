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

local Arena = script.Parent
local Live = require(Arena:WaitForChild("Live"))
local Screens = require(Arena:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
if gui:GetAttribute("NeonArena") then
	return -- the folder is in the place twice
end
gui:SetAttribute("NeonArena", true)

-- the screens live in a folder of their own, so they never mix with your other screens
local mine = StarterGui:FindFirstChild("NeonArena")
local folder: any = if mine then gui:WaitForChild("NeonArena") else Instance.new("Folder")
folder.Name = "NeonArena"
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
