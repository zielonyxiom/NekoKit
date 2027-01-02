--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Effects must know that area costs, not number. In base/:   lune run ../tests/effects.luau
local roblox = require("@lune/roblox") :: any
local Effects = require("../tools/studio/Effects") :: any
local function close(got: number, want: number, what: string)
	assert(math.abs(got - want) < 1e-3, `{what}: expected {want}, got {got}`)
end

local function emitter(name: string, rate: number, life: { number }, size: any, parent: any): any
	local e = roblox.Instance.new("ParticleEmitter")
	e.Name, e.Rate, e.Lifetime, e.Size = name, rate, roblox.NumberRange.new(life[1], life[2]), size
	e.Texture, e.LightEmission, e.Transparency = "rbxassetid://1", 0, roblox.NumberSequence.new(0)
	e.Parent = parent
	return e
end
local Seq, Key = roblox.NumberSequence, roblox.NumberSequenceKeypoint
close(Effects.square(Seq.new(3)), 9, "always 3")
close(Effects.square(Seq.new({ Key.new(0, 0), Key.new(1, 3) })), 3, "grows from 0 to 3")
-- slow way to the same number
local bumpy = Seq.new({ Key.new(0, 1), Key.new(0.3, 4), Key.new(1, 0) })
local sum = 0
for i = 0, 99999 do
	local t = (i + 0.5) / 1e5
	local v = if t < 0.3 then 1 + t / 0.3 * 3 else 4 * (1 - (t - 0.3) / 0.7)
	sum += v * v / 1e5
end
close(Effects.square(bumpy), sum, "three keys")

local old, new = roblox.Instance.new("Folder"), roblox.Instance.new("Folder")
emitter("Cloud", 10, { 1, 3 }, Seq.new(4), old) -- 20 alive, 16 each
emitter("Cloud", 9, { 1, 3 }, Seq.new(4), new)
emitter("Sparks", 60, { 0.5, 1.5 }, Seq.new(0.5), new) -- 60 alive, only 0.25 each
local area, alive = Effects.sum(old)
close(area, 320, "area")
close(alive, 20, "alive")
close((Effects.sum(new)), 288 + 15, "more particles, less area")
assert(Effects.compare(old, new):find("95%% of the old area"), Effects.compare(old, new))
assert(Effects.compare(roblox.Instance.new("Folder"), new):find("nothing before"), "no division by 0")
assert(not Effects.report(old):find("!"), "nothing is wrong with a normal one")
assert(Effects.list(new)[1].name:find("Cloud"), "dearest first")

local bad = emitter("Empty", 1, { 1, 1 }, Seq.new(1), new)
bad.Texture = ""
local ghost = emitter("Ghost", 1, { 1, 1 }, Seq.new(1), new)
ghost.Transparency, ghost.LightEmission = Seq.new(1), 1
local text = Effects.report(new)
for _, piece in { "4 emitters", "no Texture", "fully clear", "bright sky" } do
	assert(text:find(piece), `{piece} is missing in:\n{text}`)
end
print("effects: area, comparing and warnings are fine")
