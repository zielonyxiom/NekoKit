-- ~ nekokit ~
--            z  z
--    /\_/\  z _____
--   ( -.- )__/     \   @Zielonyziomek
--    \_________)_)__)  NekoKit
--                      github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- A small tea house to photograph the light presets with. Run it once in Edit, in an empty place. SceneShot gives the camera.
local old = workspace:FindFirstChild("NekoScene")
if old then
	old:Destroy()
end
local scene = Instance.new("Folder")
scene.Name = "NekoScene"
scene.Parent = workspace
local C = Color3.fromHex
local M = Enum.Material
local rand = Random.new(7)

local function part(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.CFrame, p.Color = true, size, at, color
	p.Material = material or M.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = scene
	return p
end
local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end
local function lamp(p: BasePart, color: Color3, range: number, bright: number)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, bright, true
	l.Parent = p
end

local wood, dark, cream, indigo, red = C("#8A5A36"), C("#3C2A20"), C("#F1E3C6"), C("#22406F"), C("#D8503F")
-- ground, pond, path
part(Vector3.new(400, 4, 400), at(0, -2, 0), C("#79B356"), M.Grass)
part(
	Vector3.new(0.6, 26, 26),
	at(-22, 0, 8) * CFrame.Angles(0, 0, math.rad(90)),
	C("#C9BE9E"),
	M.Sand,
	Enum.PartType.Cylinder
)
local water = part(
	Vector3.new(0.8, 22, 22),
	at(-22, 0, 8) * CFrame.Angles(0, 0, math.rad(90)),
	C("#4FB3D9"),
	M.Glass,
	Enum.PartType.Cylinder
)
water.Reflectance = 0.15
for i = 0, 9 do
	local stone = part(
		Vector3.new(0.5, rand:NextNumber(4.2, 5.4), rand:NextNumber(3.4, 4.2)),
		at(rand:NextNumber(-0.7, 0.7), 0.1, 8 + i * 4) * CFrame.Angles(0, rand:NextNumber(0, 3), math.rad(90)),
		C("#B9B4A6"),
		M.Slate,
		Enum.PartType.Cylinder
	)
	stone.CastShadow = false
end
-- house: base, posts, walls, two roofs
part(Vector3.new(28, 1.4, 20), at(0, 0.7, -8), dark, M.WoodPlanks)
part(Vector3.new(25, 0.3, 17), at(0, 1.5, -8), wood, M.WoodPlanks)
part(Vector3.new(22, 9, 0.6), at(0, 6, -15), cream)
for _, x in { -1, 1 } do
	part(Vector3.new(0.6, 9, 12), at(11 * x, 6, -9), cream)
	part(Vector3.new(6.5, 9, 0.6), at(7.8 * x, 6, -3), cream)
	part(Vector3.new(3.6, 3.6, 0.3), at(7.8 * x, 6.4, -2.7), C("#FFE3A1"), M.Neon)
	for _, off in { -0.6, 0.6 } do
		part(Vector3.new(0.18, 3.8, 0.24), at(7.8 * x + off, 6.4, -2.5), dark, M.Wood)
		part(Vector3.new(3.8, 0.18, 0.24), at(7.8 * x, 6.4 + off, -2.5), dark, M.Wood)
	end
	for _, z in { 0.8, -3, -15 } do
		part(Vector3.new(0.9, 10, 0.9), at(11.3 * x, 6, z), dark, M.Wood)
	end
end
part(Vector3.new(24, 0.9, 0.9), at(0, 10.6, 0.8), dark, M.Wood)
for _, x in { -1, 1 } do
	part(Vector3.new(17.5, 0.9, 22), at(7.6 * x, 13.4, -7) * CFrame.Angles(0, 0, math.rad(-24 * x)), indigo, M.Slate)
	part(Vector3.new(0.5, 0.7, 22.4), at(15.5 * x, 9.95, -7), dark, M.Wood)
end
part(Vector3.new(1.6, 1.2, 23), at(0, 17, -7), dark, M.Wood)
-- shop curtain and sign
for i = -1, 1 do
	part(Vector3.new(2.9, 3.2, 0.2), at(i * 3.05, 8.8, -2.6), indigo, M.Fabric)
	part(
		Vector3.new(0.12, 1, 1),
		at(i * 3.05, 8.8, -2.45) * CFrame.Angles(0, math.rad(90), 0),
		C("#F7F9FC"),
		M.Fabric,
		Enum.PartType.Cylinder
	)
end
part(Vector3.new(7, 5.8, 0.3), at(0, 4.3, -3.4), C("#5A3A25"), M.Wood)
-- lanterns
for _, x in { -9, 9 } do
	part(Vector3.new(0.12, 1.6, 0.12), at(x, 9.6, 1.4), dark)
	local ball = part(Vector3.new(2.2, 2.2, 2.2), at(x, 8, 1.4), C("#FF7A4D"), M.Neon, Enum.PartType.Ball)
	lamp(ball, C("#FFB066"), 22, 1.6)
end
-- bench with cups
part(Vector3.new(6, 0.5, 2.4), at(-6.5, 3.2, 3.2), red, M.Fabric)
for _, x in { -9, -4 } do
	part(Vector3.new(0.5, 3, 2), at(x, 1.6, 3.2), dark, M.Wood)
end
part(
	Vector3.new(0.7, 0.7, 0.7),
	at(-6.8, 3.8, 3.2) * CFrame.Angles(0, 0, math.rad(90)),
	C("#EFF4F7"),
	nil,
	Enum.PartType.Cylinder
)
-- cherry trees and pines
local function tree(x: number, z: number, size: number, pink: boolean)
	part(
		Vector3.new(7 * size, 1.5 * size, 1.5 * size),
		at(x, 3.4 * size, z) * CFrame.Angles(0, 0, math.rad(88)),
		C("#5B4031"),
		M.Wood,
		Enum.PartType.Cylinder
	)
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2
		local r = if i == 7 then 0 else 2.4 * size
		local s = rand:NextNumber(4.4, 5.8) * size
		local c = if pink
			then C("#FFB3CC"):Lerp(C("#FF8FB4"), rand:NextNumber())
			else C("#4E8F4A"):Lerp(C("#76B35A"), rand:NextNumber())
		part(
			Vector3.one * s,
			at(
				x + math.cos(a) * r,
				(if i == 7 then 9.6 else 7.6 + rand:NextNumber(-0.5, 0.7)) * size,
				z + math.sin(a) * r
			),
			c,
			M.Grass,
			Enum.PartType.Ball
		)
	end
end
tree(-19, -9, 1.15, true)
tree(20, -4, 1.3, true)
tree(27, 12, 0.9, false)
tree(-34, -14, 1.5, false)
tree(34, -22, 1.6, false)
tree(-12, -30, 1.5, false)
tree(14, -32, 1.7, true)
-- stones at the pond and hills far away
for i = 1, 11 do
	local a = i / 11 * math.pi * 2 + 0.3
	part(
		Vector3.new(rand:NextNumber(1.6, 3.2), rand:NextNumber(1, 2), rand:NextNumber(1.6, 3)),
		at(-22 + math.cos(a) * 12.4, 0.5, 8 + math.sin(a) * 12.4) * CFrame.Angles(0, rand:NextNumber(0, 6), 0.1),
		C("#8E9196"),
		M.Slate
	)
end
for i, x in { -150, -70, 20, 110, 180 } do
	part(Vector3.one * (90 + i % 3 * 26), at(x, -18, -185 - i % 2 * 24), C("#5F9A58"), M.Grass, Enum.PartType.Ball)
end
workspace:SetAttribute("SceneShot", CFrame.lookAt(Vector3.new(27, 11, 40), Vector3.new(-2, 6.6, -4)))
print(`scene ready, {#scene:GetChildren()} parts`)
