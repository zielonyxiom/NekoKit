--!strict
-- ~ prepkit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   Roblox Prepkit
--  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- RayCam: draws the real scene by casting rays, for checking shapes when Studio's own capture is blank.
-- Edit-time tool only.

local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")

local RayCam = {}

export type View = { from: Vector3, at: Vector3, fov: number?, up: Vector3? }

local SKY_TOP, SKY_LOW = Color3.fromHex("4FB0ED"), Color3.fromHex("A9DDF3")

function RayCam.clear()
	local old = game:GetService("CoreGui"):FindFirstChild("_RayCam")
	if old then
		old:Destroy()
	end
end

-- Draws up to four views in a grid.
function RayCam.shoot(views: { View }, w: number, h: number, ignore: { Instance }?)
	RayCam.clear()
	local gui = Instance.new("ScreenGui")
	gui.Name = "_RayCam"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	local cols = if #views > 1 then 2 else 1
	local rows = math.ceil(#views / cols)
	local sun = Lighting:GetSunDirection()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore or {}
	params.RespectCanCollide = false
	params.CollisionGroup = "Camera"
	local terrain = workspace.Terrain
	local clock = os.clock()
	for index, view in views do
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
		local buf = buffer.create(w * h * 4)
		local cf = CFrame.lookAt(view.from, view.at, view.up or Vector3.yAxis)
		local tanY = math.tan(math.rad((view.fov or 50) / 2))
		local tanX = tanY * w / h
		for y = 0, h - 1 do
			for x = 0, w - 1 do
				local dir = cf:VectorToWorldSpace(
					Vector3.new(((x + 0.5) / w * 2 - 1) * tanX, (1 - (y + 0.5) / h * 2) * tanY, -1)
				).Unit
				local sky = SKY_LOW:Lerp(SKY_TOP, math.clamp(dir.Y * 1.8, 0, 1))
				local hit = workspace:Raycast(view.from, dir * 1500, params)
				local color = sky
				if hit then
					local inst = hit.Instance :: BasePart
					local base = if inst == terrain and hit.Material ~= Enum.Material.Water
						then terrain:GetMaterialColor(hit.Material)
						else inst.Color
					local n = hit.Normal
					local facing = math.max(0, n:Dot(sun))
					if inst.Material == Enum.Material.Neon then
						color = base
					else
						if facing > 0 and workspace:Raycast(hit.Position + n * 0.06, sun * 200, params) then
							facing = 0
						end
						local amb = 0.42 + 0.14 * n.Y
						local r = base.R * (amb * 0.92 + facing * 0.66)
						local g = base.G * (amb * 1.0 + facing * 0.62)
						local b = base.B * (amb * 1.14 + facing * 0.5)
						color = Color3.new(math.min(r, 1), math.min(g, 1), math.min(b, 1))
							:Lerp(sky, math.clamp((hit.Distance - 120) / 900, 0, 0.7))
					end
				end
				local o = (y * w + x) * 4
				buffer.writeu8(buf, o, math.round(color.R * 255))
				buffer.writeu8(buf, o + 1, math.round(color.G * 255))
				buffer.writeu8(buf, o + 2, math.round(color.B * 255))
				buffer.writeu8(buf, o + 3, 255)
			end
			if os.clock() - clock > 0.1 then
				task.wait()
				clock = os.clock()
			end
		end
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
		local label = Instance.new("ImageLabel")
		label.BorderSizePixel = 0
		label.Size = UDim2.fromScale(1 / cols, 1 / rows)
		label.Position = UDim2.fromScale(((index - 1) % cols) / cols, math.floor((index - 1) / cols) / rows)
		label.ImageContent = Content.fromObject(image)
		label.Parent = gui
	end
	gui.Parent = game:GetService("CoreGui")
end

return RayCam
