--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Sky: the light of a bright collecting game, seven looks from day to tornado.
-- Put it in ReplicatedStorage. On the client:   local Sky = require(ReplicatedStorage.Sky)   Sky.prepare()   Sky.set("Night", 6)
-- The values come from a finished game. They were set beside measured reference pictures, with bright painted textures.
-- By hand in Studio, a running game can't write them: Lighting.LightingStyle = Soft, PrioritizeLightingQuality = on.
local Lighting = game:GetService("Lighting")
local Tween = game:GetService("TweenService")
local rgb = Color3.fromRGB

export type Pictures = { Side: string, Up: string, Down: string, Moon: string? }
export type Look = {
	Light: { [string]: any },
	Clouds: { [string]: any },
	Glow: number, -- bloom
	Rays: boolean, -- sun rays, only by day and in good weather
	Lamps: number, -- brightness for your lanterns, read Sky.Shown and use it
	Water: { Color: Color3, Much: number }?, -- how far your water turns to this color
	Pictures: Pictures?, -- your own sky pictures. Leave it out and the sky stays as it is. Looks with the same sky share one table
}

local Sky = {}
Sky.Shown = "Day" -- what really hangs there now, not what was asked for last
local turn = 0

-- the light of a part of the day: color of the shade, strength of the sun, a tint on top, far color
local function light(shade: Color3, sun: number, top: Color3, far: Color3): { [string]: any }
	return { Ambient = shade, OutdoorAmbient = shade, Brightness = sun, ColorShift_Top = top, FogColor = far }
end
local function clouds(cover: number, density: number, color: Color3): { [string]: any }
	return { Cover = cover, Density = density, Color = color }
end

Sky.Looks = {
	-- bright shade (232) and a weak sun: no black sides on cliffs and creatures. This one does most of the work
	Day = {
		Light = light(rgb(232, 232, 236), 1.35, rgb(0, 0, 0), rgb(118, 190, 240)),
		Clouds = clouds(0.56, 0.75, rgb(255, 250, 246)),
		Glow = 0.15,
		Rays = true,
		Lamps = 0,
	},
	Golden = {
		Light = light(rgb(255, 214, 158), 1.6, rgb(70, 40, 0), rgb(150, 200, 225)),
		Clouds = clouds(0.56, 0.75, rgb(255, 214, 140)),
		Glow = 0.3,
		Rays = true,
		Lamps = 0,
	},
	-- blue, never black: the creatures must stay readable
	Night = {
		Light = light(rgb(92, 104, 148), 0.55, rgb(30, 60, 120), rgb(72, 52, 125)),
		Clouds = clouds(0.5, 0.5, rgb(150, 84, 150)),
		Glow = 0.45,
		Rays = false,
		Lamps = 1.6,
	},
	BloodMoon = {
		Light = light(rgb(150, 78, 92), 0.6, rgb(120, 20, 24), rgb(170, 40, 50)),
		Clouds = clouds(0.5, 0.5, rgb(120, 22, 34)),
		Glow = 0.5,
		Rays = false,
		Lamps = 1.6,
		Water = { Color = rgb(142, 16, 38), Much = 0.62 },
	},
	Blizzard = {
		Light = light(rgb(206, 220, 240), 0.95, rgb(0, 6, 16), rgb(214, 228, 242)),
		Clouds = clouds(0.42, 0.35, rgb(232, 240, 250)),
		Glow = 0.2,
		Rays = false,
		Lamps = 0.8,
		Water = { Color = rgb(150, 205, 232), Much = 0.45 },
	},
	Storm = {
		Light = light(rgb(140, 150, 186), 0.7, rgb(0, 8, 24), rgb(112, 130, 160)),
		Clouds = clouds(0.78, 0.8, rgb(96, 108, 140)),
		Glow = 0.3,
		Rays = false,
		Lamps = 1.4,
		Water = { Color = rgb(40, 84, 132), Much = 0.5 },
	},
	Tornado = {
		Light = light(rgb(196, 204, 176), 0.95, rgb(24, 20, 0), rgb(190, 192, 148)),
		Clouds = clouds(0.55, 0.6, rgb(142, 154, 136)),
		Glow = 0.2,
		Rays = false,
		Lamps = 0.8,
		Water = { Color = rgb(74, 146, 136), Much = 0.5 },
	},
} :: { [string]: Look }

