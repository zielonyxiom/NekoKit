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

local Harbor = script.Parent
local Live = require(Harbor:WaitForChild("Live"))
local World = require(Harbor:WaitForChild("World"))
local Screens = require(Harbor:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
if gui:GetAttribute("NightHarbor") then
	return -- the preset is in the place twice
end
gui:SetAttribute("NightHarbor", true)

-- the screens live in a holder of their own, so they never mix with your other screens
local mine = StarterGui:FindFirstChild("NightHarbor")
-- All screens sit in one ScreenGui. In a Folder they would be gone after the first respawn: Roblox keeps
-- only what sits directly in PlayerGui and has ResetOnSpawn off.
local holder: any = if mine then gui:WaitForChild("NightHarbor") else Instance.new("ScreenGui")
holder.Name = "NightHarbor"
if holder:IsA("ScreenGui") then -- a Folder in StarterGui comes from an older version, run Screens.edit() again
	holder.ResetOnSpawn = false
end
for _, name in Screens.Order do
	if mine and mine:FindFirstChild(name) then
		holder:WaitForChild(name)
	else
		Screens[name]().Parent = holder
	end
end
holder.Parent = gui
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
Live.start(holder)
World.start(holder)
