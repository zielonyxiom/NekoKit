--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Run from base/: lune run ../tests/avatar.luau
-- The parts of a figure lie anywhere. Avatar must bring them together, with the old and the new kind of joint.
-- The objects are plain tables that answer like Roblox's, only the CFrames are real.
local CFrame = (require("@lune/roblox") :: any).CFrame
local Avatar = require("../tools/client/Avatar") :: any
local WorldCheck = require("../tools/studio/WorldCheck") :: any

local KIN: { [string]: { string } } = { Part = { "BasePart" }, Accessory = { "Accoutrement" } }
local Thing = {}
Thing.__index = Thing
local function new(class: string, name: string, parent: any): any
	local t = setmetatable({ Class = class, Name = name, Parent = parent, kids = {} }, Thing)
	if parent then
		table.insert(parent.kids, t)
	end
	return t
end
function Thing.IsA(t: any, what: string): boolean
	return t.Class == what or table.find(KIN[t.Class] or {}, what) ~= nil
end
function Thing.GetChildren(t: any): { any }
	return t.kids
end
function Thing.GetDescendants(t: any): { any }
	local all = {}
	for _, kid in t.kids do
		table.insert(all, kid)
		table.move(kid:GetDescendants(), 1, #kid:GetDescendants(), #all + 1, all)
	end
	return all
end
function Thing.IsDescendantOf(t: any, other: any): boolean
	return t.Parent ~= nil and (t.Parent == other or t.Parent:IsDescendantOf(other))
end
function Thing.FindFirstChild(t: any, name: string): any
	for _, kid in t.kids do
		if kid.Name == name then
			return kid
		end
	end
	return nil
end
function Thing.FindFirstChildWhichIsA(t: any, class: string): any
	for _, kid in t:GetDescendants() do
		if kid:IsA(class) then
			return kid
		end
	end
	return nil
end
function Thing.GetFullName(t: any): string
	return if t.Parent then `{t.Parent:GetFullName()}.{t.Name}` else t.Name
end
function Thing.GetPivot(t: any): any
	return t:FindFirstChildWhichIsA("BasePart").CFrame
end

local function part(name: string, parent: any): any
	local p = new("Part", name, parent)
	p.CFrame = CFrame.new(math.random(-30, 30), math.random(-30, 30), 7) * CFrame.Angles(1, 2, 3)
	return p
end
local function spot(name: string, parent: any, cf: any): any
	local a = new("Attachment", name, parent)
	a.CFrame = cf
	return a
end
local function close(a: any, b: any, what: string)
	for i, n in { a:GetComponents() } do
		assert(math.abs(n - select(i, b:GetComponents())) < 1e-3, `{what}: {a} is not {b}`)
	end
end

for _, modern in { false, true } do
	local model = new("Model", "Figure", nil)
	local root = part("HumanoidRootPart", model)
	local head, torso = part("Head", model), part("UpperTorso", model) -- the head comes first, its joint too
	local function join(a: any, b: any, c0: any, c1: any)
		if modern then
			local j = new("AnimationConstraint", "Joint", b)
			j.Attachment0, j.Attachment1 = spot("Rig", a, c0), spot("Rig", b, c1)
		else
			local j = new("Motor6D", "Joint", b)
			j.Part0, j.Part1, j.C0, j.C1 = a, b, c0, c1
		end
	end
	join(torso, head, CFrame.new(0, 0.8, 0), CFrame.new(0, -0.5, 0) * CFrame.Angles(0, 0.3, 0))
	join(root, torso, CFrame.new(0, 0.2, 0), CFrame.new(0, -0.8, 0))
	spot("HairAttachment", head, CFrame.new(0, 0.6, 0))
	local handle = part("Handle", new("Accessory", "Hair", model))
	spot("HairAttachment", handle, CFrame.new(0, -0.1, 0.2))
	spot("NowhereAttachment", part("Handle", new("Accessory", "Odd", model)), CFrame.new())

	local at = root.CFrame
	local lost = Avatar.assemble(model)
	close(root.CFrame, at, "the root stays")
	close(torso.CFrame, at * CFrame.new(0, 1, 0), "torso")
	local headAt = at * CFrame.new(0, 1.8, 0) * (CFrame.new(0, -0.5, 0) * CFrame.Angles(0, 0.3, 0)):Inverse()
	close(head.CFrame, headAt, "head")
	close(handle.CFrame, headAt * CFrame.new(0, 0.7, -0.2), "hair")
	assert(#lost == 1 and lost[1]:find("Odd") ~= nil, "names what has no place")
	Avatar.freeze(model)
	assert(handle.Anchored and not handle.CanCollide, "frozen")
end

-- models that were made and never placed stand on 0, 0, 0
local world = new("Folder", "World", nil)
local function put(name: string, where: any, clear: number)
	local p = part("P", new("Model", name, world))
	p.CFrame, p.Transparency = where, clear
end
put("Pile", CFrame.new(0, 0.5, 0), 0)
put("Hidden", CFrame.new(), 1)
put("Fine", CFrame.new(0, 5000, 0), 0)
local pile = WorldCheck.pile(world)
assert(#pile == 1 and pile[1].Name == "Pile", "only what can be seen at 0, 0, 0")
print("avatar: ok")
