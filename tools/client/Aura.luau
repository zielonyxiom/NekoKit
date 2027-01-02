--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	Aura: small things that circle around an item, pet or player, with trails, sparkles and a light. Only a picture, runs on the client.
	What an item can do is decided on the server.

		local stop = Aura.attach(axe, {
			Bits = { ReplicatedStorage.Assets.Shard }, -- small models or parts, used in turn
			Count = 5, Around = 2.9, High = 1.5,        -- studs: radius, and height above the pivot
			Color = Color3.fromHex("3FA2FF"),
		})
		stop()                                          -- when the item is put away

	Two items must not look the same with other colors: change what flies, how many, the lean and the pace.
	Own = true for the item in your own hands in first person: fewer and closer, so nothing hides the aim.
]]
local RunService = game:GetService("RunService")
local graphics = UserSettings():GetService("UserGameSettings")

local Aura = {}
local TAU = math.pi * 2
-- One look at the fullest scene of the game, then correct all auras at once with these two
Aura.Size = 1 -- of the circle, the sparkles and the reach of the light
Aura.Strong = 1 -- 0 to 1: how clearly trails, sparkles and light are seen
Aura.Far = 110 -- further away it is switched off
Aura.Low = 3 -- graphics set by hand to this level or lower: auras off. Automatic counts as fine
Aura.Most = 8 -- never more than this many at once, your own always works

export type Look = {
	Bits: { PVInstance },
	Count: number,
	Around: number,
	High: number,
	Color: Color3,
	Lean: number?, -- tilt of the circle in radians
	Wave: number?, -- how far they go up and down, studs
	Pace: number?, -- circles per second
	Spin: number?, -- own turns per second
	Face: boolean?, -- the front of the bit looks where it flies: bees, fish, birds
	TrailTime: number?,
	Sparkles: number?, -- per second, 0 for none
	Own: boolean?,
}
type One = {
	host: PVInstance,
	look: Look,
	bits: { PVInstance },
	trails: { Trail },
	dots: ParticleEmitter,
	light: PointLight,
	body: BasePart,
	head: Attachment,
	folder: Folder,
	last: Vector3,
	shown: boolean,
	born: number,
}
local all: { [PVInstance]: One } = {}
local count = 0
local running: RBXScriptConnection? = nil

local function calm(thing: Instance)
	local function still(p: Instance)
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		end
	end
	still(thing)
	for _, p in thing:GetDescendants() do
		still(p)
	end
end

-- Where bit i of n is after t seconds, seen from the pivot of the item.
function Aura.spot(look: Look, i: number, n: number, t: number): Vector3
	local a = i / n * TAU + t * (look.Pace or 0.25) * TAU
	local lean, r = look.Lean or 0.3, look.Around * Aura.Size * (if look.Own then 0.8 else 1)
	local p = CFrame.Angles(0, 0, lean * 0.6)
		* CFrame.Angles(lean, 0, 0)
		* Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
	return p + Vector3.new(0, look.High + math.sin(a * 2 + i * 1.7) * (look.Wave or 0.3), 0)
end

local function remove(host: PVInstance)
	local one = all[host]
	if not one then
		return
	end
	all[host] = nil
	count -= 1
	one.folder:Destroy()
	one.head:Destroy()
	if count == 0 and running then
		running:Disconnect()
		running = nil
	end
end

