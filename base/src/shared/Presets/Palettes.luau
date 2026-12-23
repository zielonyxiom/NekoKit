--!strict
--[[
  ┌─ ✦ ───────────────────────────────┐
  │  Palettes                         │
  │  5-color game palettes, as hex    │
  └───────────────────────────────────┘
  Order is always: dominant, secondary, accent, dark, light. Pure data (testable without Roblox).
  Pick the closest one in the art-direction pass, then tune and write the result in docs/DESIGN.md.
]]
export type Palette = { name: string, mood: string, hex: { string } }

local Palettes: { [string]: Palette } = {
	CleanWhite = {
		name = "Clean White",
		mood = "house style: calm, cute, airy",
		hex = { "#FAFAFC", "#EEF0F7", "#FF7AA8", "#16161D", "#FFFFFF" },
	},
	Candy = {
		name = "Candy",
		mood = "bright simulator, kids, rewards",
		hex = { "#FFD3E8", "#B8E8FF", "#FF4FA0", "#3B2A5C", "#FFF8FC" },
	},
	Meadow = {
		name = "Meadow",
		mood = "farming, cozy, growth",
		hex = { "#7BC96F", "#F4E3B5", "#FFB703", "#2F4B26", "#FCFFF5" },
	},
	Lagoon = {
		name = "Lagoon",
		mood = "fishing, tropical, open water",
		hex = { "#2EC4B6", "#FFE8A3", "#FF6B6B", "#0B3D4C", "#F2FFFD" },
	},
	Ember = {
		name = "Ember",
		mood = "forge, fire, combat",
		hex = { "#E85D2A", "#3A3335", "#FFC145", "#1A1416", "#FFF4E6" },
	},
	Frost = {
		name = "Frost",
		mood = "winter event, ice, crystal",
		hex = { "#BDE0FE", "#FFFFFF", "#7B61FF", "#1E2A44", "#F5FAFF" },
	},
	Midnight = {
		name = "Midnight",
		mood = "night, horror-lite, neon accents",
		hex = { "#1B1F3B", "#3D2C8D", "#00F5D4", "#0A0B14", "#E6E8FF" },
	},
	Sakura = {
		name = "Sakura",
		mood = "anime, spring, soft",
		hex = { "#FFC2D4", "#FFF0F5", "#FF5D8F", "#4A3040", "#FFFFFF" },
	},
	Desert = {
		name = "Desert",
		mood = "western, adventure, heat",
		hex = { "#E9C46A", "#F4A261", "#E76F51", "#3D2B1F", "#FFF8EC" },
	},
	Toxic = {
		name = "Toxic",
		mood = "lab, zombies, slime",
		hex = { "#8BE300", "#2D3A3A", "#F72585", "#121816", "#F2FFE6" },
	},
	Royal = {
		name = "Royal",
		mood = "premium, legendary, rich",
		hex = { "#5B2A86", "#F1C40F", "#FF7AA8", "#1C0F2B", "#FFF9E6" },
	},
	Mask = {
		name = "Mask",
		mood = "monochrome, anonymous",
		hex = { "#16161D", "#2A2A35", "#FF7AA8", "#0B0B0F", "#FAFAFC" },
	},
}

return table.freeze(Palettes)
