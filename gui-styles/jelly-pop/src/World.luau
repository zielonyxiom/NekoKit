--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- World: signs over the world. Tag a part and it gets one:
-- JellyPlot  round sign with the face of its owner (attributes Owner = user id, Title), yours is big, green and has an arrow
-- JellyEgg   name and state of an egg (attributes Title, State)
-- World.trail(from, goal) puts white arrows on the ground, they run to the goal.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)

local World = {}

local function sign(part: BasePart, wide: number, tall: number, up: number): any
	local g = Kit.new("BillboardGui", {
		Name = "Sign",
		Size = UDim2.fromOffset(wide, tall),
		StudsOffsetWorldSpace = Vector3.new(0, up, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 400,
	})
	g.Adornee = part
	return g
end

local function plot(part: BasePart, where: Instance)
	local owner = part:GetAttribute("Owner") or 0
	local mine = owner == 0 or owner == (Players.LocalPlayer :: any).UserId
	local s = if mine then 134 else 76
	local g = sign(part, 200, s + 64, 14)
	local round = Kit.appear(Kit.box(g, { 100 - s / 2, 0, s, s }, {
		Name = "Round",
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.fromHex("0C1014"),
	}))
	Kit.round(round, s / 2)
	Kit.line(round, if mine then 5 else 3.5)
	local id = if owner == 0 then (Players.LocalPlayer :: any).UserId else owner
	local face = Kit.new("ImageLabel", {
		Name = "Face",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`,
	}, round)
	Kit.round(face, s / 2)
	Kit.words(
		g,
		if mine then "YOUR PLOT" else part:GetAttribute("Title") or "",
		{ 0, s - 32, 200, 34 },
		{ Size = if mine then 30 else 17, Fill = if mine then { "9BFF4A", "4BE03A" } else nil, Font = Look.Font.Title }
	)
	if mine then
		Kit.picture(g, "Back", { 72, s + 6, 56, 56 }, { Rotation = -90, ImageColor3 = Color3.fromHex("6BFF3C") })
			:SetAttribute("Bob", 1)
	end
	g.Parent = where
	Motion.pop(round, 0.4)
	for _, i in g:GetDescendants() do
		if i:GetAttribute("Bob") then
			Motion.Loops.Bob(i, 1):Play()
		end
	end
	if mine then
		task.spawn(World.guide, part)
	end
end

local function egg(part: BasePart, where: Instance)
	local g = sign(part, 220, 56, 3)
	Kit.words(
		g,
		part:GetAttribute("Title") or "Egg",
		{ 0, 0, 220, 28 },
		{ Size = 25, Fill = { "B4C0E0", "7D8BB4" }, Line = "1A2036", Font = Look.Font.TitleItalic }
	)
	Kit.words(g, part:GetAttribute("State") or "Ready!", { 0, 25, 220, 28 }, { Size = 25 })
	g.Parent = where
end

function World.trail(from: Vector3, goal: Vector3): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Trail"
	local way = goal - from
	local count = math.floor(way.Magnitude / 4)
	for n = 1, count do
		local at = CFrame.lookAt(from + way.Unit * n * 4, goal + way)
		for side = -1, 1, 2 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material, p.Color = Enum.Material.Neon, Color3.new(1, 1, 1)
			p.Size = Vector3.new(0.7, 0.1, 2)
			p.CFrame = at * CFrame.new(side * 0.55, 0, 0) * CFrame.Angles(0, side * math.rad(48), 0)
			p.Transparency = 0.75
			p.Parent = folder
			-- a wave of light runs along the arrows
			task.delay(n * 0.1, function()
				TweenService
					:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.12), {
						Transparency = 0,
					})
					:Play()
			end)
		end
	end
	folder.Parent = workspace
	return folder
end

-- Arrows from you to your plot, until you stand on it
function World.guide(part: BasePart)
	local trail: Folder?
	local made = Vector3.zero
	while part.Parent do
		local me = (Players.LocalPlayer :: any).Character
		local body = me and me:FindFirstChild("HumanoidRootPart")
		if body then
			local low = part.Position.Y - part.Size.Y / 2 + 0.1
			local here = Vector3.new(body.Position.X, low, body.Position.Z)
			local way = Vector3.new(part.Position.X, low, part.Position.Z) - here
			local length = way.Magnitude - part.Size.X / 2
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
	for tag, make in { JellyPlot = plot, JellyEgg = egg } :: { [string]: any } do
		for _, part in CollectionService:GetTagged(tag) do
			make(part, where)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(part)
			make(part, where)
		end)
	end
end

return World
