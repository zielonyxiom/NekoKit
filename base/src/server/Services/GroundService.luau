--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	GroundService: a floor, a spawn and daylight, only while your game has none of its own.

	A fresh game without a world lets every player fall, die and start over. This one stands in until you
	place a SpawnLocation of your own, then it does nothing. Same for the light: once Lighting has
	an Atmosphere or a Sky, it stays as you made it. Delete this file when your world is ready.
]]
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Presets = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Presets"))

local GroundService = { Name = "GroundService", Priority = 200 }

local function place(part: BasePart, name: string, size: Vector3, at: Vector3, color: Color3)
	part.Name = name
	part.Size = size
	part.Position = at
	part.Color = color
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.Parent = workspace
end

function GroundService.Init(_self: typeof(GroundService))
	if not Lighting:FindFirstChildWhichIsA("Atmosphere") and not Lighting:FindFirstChildWhichIsA("Sky") then
		-- a place built from files starts with the flat, retro colors. The style itself stands in default.project.json:
		-- a running game may not write it
		local grading = Lighting:FindFirstChildWhichIsA("ColorGradingEffect") or Instance.new("ColorGradingEffect")
		grading.TonemapperPreset = Enum.TonemapperPreset.Default
		grading.Parent = Lighting
		Presets.applyLighting("BrightSim")
	end
	if workspace:FindFirstChildWhichIsA("SpawnLocation", true) then
		return
	end
	local grass = Instance.new("Part")
	grass.Material = Enum.Material.Grass
	place(grass, "StarterGround", Vector3.new(512, 8, 512), Vector3.new(0, -4, 0), Color3.fromRGB(118, 176, 92))
	local spawnPlace = Instance.new("SpawnLocation")
	spawnPlace.Neutral = true
	spawnPlace.Material = Enum.Material.SmoothPlastic
	place(spawnPlace, "StarterSpawn", Vector3.new(12, 1, 12), Vector3.new(0, 0.5, 0), Color3.fromRGB(112, 112, 112))
	print("[Ground] no SpawnLocation found, made a floor for now")
end

return GroundService
