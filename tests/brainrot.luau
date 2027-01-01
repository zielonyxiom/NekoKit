--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Tests of templates/brainrot with a pretend Lighting. In base/:   lune run ../tests/brainrot.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox") :: any
local task = require("@lune/task")
local folder = "../templates/brainrot/src/"

-- a world that only remembers what was written into it. Tweens arrive at once
local function thing(class: string): any
	local kids = {}
	return {
		ClassName = class,
		kids = kids,
		FindFirstChildOfClass = function(_, name: string)
			return kids[name]
		end,
	}
end
local lighting, terrain = thing("Lighting"), thing("Terrain")
local function load(name: string): any
	return luau.load(
		fs.readFile(folder .. name .. ".luau"),
		{
			debugName = name,
			environment = {
				game = {
					GetService = function(_, service: string): any
						if service == "Lighting" then
							return lighting
						end
						return {
							Create = function(_, on: any, _info: any, goal: any)
								return {
									Play = function()
										for k, v in goal do
											on[k] = v
										end
									end,
								}
							end,
						}
					end,
				},
				workspace = { Terrain = terrain },
				Color3 = roblox.Color3,
				Enum = roblox.Enum,
				TweenInfo = { new = function() end },
				task = task,
				Instance = {
					new = function(class: string): any
						return setmetatable({}, {
							__newindex = function(me, k, v)
								if k == "Parent" then
									v.kids[class] = me
								else
									rawset(me, k, v)
								end
							end,
						})
					end,
				},
			},
		} :: any
	)()
end

local Sky, Theme, Numbers = load("Sky"), load("Theme"), load("Numbers")
Sky.prepare()
assert(lighting.Brightness == 1.35 and lighting.kids.BloomEffect.Intensity == 0.15, "daylight")
for name, look in Sky.Looks do
	Sky.set(name, 0)
	assert(Sky.Shown == name and lighting.Ambient == look.Light.Ambient, name)
	assert(terrain.kids.Clouds.Cover == look.Clouds.Cover, name .. " clouds")
end
-- two changes at once, both with their own pictures: the last one stays
Sky.Looks.Day.Pictures = { Side = "d", Up = "d", Down = "d" }
Sky.Looks.Night.Pictures = { Side = "n", Up = "n", Down = "n", Moon = "m" }
Sky.Looks.Storm.Pictures = { Side = "s", Up = "s", Down = "s" }
Sky.set("Day", 0)
Sky.set("Night", 0.2)
task.wait(0.03)
Sky.set("Storm", 0.2)
task.wait(0.05)
Sky.set("Day", 0.2) -- back before the pictures changed
task.wait(0.3)
assert(Sky.Shown == "Day" and lighting.kids.Sky.SkyboxLf == "d", "old sky stayed")
assert(lighting.ExposureCompensation == 0 and lighting.Brightness == 1.35, "stayed dark")
Sky.set("Night", 0.1)
task.wait(0.2)
assert(lighting.kids.Sky.SkyboxBk == "m" and lighting.kids.SunRaysEffect.Enabled == false, "moon")
assert(not pcall(Sky.set, "Nowhere"), "unknown look")

local function colors(t: any): number
	local n = 0
	for key, v in t do
		if type(v) == "table" then
			n += colors(v)
		elseif key ~= "Mood" then
			assert(#v == 6 and tonumber(v, 16), `not a color: {v}`)
			n += 1
		end
	end
	return n
end
local n = colors(Theme)
assert(#Theme.Zones == Numbers.Zones, "one color per zone")
local weight = 0
for _, r in Numbers.Rarities do
	weight += r.Weight
	assert(Theme.Rarity[r.Name], r.Name)
end
assert(weight == 100, "weights")
-- a rarity that was added later stands last in the list and still sorts into the middle
local ranks: { [number]: boolean } = {}
for _, r in Numbers.Rarities do
	assert(type(r.Rank) == "number" and not ranks[r.Rank], `{r.Name}: an own Rank`)
	ranks[r.Rank] = true
end
table.insert(Numbers.Rarities, { Name = "Late", Rank = 35, Mult = 4, Weight = 9, Speed = 10 })
local late = #Numbers.Rarities
assert(Numbers.rarer(late, 3) and Numbers.rarer(4, late) and not Numbers.rarer(3, 3), "order by rank")
table.remove(Numbers.Rarities)
assert(Numbers.income(1, 1) == 1 and Numbers.income(2, 3, 1, 1) == 6 * 3 * 2 * 1.5, "income")
print(`brainrot template: looks, overlapping changes, {n} colors and numbers are fine`)
