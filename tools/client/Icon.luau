--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
--[[
	Icon: shows a real 3D model as a picture that always fills its frame and sits exactly in the middle.
	Never place a model picture by eye: it will hang out of its badge on the next screen size.

	Icon.new(parent, model, { Size = UDim2.fromOffset(96, 96) }, { yaw = 30, pitch = 18, fill = 0.92 })

	Run tools/studio/Outline on the model first (once, in Edit). It writes the attribute "Hull", the points that stick
	out the farthest. Without it the corners of the parts are used, which is looser for cut shapes and meshes.
	For lists of more than about 30 pictures use finished images: many ViewportFrames are slow on phones and load late.
]]
local Icon = {}

export type Look = { yaw: number?, pitch: number?, fill: number? }

local FOV = 20

local function spots(model: Model, source: Instance): { Vector3 }
	local out: { Vector3 } = {}
	local hull = source:GetAttribute("Hull")
	if type(hull) == "string" then
		local base = model:GetPivot()
		for one in hull:gmatch("[^;]+") do
			local q = one:split(",")
			table.insert(out, base * Vector3.new(tonumber(q[1]) or 0, tonumber(q[2]) or 0, tonumber(q[3]) or 0))
		end
		return out
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			for i = 0, 7 do
				local sign =
					Vector3.new(if i % 2 == 0 then 1 else -1, if i % 4 < 2 then 1 else -1, if i < 4 then 1 else -1)
				table.insert(out, part.CFrame * (part.Size / 2 * sign))
			end
		end
	end
	return out
end

-- Pure math, tested in the kit (tests/icon.luau): how far to move the eye sideways and back so the points fill the frame.
-- points are in camera space (x right, y up, z towards the eye), shape = width / height of the frame.
function Icon.fit(points: { { number } }, shape: number, fill: number, fov: number): (number, number, number)
	local tan = math.tan(math.rad(fov / 2))
	local far = 1
	for _, p in points do
		far = math.max(far, math.sqrt(p[1] * p[1] + p[2] * p[2] + p[3] * p[3]) / tan)
	end
	local ox, oy = 0, 0
	for _ = 1, 12 do
		local x0: number, x1: number, y0: number, y1: number = math.huge, -math.huge, math.huge, -math.huge
		for _, p in points do
			local deep = math.max(far - p[3], 0.01)
			local px, py = (p[1] - ox) / deep / tan / shape, (p[2] - oy) / deep / tan
			x0 = if px < x0 then px else x0
			x1 = if px > x1 then px else x1
			y0 = if py < y0 then py else y0
			y1 = if py > y1 then py else y1
		end
		if x0 == math.huge then
			break
		end
		ox += (x0 + x1) / 2 * far * tan * shape
		oy += (y0 + y1) / 2 * far * tan
		far *= math.max(x1 - x0, y1 - y0) / 2 / fill
	end
	return ox, oy, far
end

function Icon.new(parent: Instance, source: Instance, props: { [string]: any }, look: Look?): ViewportFrame
	local how: Look = look or {}
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(176, 172, 180)
	view.LightColor = Color3.fromRGB(255, 246, 228)
	view.LightDirection = Vector3.new(-0.6, -1, -0.8)
	for key, value in props do
		(view :: any)[key] = value
	end

	local copy = source:Clone()
	local model: Model
	if copy:IsA("Model") then
		model = copy
	else
		model = Instance.new("Model")
		copy.Parent = model
	end
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("ProximityPrompt") then
			d:Destroy()
		end
	end
	model.Parent = view

	local all = spots(model, source)
	local middle = Vector3.zero
	for _, p in all do
		middle += p / #all
	end
	local face = CFrame.new(middle)
		* CFrame.Angles(0, math.rad(how.yaw or 30), 0)
		* CFrame.Angles(math.rad(-(how.pitch or 18)), 0, 0)
	local list = {}
	for _, p in all do
		local q = face:PointToObjectSpace(p)
		table.insert(list, { q.X, q.Y, q.Z })
	end

	local camera = Instance.new("Camera")
	camera.FieldOfView = FOV
	camera.Parent = view
	view.CurrentCamera = camera
	local function aim()
		local size = view.AbsoluteSize
		local shape = if size.X > 0 and size.Y > 0 then size.X / size.Y else 1
		local ox, oy, far = Icon.fit(list, shape, how.fill or 0.92, FOV)
		camera.CFrame = face * CFrame.new(ox, oy, far)
	end
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(aim)
	aim()
	view.Parent = parent
	return view
end

return Icon
