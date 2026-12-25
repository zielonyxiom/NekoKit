--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- World: what the style shows between the houses. Give a part one of these tags:
-- HarborSign: words float over it, from its attribute Title. HarborGuide: yellow arrows on the ground lead to it.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Motion = require(script.Parent.Motion)

local World = {}

local function sign(part: any, where: Instance)
	local g = Kit.new("BillboardGui", {
		Name = "Sign " .. part.Name,
		Adornee = part,
		Size = UDim2.fromOffset(300, 60),
		StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 2, 0),
		MaxDistance = 90,
		ResetOnSpawn = false,
		LightInfluence = 0,
	})
	local fill = part:GetAttribute("Color")
	local t = Kit.words(g, part:GetAttribute("Title") or part.Name, { 0, 0, 300, 40 }, {
		Size = 24,
		Fill = if fill then { fill, fill } else nil,
	})
	local arrow = Kit.picture(g, "ArrowDown", { 139, 38, 22, 22 })
	g.Parent = where
	Motion.pop(t, 0.4)
	Motion.Loops.Bob(arrow, 1):Play()
end

-- One yellow arrow lies flat on the ground, its two bars meet at the front
local function arrow(at: CFrame, folder: Folder, wait: number)
	for side = -1, 1, 2 do
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color = Enum.Material.Neon, Color3.fromHex("FFD21E")
		p.Shape = Enum.PartType.Block
		p.Size = Vector3.new(0.75, 0.12, 2.6)
		p.CFrame = at * CFrame.new(side * 0.75, 0, 0) * CFrame.Angles(0, side * math.rad(48), 0)
		p.Transparency = 0.7
		p.Parent = folder
		task.delay(wait, function()
			TweenService
				:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.15), {
					Transparency = 0.05,
				})
				:Play()
		end)
	end
end

function World.trail(from: Vector3, goal: Vector3): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Trail"
	local way = goal - from
	for n = 1, math.floor(way.Magnitude / 6) do
		arrow(CFrame.lookAt(from + way.Unit * n * 6, goal + way), folder, n * 0.12)
	end
	folder.Parent = workspace
	return folder
end

-- Arrows from you to the part, until you stand beside it
function World.guide(part: BasePart)
	local trail: Folder?
	local made = Vector3.zero
	while part.Parent and CollectionService:HasTag(part, "HarborGuide") do
		local me = (Players.LocalPlayer :: any).Character
		local body = me and me:FindFirstChild("HumanoidRootPart")
		if body then
			local low = part.Position.Y - part.Size.Y / 2 + 0.1
			local here = Vector3.new(body.Position.X, low, body.Position.Z)
			local way = Vector3.new(part.Position.X, low, part.Position.Z) - here
			local length = way.Magnitude - part.Size.X / 2 - 3
			if trail and (length < 8 or (here - made).Magnitude > 10) then
				trail:Destroy()
				trail = nil
			end
			if not trail and length >= 8 then
				trail, made = World.trail(here, here + way.Unit * length), here
			end
		end
		task.wait(0.4)
	end
	if trail then
		trail:Destroy()
	end
end

function World.start(where: Instance)
	local function each(tag: string, run: (any) -> ())
		for _, part in CollectionService:GetTagged(tag) do
			task.spawn(run, part)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(run)
	end
	each("HarborSign", function(part)
		sign(part, where)
	end)
	each("HarborGuide", World.guide)
end

return World
