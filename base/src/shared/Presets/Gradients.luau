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
  │  Gradients                        │
  │  UIGradient presets as hex stops  │
  └───────────────────────────────────┘
  Each stop is { t, "#RRGGBB" } with t in [0, 1], first t = 0, last t = 1.
  `rotation` is the suggested UIGradient.Rotation. `animate` = suggested Offset sweep for shiny items.
  Rarity gradients are the single source for rarity look across UI, nametags and beams.
]]
export type Stop = { number | string }
export type Gradient = { stops: { Stop }, rotation: number, animate: boolean? }

local function g(rotation: number, animate: boolean?, ...: Stop): Gradient
	return { stops = { ... }, rotation = rotation, animate = animate }
end

local Gradients: { [string]: Gradient } = {
	-- rarities (common → secret)
	Common = g(90, false, { 0, "#E9ECF2" }, { 1, "#B9BFCC" }),
	Uncommon = g(90, false, { 0, "#B6F5C0" }, { 1, "#3FBF6A" }),
	Rare = g(90, false, { 0, "#A8D8FF" }, { 1, "#2F7DF6" }),
	Epic = g(90, false, { 0, "#E3B8FF" }, { 1, "#8A3FFC" }),
	Legendary = g(90, true, { 0, "#FFF1A8" }, { 0.5, "#FFC23D" }, { 1, "#FF8A00" }),
	Mythic = g(45, true, { 0, "#FF7AA8" }, { 0.5, "#FF3D6E" }, { 1, "#B5179E" }),
	Secret = g(45, true, { 0, "#16161D" }, { 0.5, "#4B4B5E" }, { 1, "#16161D" }),
	Rainbow = g(
		0,
		true,
		{ 0, "#FF5E5E" },
		{ 0.2, "#FFB547" },
		{ 0.4, "#FFF25E" },
		{ 0.6, "#5EFF8A" },
		{ 0.8, "#5EB8FF" },
		{ 1, "#C77DFF" }
	),
	-- house style
	Sakura = g(90, false, { 0, "#FFF0F5" }, { 1, "#FFC2D4" }),
	Sky = g(90, false, { 0, "#F2F8FF" }, { 1, "#BDE0FE" }),
	Mist = g(90, false, { 0, "#FFFFFF" }, { 1, "#EEF0F7" }),
	Ink = g(90, false, { 0, "#2A2A35" }, { 1, "#16161D" }),
	-- elements and materials
	Gold = g(60, true, { 0, "#FFF4C2" }, { 0.45, "#F1C40F" }, { 0.55, "#FFE680" }, { 1, "#B8860B" }),
	Diamond = g(60, true, { 0, "#FFFFFF" }, { 0.5, "#B9F2FF" }, { 1, "#7FD8FF" }),
	Fire = g(90, false, { 0, "#FFE066" }, { 0.5, "#FF8C1A" }, { 1, "#E63946" }),
	Ice = g(90, false, { 0, "#FFFFFF" }, { 1, "#9AD8FF" }),
	Toxic = g(90, false, { 0, "#E8FF8A" }, { 1, "#3FBF00" }),
	Void = g(90, false, { 0, "#3D2C8D" }, { 1, "#0A0B14" }),
	Holo = g(30, true, { 0, "#FFD6F5" }, { 0.33, "#D6F0FF" }, { 0.66, "#E6FFD6" }, { 1, "#FFF3D6" }),
	Sunset = g(90, false, { 0, "#FFD29D" }, { 0.5, "#FF8FA3" }, { 1, "#7B5CFF" }),
	Ocean = g(90, false, { 0, "#B8FFF7" }, { 1, "#2EC4B6" }),
	Steel = g(90, false, { 0, "#F4F7FA" }, { 0.48, "#AEB8C4" }, { 0.52, "#E3E9EF" }, { 1, "#7C8896" }),
	Copper = g(60, false, { 0, "#FFD9B8" }, { 0.45, "#C87941" }, { 0.55, "#F0AE7C" }, { 1, "#7A3E1D" }),
	Parchment = g(90, false, { 0, "#FFFBF0" }, { 1, "#E3D2AE" }),
	Clay = g(90, false, { 0, "#EBAE95" }, { 1, "#C97A60" }),
	Moss = g(90, false, { 0, "#A9C36B" }, { 1, "#4F6B34" }),
	Blood = g(90, false, { 0, "#C2413B" }, { 1, "#4A0F16" }),
	Synth = g(0, false, { 0, "#FF2E93" }, { 0.5, "#A24DFF" }, { 1, "#2FD9FF" }),
	Dawn = g(90, false, { 0, "#8FB8E8" }, { 0.5, "#E8C3CF" }, { 1, "#FFD9A0" }),
	Dusk = g(90, false, { 0, "#1E2A55" }, { 0.55, "#7A4A86" }, { 1, "#F08A5D" }),
	-- buttons
	ButtonGood = g(90, false, { 0, "#8CF0B0" }, { 1, "#38C172" }),
	ButtonBuy = g(90, false, { 0, "#FFE08A" }, { 1, "#FFB703" }),
	ButtonDanger = g(90, false, { 0, "#FF9A9A" }, { 1, "#E63946" }),
	ButtonNeutral = g(90, false, { 0, "#FFFFFF" }, { 1, "#DADFEA" }),
}

return table.freeze(Gradients)
