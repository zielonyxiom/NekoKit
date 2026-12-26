--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- World: the sign over a head. Name, level and style: World.tag(character.Head, "Player", 7, "Sky Blocker", "Rare")
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local World = {}

function World.tag(head: Instance, name: string, level: number, style: string, rare: string, clan: string?): any
	local old = head:FindFirstChild("NeonArenaTag")
	if old then
		old:Destroy()
	end
	local g = Kit.new("BillboardGui", {
		Name = "NeonArenaTag",
		Size = UDim2.fromScale(8, 1.9), -- in studs, so it gets smaller far away
		StudsOffset = Vector3.new(0, 2.4, 0),
		MaxDistance = 90,
		LightInfluence = 0,
	})
	-- everything is written in parts of the sign, a billboard has no fixed size
	local function put(t: any, y: number, high: number, thick: number)
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position, t.Size = UDim2.fromScale(0.5, y), UDim2.fromScale(1, high)
		t.TextScaled = true
		t.UIStroke.Thickness = thick
	end
	put(Kit.say(g, if clan and clan ~= "" then `[{clan}] {name}` else name, 0, 0, 40), 0.33, 0.56, 2)
	local color = "#" .. (Look.Rare :: any)[rare]
	local low = Kit.say(g, `Lvl {level} - <font color="{color}">{style}</font>`, 0, 0, 24)
	low.RichText = true
	put(low, 0.78, 0.34, 1.5)
	g.Parent = head
	return g
end

return World