local function step(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now, eye = os.clock(), camera.CFrame.Position
	local level = graphics.SavedQualityLevel.Value
	local low = level > 0 and level <= Aura.Low
	for host, one in all do
		if not host.Parent then
			remove(host)
			continue
		end
		local pivot, look = host:GetPivot(), one.look
		local shown = not low
			and host:IsDescendantOf(workspace)
			and (pivot.Position - eye).Magnitude < Aura.Far
			and one.body.LocalTransparencyModifier < 0.95 -- your own weapon, hidden in first person
		if shown ~= one.shown then
			one.shown = shown
			one.folder.Parent = if shown then workspace else nil
			one.dots.Enabled, one.light.Enabled = shown, shown
			for _, trail in one.trails do
				trail:Clear()
			end
		end
		if not shown then
			continue
		end
		-- a fast swing would paint long streaks over the whole screen, so the trails pause
		local head = pivot * Vector3.new(0, look.High, 0)
		local quick = (head - one.last).Magnitude / math.max(dt, 1 / 240) > (if look.Own then 9 else 30)
		one.last = head
		local t, n = now - one.born, #one.bits
		for i, bit in one.bits do
			one.trails[i].Enabled = not quick
			local p = pivot * Aura.spot(look, i - 1, n, t)
			local frame = CFrame.new(p)
			if look.Face then
				local way = pivot * Aura.spot(look, i - 1, n, t + 0.02) - p
				if way.Magnitude > 1e-4 then
					frame = CFrame.lookAlong(p, way)
				end
			else
				local s = (look.Spin or 0.4) * TAU * t
				frame *= CFrame.Angles(0, s + i, s * 0.6 + i * 1.3)
			end
			bit:PivotTo(frame)
		end
	end
end

function Aura.attach(host: PVInstance, look: Look): () -> ()
	assert(#look.Bits > 0, "Aura: Bits is empty")
	local function stop()
		remove(host)
	end
	local body = if host:IsA("BasePart") then host else host:FindFirstChildWhichIsA("BasePart", true)
	if all[host] or not body or (count >= Aura.Most and not look.Own) then
		return if all[host] then stop else function() end
	end
	local folder = Instance.new("Folder")
	folder.Name = "Aura"
	local bits: { PVInstance }, trails: { Trail } = {}, {}
	for i = 1, math.max(1, if look.Own then math.ceil(look.Count * 0.6) else look.Count) do
		local bit = look.Bits[(i - 1) % #look.Bits + 1]:Clone()
		calm(bit)
		local part = (if bit:IsA("BasePart") then bit else bit:FindFirstChildWhichIsA("BasePart", true)) :: BasePart
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = part, part
		a.Position, b.Position = Vector3.new(0, 0.12, 0), Vector3.new(0, -0.12, 0)
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Color = ColorSequence.new(look.Color)
		trail.Lifetime, trail.MinLength, trail.LightEmission, trail.LightInfluence, trail.FaceCamera =
			look.TrailTime or 0.7, 0.02, 0.6, 0, true
		trail.Transparency = NumberSequence.new(1 - 0.7 * Aura.Strong, 1)
		trail.WidthScale = NumberSequence.new(1, 0)
		trail.Parent = part
		bit.Parent = folder
		table.insert(bits, bit)
		table.insert(trails, trail)
	end
	local head = Instance.new("Attachment")
	head.Name = "AuraHead"
	head.Parent = body
	head.WorldPosition = host:GetPivot() * Vector3.new(0, look.High, 0)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows =
		look.Color, (if look.Own then 9 else 12) * Aura.Size, (if look.Own then 0.7 else 1.2) * Aura.Strong, false
	light.Parent = head
	local dots = Instance.new("ParticleEmitter")
	dots.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dots.Color = ColorSequence.new(look.Color:Lerp(Color3.new(1, 1, 1), 0.7), look.Color)
	dots.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.25, 0.27 * Aura.Size),
		NumberSequenceKeypoint.new(1, 0),
	})
	dots.Transparency = NumberSequence.new(1 - Aura.Strong)
	dots.Lifetime, dots.Rate = NumberRange.new(0.6, 1.2), (look.Sparkles or 12) * (if look.Own then 0.6 else 1)
	dots.Speed, dots.SpreadAngle = NumberRange.new(0.6, 2), Vector2.new(180, 180)
	dots.LightEmission, dots.LockedToPart = 0.6, look.Own == true
	dots.Parent = head
	folder.Parent = workspace
	all[host] = {
		host = host,
		look = look,
		bits = bits,
		trails = trails,
		dots = dots,
		light = light,
		body = body,
		head = head,
		folder = folder,
		last = head.WorldPosition,
		shown = true,
		born = os.clock(),
	}
	count += 1
	if not running then
		running = RunService.PreRender:Connect(step)
	end
	return stop
end

return Aura
