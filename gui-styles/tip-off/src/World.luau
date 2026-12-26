--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- World: the sign over the head of a player, with level, OVR and what he plays on. Call it from a script that runs
-- for every player: World.tag(character.Head, "PLAYER7", "@player7", 7, 72, "Monitor")
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)

local World = {}

-- device: Monitor, Phone or Pad
function World.tag(head: Instance, name: string, handle: string, level: number, ovr: number, device: string): any
	local old = head:FindFirstChild("TipOffTag")
	if old then
		old:Destroy()
	end
	local g = Kit.new("BillboardGui", {
		Name = "TipOffTag",
		Size = UDim2.fromScale(7, 3.6), -- in studs, so it gets smaller far away
		StudsOffset = Vector3.new(0, 3, 0),
		MaxDistance = 70,
		LightInfluence = 0,
	})
	local room = Kit.box(g, { 0, 0, 0, 0 }, { Name = "Room", Size = UDim2.fromScale(1, 1) })
	-- everything is written in parts of the sign, a billboard has no fixed size
	local function put(i: any, x: number, y: number, wide: number, high: number)
		i.AnchorPoint = Vector2.new(0.5, 0.5)
		i.Position, i.Size = UDim2.fromScale(x, y), UDim2.fromScale(wide, high)
		if i:IsA("TextLabel") then
			i.TextScaled = true
			i.UIStroke.Thickness = 2
		end
	end
	local gold = Color3.fromHex(Look.Text.Gold)
	local star = Kit.picture(room, "Star", { 0, 0, 0, 0 }, { ImageColor3 = gold, ScaleType = Enum.ScaleType.Fit })
	put(star, 0.24, 0.2, 0.25, 0.42)
	put(Kit.say(room, tostring(level), 0, 0, 30), 0.24, 0.23, 0.16, 0.24)
	local laurel = Kit.picture(room, "Laurel", { 0, 0, 0, 0 }, { ImageColor3 = gold, ScaleType = Enum.ScaleType.Fit })
	put(laurel, 0.5, 0.2, 0.28, 0.44)
	put(Kit.say(room, tostring(ovr), 0, 0, 30), 0.5, 0.18, 0.16, 0.26)
	put(Kit.picture(room, device, { 0, 0, 0, 0 }, { ScaleType = Enum.ScaleType.Fit }), 0.76, 0.2, 0.22, 0.38)
	put(Kit.say(room, name, 0, 0, 40), 0.5, 0.58, 1, 0.34)
	put(Kit.say(room, handle, 0, 0, 24, Look.Text.Dim, nil, nil, true), 0.5, 0.84, 1, 0.2)
	g.Parent = head
	return g
end

return World
