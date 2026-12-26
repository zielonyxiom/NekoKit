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

local Tip = script.Parent
local Live = require(Tip:WaitForChild("Live"))
local Screens = require(Tip:WaitForChild("Screens")) :: any

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
if gui:GetAttribute("TipOff") then
	return -- the preset is in the place twice
end
gui:SetAttribute("TipOff", true)

-- the screens live in a holder of their own, so they never mix with your other screens
local mine = StarterGui:FindFirstChild("TipOff")
-- All screens sit in one ScreenGui. In a Folder they would be gone after the first respawn: Roblox keeps
-- only what sits directly in PlayerGui and has ResetOnSpawn off.
local holder: any = if mine then gui:WaitForChild("TipOff") else Instance.new("ScreenGui")
holder.Name = "TipOff"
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
