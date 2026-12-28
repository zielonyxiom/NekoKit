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
  │  Materials                        │
  │  named surface recipes            │
  └───────────────────────────────────┘
  A recipe = Enum.Material name + color + optional reflectance/transparency/variant.
  `variant` names a MaterialVariant that must exist in MaterialService (e.g. the stud kit's
  "2022 Small Stud"); if it is missing, applyMaterial falls back to the base material and warns once.
]]
export type Recipe = {
	material: string,
	color: string,
	reflectance: number?,
	transparency: number?,
	variant: string?,
	castShadow: boolean?,
}

local Materials: { [string]: Recipe } = {
	Stud = { material = "Plastic", color = "#E9ECF2", variant = "2022 Small Stud" },
	SmoothToy = { material = "SmoothPlastic", color = "#FFFFFF" },
	Glossy = { material = "SmoothPlastic", color = "#FFFFFF", reflectance = 0.15 },
	Glass = { material = "Glass", color = "#CFEFFF", transparency = 0.55, castShadow = false },
	Ice = { material = "Ice", color = "#BDE0FE", transparency = 0.15 },
	Crystal = { material = "Glass", color = "#C9A8FF", transparency = 0.3, reflectance = 0.2 },
	-- Neon pushes channels above about half to full: one of the three must stay at 0.2 or less, or it turns white
	NeonGlow = { material = "Neon", color = "#FF1F78", castShadow = false },
	Gold = { material = "Foil", color = "#F1C40F", reflectance = 0.1 },
	Chrome = { material = "Metal", color = "#D9DCE3", reflectance = 0.3 },
	DarkSteel = { material = "DiamondPlate", color = "#3A3F4A" },
	WarmWood = { material = "WoodPlanks", color = "#A8744F" },
	PaleWood = { material = "Wood", color = "#D9B88F" },
	Stone = { material = "Slate", color = "#8A8F9A" },
	Brick = { material = "Brick", color = "#B5564A" },
	Grass = { material = "Grass", color = "#7BC96F" },
	Sand = { material = "Sand", color = "#F4E3B5" },
	Snow = { material = "Snow", color = "#F5FAFF" },
	Lava = { material = "CrackedLava", color = "#E85D2A" },
	Fabric = { material = "Fabric", color = "#FFC2D4" },
	ForceField = { material = "ForceField", color = "#7AB2FF", castShadow = false },
}

return table.freeze(Materials)
