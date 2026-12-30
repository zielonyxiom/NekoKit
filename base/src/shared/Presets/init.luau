--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
  ┌─ ✦ ───────────────────────────────┐
  │  Presets                          │
  │  lighting · gradients · palettes  │
  │  · materials, applied in one call │
  └───────────────────────────────────┘
	Presets.applyLighting("GoldenHour")              -- Edit (builders) or server at runtime
	Presets.gradient("Legendary") -> UIGradient      -- parent it to a Frame/TextLabel/UIStroke
	Presets.shine(gradient, 1.6) -> stop()            -- animated sweep for shiny rarities
	Presets.applyMaterial(part, "Glass")
	Presets.color("Candy", 3) -> Color3               -- palette slot 1..5
	Presets.rarityColor("Epic") -> Color3             -- the gradient's last stop, for text/strokes
Data modules (Palettes, Gradients, Lighting, Materials) are pure and tested by tests/run.luau.
]]
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local RunService = game:GetService("RunService")

local hex = require(script.Hex)
local Palettes = require(script.Palettes)
local Gradients = require(script.Gradients)
local Rigs = require(script.Lighting)
local Materials = require(script.Materials)

local TAG = "GamekitPreset"

local Presets = {
	Palettes = Palettes,
	Gradients = Gradients,
	Lighting = Rigs,
	Materials = Materials,
}

local function toColor(s: string): Color3
	local r, g, b = hex(s)
	return Color3.fromRGB(r, g, b)
end
Presets.toColor = toColor

local function setProps(instance: Instance, props: { [string]: any })
	for key, value in props do
		local v = if type(value) == "string" and string.sub(value, 1, 1) == "#" then toColor(value) else value
		local target: any = instance
		local ok, err = pcall(function()
			target[key] = v
		end)
		if not ok then
			warn(`[Presets] {instance.ClassName}.{key}: {err}`)
		end
	end
end

-- Find or create the effect instance this module owns (tagged), so re-applying never stacks effects.
local function owned(className: string, parent: Instance): Instance
	for _, child in parent:GetChildren() do
		if child.ClassName == className and child:HasTag(TAG) then
			return child
		end
	end
	local inst = Instance.new(className)
	inst.Name = `Gamekit{className}`
	inst:AddTag(TAG)
	inst.Parent = parent
	return inst
end

function Presets.applyLighting(name: string)
	local rig = Rigs[name]
	assert(rig, `[Presets] unknown lighting rig '{name}'`)
	local style = rig.lighting.LightingStyle
	if style and RunService:IsRunning() then
		-- only Studio may write it, a running game gets an error
		if Lighting.LightingStyle.Name ~= style then
			warn(`[Presets] '{name}' wants LightingStyle {style}. Set it in Studio, a running game can't change it`)
		end
		local rest = table.clone(rig.lighting)
		rest.LightingStyle = nil
		setProps(Lighting, rest)
	else
		setProps(Lighting, rig.lighting)
	end
	if not Lighting:FindFirstChildWhichIsA("Sky") then
		owned("Sky", Lighting) -- without a Sky, Roblox doesn't draw the Atmosphere
	end
	local sections: { [string]: string } = {
		atmosphere = "Atmosphere",
		bloom = "BloomEffect",
		color = "ColorCorrectionEffect",
		sunRays = "SunRaysEffect",
		dof = "DepthOfFieldEffect",
	}
	for key, className in sections do
		local props = (rig :: any)[key]
		if props then
			local inst = owned(className, Lighting)
			setProps(inst, props)
			if inst:IsA("PostEffect") then
				inst.Enabled = true
			end
		else
			-- Rig doesn't use this effect: disable ours (never touch effects we did not create).
			for _, child in Lighting:GetChildren() do
				if child.ClassName == className and child:HasTag(TAG) and child:IsA("PostEffect") then
					child.Enabled = false
				end
			end
		end
	end
end

function Presets.gradient(name: string, rotation: number?): UIGradient
	local preset = Gradients[name]
	assert(preset, `[Presets] unknown gradient '{name}'`)
	local keys: { ColorSequenceKeypoint } = {}
	for i, stop in preset.stops do
		keys[i] = ColorSequenceKeypoint.new(stop[1] :: number, toColor(stop[2] :: string))
	end
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(keys)
	gradient.Rotation = rotation or preset.rotation
	return gradient
end

-- Animated sweep for shiny rarities. Returns a stop function. Client only.
function Presets.shine(gradient: UIGradient, period: number?): () -> ()
	local seconds = period or 1.6
	local t = 0
	local connection = RunService.RenderStepped:Connect(function(dt)
		t = (t + dt / seconds) % 1
		gradient.Offset = Vector2.new(t * 2 - 1, 0)
	end)
	return function()
		connection:Disconnect()
	end
end

local warnedVariants: { [string]: boolean } = {}

function Presets.applyMaterial(part: BasePart, name: string)
	local recipe = Materials[name]
	assert(recipe, `[Presets] unknown material '{name}'`)
	part.Material = (Enum.Material :: any)[recipe.material]
	part.Color = toColor(recipe.color)
	part.Reflectance = recipe.reflectance or 0
	part.Transparency = recipe.transparency or 0
	part.CastShadow = if recipe.castShadow == nil then true else recipe.castShadow
	local variant = recipe.variant
	if variant then
		if MaterialService:FindFirstChild(variant, true) then
			part.MaterialVariant = variant
		elseif not warnedVariants[variant] then
			warnedVariants[variant] = true
			warn(`[Presets] MaterialVariant '{variant}' not in MaterialService; using base material`)
		end
	end
end

function Presets.color(palette: string, slot: number): Color3
	local p = Palettes[palette]
	assert(p, `[Presets] unknown palette '{palette}'`)
	local value = p.hex[slot]
	assert(value, `[Presets] palette '{palette}' has no slot {slot}`)
	return toColor(value)
end

function Presets.rarityColor(rarity: string): Color3
	local preset = Gradients[rarity]
	assert(preset, `[Presets] unknown rarity '{rarity}'`)
	return toColor(preset.stops[#preset.stops][2] :: string)
end

return table.freeze(Presets)