local function effect(class: string): any
	local found = Lighting:FindFirstChildOfClass(class :: any) :: any
	if not found then
		found = Instance.new(class :: any)
		found.Parent = Lighting
	end
	return found
end
local function cloud(): any
	local found = workspace.Terrain:FindFirstChildOfClass("Clouds") :: any
	if not found then
		found = Instance.new("Clouds")
		found.Parent = workspace.Terrain
	end
	return found
end

-- what belongs to every look. Call it once
function Sky.prepare()
	local l = Lighting :: any
	l.GlobalShadows, l.ShadowSoftness = true, 0.12
	l.EnvironmentDiffuseScale, l.EnvironmentSpecularScale = 0, 0 -- paint and brass stay in their own color under a bright sky
	l.ClockTime, l.GeographicLatitude = 10.4, -18 -- always a morning sun. Late hours would paint sky pictures dark
	local bloom = effect("BloomEffect")
	bloom.Threshold, bloom.Size = 1.6, 22
	local rays = effect("SunRaysEffect")
	rays.Intensity, rays.Spread = 0.02, 0.6
	local color = effect("ColorCorrectionEffect")
	color.TintColor = Color3.new(1, 0.988, 0.961) -- a little warm. Contrast and saturation stay 0, the textures bring the color
	Sky.set("Day", 0)
end

local function hang(name: string)
	local look = Sky.Looks[name]
	local pictures = look.Pictures
	if pictures then
		local sky = effect("Sky")
		for _, side in { "Bk", "Ft", "Lf", "Rt" } do
			sky["Skybox" .. side] = pictures.Side
		end
		if pictures.Moon then -- the side with the moon painted in it
			sky.SkyboxBk = pictures.Moon
		end
		sky.SkyboxUp, sky.SkyboxDn = pictures.Up, pictures.Down
		sky.CelestialBodiesShown = false
	end
	effect("SunRaysEffect").Enabled = look.Rays
	Sky.Shown = name
end

-- Go to a look in so many seconds. A new call in the middle of a change is fine
function Sky.set(name: string, seconds: number?)
	local look = Sky.Looks[name]
	assert(look, `no look {name}`)
	turn += 1
	local mine, time = turn, seconds or 0
	local goal = table.clone(look.Light)
	goal.ExposureCompensation = 0
	local bloom, sheet = effect("BloomEffect"), cloud()
	if time <= 0 then
		-- a tween to the same value ends a change that still runs
		Tween:Create(Lighting, TweenInfo.new(0), goal):Play()
		Tween:Create(bloom, TweenInfo.new(0), { Intensity = look.Glow }):Play()
		Tween:Create(sheet, TweenInfo.new(0), look.Clouds):Play()
		hang(name)
		return
	end
	local slow = TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	Tween:Create(bloom, slow, { Intensity = look.Glow }):Play()
	Tween:Create(sheet, slow, look.Clouds):Play()
	if look.Pictures == Sky.Looks[Sky.Shown].Pictures then -- the same sky, only another light
		Tween:Create(Lighting, slow, goal):Play()
		hang(name)
		return
	end
	-- first half: it gets dark, so nobody sees the pictures change. Second half: the new light comes
	local dark = table.clone(look.Light)
	dark.ExposureCompensation = if look.Rays or Sky.Looks[Sky.Shown].Rays then -0.7 else -1.6
	dark.Brightness = look.Light.Brightness * 0.5
	Tween:Create(Lighting, TweenInfo.new(time / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.In), dark):Play()
	task.delay(time / 2, function()
		if mine ~= turn then
			return
		end
		hang(name)
		Tween:Create(Lighting, TweenInfo.new(time / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), goal):Play()
	end)
end

return Sky
