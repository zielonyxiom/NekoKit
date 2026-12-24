--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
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
	Bricks = {
		name = "Bricks",
		mood = "classic studs, toy box",
		hex = { "#4B974B", "#F5CD30", "#C4281C", "#1B2A35", "#F2F3F3" },
	},
	Concrete = {
		name = "Concrete",
		mood = "realistic city, serious",
		hex = { "#8A8F92", "#5E6A6E", "#D9822B", "#1F2426", "#E8E6E1" },
	},
	Clay = {
		name = "Clay",
		mood = "hand-made, warm, matte",
		hex = { "#D98E73", "#8FB3A5", "#F2C14E", "#4A3A36", "#FBF1E6" },
	},
	Dither = {
		name = "Dither",
		mood = "retro 32-bit, dirty, uneasy",
		hex = { "#4F5A3C", "#6B4A38", "#C9B458", "#17140F", "#C8C4A9" },
	},
	Storybook = {
		name = "Storybook",
		mood = "ink and paper, three washes",
		hex = { "#E8DCC2", "#7C9EA6", "#B5533C", "#2B2A33", "#FFFBF0" },
	},
	Synth = {
		name = "Synth",
		mood = "neon at night, rhythm, racing",
		hex = { "#12101F", "#2B1B4D", "#FF2E93", "#07060D", "#7DF9FF" },
	},
	Latte = {
		name = "Latte",
		mood = "cafe, cozy, low contrast",
		hex = { "#E6D3BA", "#B99B7C", "#7E9C76", "#4B3A30", "#FFF9F0" },
	},
	Clash = {
		name = "Clash",
		mood = "silly and wrong on purpose",
		hex = { "#C6F24E", "#FF7F50", "#7B2FF7", "#2A1A3A", "#FDFDEB" },
	},
}

return table.freeze(Palettes)
