--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- What the player sits at: a phone, a computer or a console. Everything that shows a button asks here.
-- Controller pictures appear on a console only (Roblox picks PlayStation or Xbox by itself), never on a phone
-- or a computer, not even while a controller is plugged in. The controller still works there.

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

-- Per game: your own font and your own list of actions.
local FONT = Font.fromEnum(Enum.Font.GothamBold)

local Device = {}
export type Kind = "Touch" | "Pad" | "Keys"

-- one name per action; the picture follows the device
Device.Actions = {
	Attack = { Keys = Enum.UserInputType.MouseButton1, Pad = Enum.KeyCode.ButtonR2 },
	Use = { Keys = Enum.KeyCode.E, Pad = Enum.KeyCode.ButtonX },
	Close = { Keys = Enum.KeyCode.X, Pad = Enum.KeyCode.ButtonB },
	Skip = { Keys = Enum.KeyCode.Space, Pad = Enum.KeyCode.ButtonA },
	Shop = { Keys = Enum.KeyCode.M, Pad = Enum.KeyCode.DPadRight },
} :: { [string]: { Keys: any, Pad: Enum.KeyCode } }

-- Studio only: the workspace attributes TestView (a size) and TestKind show every screen the way another device sees it.
local STUDIO = game:GetService("RunService"):IsStudio()
function Device.view(): Vector2
	local test = if STUDIO then workspace:GetAttribute("TestView") else nil
	return if typeof(test) == "Vector2" then test else workspace.CurrentCamera.ViewportSize
end

function Device.kind(): Kind
	local test = if STUDIO then workspace:GetAttribute("TestKind") else nil
	if type(test) == "string" then
		return test :: Kind
	end
	if GuiService:IsTenFootInterface() then
		return "Pad"
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		return "Touch"
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Touch" else "Keys"
end

-- Is a controller steering right now? Only for moving the selection in menus, never for pictures.
function Device.steering(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end

-- Runs now and every time the device changes. Returns a function that stops it.
function Device.watch(f: (Kind) -> ()): () -> ()
	local link = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		f(Device.kind())
	end)
	local test = workspace:GetAttributeChangedSignal("TestKind"):Connect(function()
		f(Device.kind())
	end)
	f(Device.kind())
	return function()
		link:Disconnect()
		test:Disconnect()
	end
end

-- A phone in your hand: every screen pixel counts.
function Device.phone(): boolean
	local view = Device.view()
	return Device.kind() == "Touch" and math.min(view.X, view.Y) <= 500
end

-- Every screen takes the same share of the display: a little more on a phone, so it can be read, and on a TV far away.
function Device.scale(view: Vector2): number
	local s = math.min(view.Y / 720, view.X / 1100)
	local kind = Device.kind()
	if kind == "Touch" then
		return if math.min(view.X, view.Y) <= 500
			then math.clamp(s * 1.08, 0.46, 0.8)
			else math.clamp(s * 0.94, 0.7, 1.7)
	end
	if kind == "Pad" then
		return math.clamp(s * 1.12, 0.6, 3)
	end
	return math.clamp(s, 0.5, 2.3)
end

-- Runs now and every time the display or the device changes.
function Device.fitted(f: (scale: number, view: Vector2) -> ())
	local function go()
		local view = Device.view()
		f(Device.scale(view), view)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(go)
	workspace:GetAttributeChangedSignal("TestView"):Connect(go)
	Device.watch(go)
end

-- Roblox's own jump button: its middle, in pixels from the bottom right corner, and its radius. Our round buttons stand around it.
function Device.jump(): (Vector2, number)
	local view = Device.view()
	if math.min(view.X, view.Y) <= 500 then
		return Vector2.new(-60, -55), 35
	end
	return Vector2.new(-110, -150), 60
end

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class) :: any
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local INK, CREAM = Color3.fromHex("18141C"), Color3.fromHex("FFF1D2")

-- Draws the button for an action into a square frame. On a phone there is nothing to draw: you tap the thing itself.
function Device.key(parent: Instance, action: string, size: number, props: { [string]: any }?): Frame
	local holder = make("Frame", { Name = "Key", BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size) })
	for k, v in props or {} do
		holder[k] = v
	end
	local z = holder.ZIndex
	local stop = Device.watch(function(kind)
		holder:ClearAllChildren()
		holder.Visible = kind ~= "Touch"
		local code = Device.Actions[action] :: any
		if kind == "Pad" then
			local image = UserInputService:GetImageForKeyCode(code.Pad)
			if image ~= "" then
				make("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Image = image,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = z,
				}, holder)
			end
		elseif kind == "Keys" and code.Keys == Enum.UserInputType.MouseButton1 then
			-- a mouse with its left button lit
			local body = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.68, 0.96),
				BackgroundColor3 = CREAM,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				ZIndex = z,
			}, holder)
			make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, body)
			make("UIStroke", { Color = INK, Thickness = 2.5 }, body)
			local left = make("Frame", {
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(0.47, 0.44),
				BackgroundColor3 = Color3.fromHex("FF8A1E"),
				BorderSizePixel = 0,
				ZIndex = z + 1,
			}, body)
			make("UICorner", {
				TopLeftRadius = UDim.new(0.9, 0),
				TopRightRadius = UDim.new(0, 2),
				BottomLeftRadius = UDim.new(0, 2),
				BottomRightRadius = UDim.new(0, 2),
			}, left)
			make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0, 2, 0.46, 0),
				BackgroundColor3 = INK,
				BorderSizePixel = 0,
				ZIndex = z + 2,
			}, body)
			make("Frame", {
				Position = UDim2.fromScale(0, 0.44),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = INK,
				BorderSizePixel = 0,
				ZIndex = z + 2,
			}, body)
		elseif kind == "Keys" then
			local name = UserInputService:GetStringForKeyCode(code.Keys)
			if name == "" or name == " " then
				name = code.Keys.Name
			end
			-- a pale key cap with the letter on it
			local cap = make("TextLabel", {
				Name = "Cap",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.92, 0.92),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				FontFace = FONT,
				Text = name:upper(),
				TextColor3 = Color3.fromHex("1C2430"),
				TextSize = if #name > 1 then size * 0.34 else size * 0.54,
				ZIndex = z,
			}, holder)
			make("UICorner", { CornerRadius = UDim.new(0.22, 0) }, cap)
			make("UIStroke", { Color = INK, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, cap)
			local wood = make("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = z - 1,
			}, holder)
			wood.AnchorPoint, wood.Position, wood.Size = cap.AnchorPoint, cap.Position, cap.Size
			make("UICorner", { CornerRadius = UDim.new(0.22, 0) }, wood)
			make(
				"UIGradient",
				{ Color = ColorSequence.new(Color3.fromHex("FFFFFF"), Color3.fromHex("CBD6E0")), Rotation = 90 },
				wood
			)
			cap.BackgroundTransparency = 1
		end
	end)
	holder.Destroying:Once(stop)
	holder.Parent = parent
	return holder
end

return Device
