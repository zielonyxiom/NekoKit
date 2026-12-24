--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
--[[
	Ui: small helpers for screens built from plain Instances. If the game already uses Vide, Fusion or React, keep that
	library and copy only the ideas: one scale per device, buttons that grow from the middle, rows laid out by UIListLayout.

	Per game: change THEME. Everything is drawn for a screen 720 high and grows or shrinks with the real one.
]]
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Device = require(script.Parent.Device)

local Ui = {}

Ui.THEME = {
	Font = Font.fromEnum(Enum.Font.GothamBold),
	Ink = Color3.fromHex("18141C"),
	White = Color3.new(1, 1, 1),
	Go = Color3.fromHex("7CC243"),
	GoDark = Color3.fromHex("4C8F2B"),
	Corner = 12,
	-- called on hover and click: function(name: "Hover" | "Click")
	Sound = nil :: ((string) -> ())?,
}
local T = Ui.THEME

function Ui.make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class) :: any
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local make = Ui.make

-- A screen whose content takes the same share of the display on phones, monitors and TVs.
-- safe = true keeps clear of notches, rounded corners and the edge of a TV.
function Ui.screen(name: string, order: number, safe: boolean?): (ScreenGui, Frame)
	local gui = make("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ScreenInsets = if safe then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.None,
		DisplayOrder = order,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local scale = make("UIScale", {}, root)
	Device.fitted(function(s, _view)
		scale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
	end)
	return gui, root
end

function Ui.corner(parent: Instance, radius: number?)
	make("UICorner", { CornerRadius = UDim.new(0, radius or T.Corner) }, parent)
end

function Ui.stroke(parent: Instance, thick: number, color: Color3?, border: boolean?): UIStroke
	return make("UIStroke", {
		Color = color or T.Ink,
		Thickness = thick,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if border then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	}, parent)
end

-- Outlined text. The outline grows with the letters, thin on small words, or it eats them.
function Ui.text(parent: Instance, size: number, words: string, props: { [string]: any }?): TextLabel
	local t = make("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = T.Font,
		TextColor3 = T.White,
		TextSize = size,
		Text = words,
	})
	for k, v in props or {} do
		t[k] = v
	end
	Ui.stroke(t, math.clamp(size * 0.115 - 0.5, 1.4, 5))
	t.Parent = parent
	return t
end

-- A row whose picture and words stand together in the middle of their frame on every screen size.
-- Never place words by TextBounds: those are pixels of the real screen, and they arrive a frame late.
function Ui.pair(parent: Instance, gap: number, props: { [string]: any }?): Frame
	local f = make("Frame", { Name = "Pair", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	for k, v in props or {} do
		f[k] = v
	end
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, f)
	f.Parent = parent
	return f
end

-- Makes words exactly as wide as their letters, for a place in a pair.
function Ui.fitWidth(label: TextLabel, tall: number): TextLabel
	label.Size, label.AutomaticSize = UDim2.fromOffset(0, tall), Enum.AutomaticSize.X
	return label
end

function Ui.tween(
	i: Instance,
	seconds: number,
	goal: { [string]: any },
	style: Enum.EasingStyle?,
	way: Enum.EasingDirection?
): Tween
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out)
	local t = TweenService:Create(i, info, goal)
	t:Play()
	return t
end

-- Anything that grows on hover keeps its middle: AnchorPoint 0.5, 0.5, without moving on the screen.
function Ui.center(g: GuiObject)
	local off = Vector2.new(0.5, 0.5) - g.AnchorPoint
	local s = g.Size
	g.Position += UDim2.new(s.X.Scale * off.X, s.X.Offset * off.X, s.Y.Scale * off.Y, s.Y.Offset * off.Y)
	g.AnchorPoint = Vector2.new(0.5, 0.5)
end

-- Lifts under the cursor, sinks when pressed, springs back. Works with mouse, touch and controller.
function Ui.press(button: GuiButton, act: () -> ())
	Ui.center(button)
	local scale = make("UIScale", {}, button)
	local over = false
	button.AutoButtonColor = false
	local function sound(name: string)
		if T.Sound then
			T.Sound(name)
		end
	end
	local function enter()
		over = true
		sound("Hover")
		Ui.tween(scale, 0.12, { Scale = 1.06 })
	end
	local function leave()
		over = false
		Ui.tween(scale, 0.14, { Scale = 1 })
	end
	button.MouseEnter:Connect(enter)
	button.MouseLeave:Connect(leave)
	button.SelectionGained:Connect(enter)
	button.SelectionLost:Connect(leave)
	button.MouseButton1Down:Connect(function()
		Ui.tween(scale, 0.06, { Scale = 0.93 })
	end)
	button.MouseButton1Up:Connect(function()
		Ui.tween(scale, 0.2, { Scale = if over then 1.06 else 1 }, Enum.EasingStyle.Back)
	end)
	button.Activated:Connect(function()
		sound("Click")
		act()
	end)
end

-- The one loud button of a card.
function Ui.button(
	parent: Instance,
	words: string,
	size: number,
	props: { [string]: any },
	act: () -> ()
): (TextButton, TextLabel)
	local b = make("TextButton", { Text = "", BackgroundColor3 = T.White, BorderSizePixel = 0 })
	for k, v in props do
		b[k] = v
	end
	Ui.corner(b)
	Ui.stroke(b, 3, T.Ink, true)
	make("UIGradient", { Color = ColorSequence.new(T.Go, T.GoDark), Rotation = 90 }, b)
	local label = Ui.text(b, size, words, { Name = "Label", Size = UDim2.fromScale(1, 1), ZIndex = 3 })
	Ui.press(b, act)
	b.Parent = parent
	return b, label
end

-- Chips that fly out of a spot, for buying and unlocking. Cleans up after itself.
function Ui.burst(parent: Instance, x: number, y: number, z: number, colors: { Color3 })
	for i = 1, 18 do
		local a = i / 18 * math.pi * 2 + math.random() * 0.3
		local far = 80 + math.random() * 90
		local size = 7 + math.random() * 9
		local chip = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size * (0.5 + math.random() * 0.5)),
			Rotation = math.random(0, 360),
			BackgroundColor3 = colors[1 + i % #colors],
			BorderSizePixel = 0,
			ZIndex = z,
		}, parent)
		local side, up = math.cos(a) * far, math.sin(a) * far
		Ui.tween(chip, 0.32, { Position = UDim2.fromOffset(x + side, y + up - 20) }, Enum.EasingStyle.Quint)
		task.delay(0.28, function()
			Ui.tween(chip, 0.45, {
				Position = UDim2.fromOffset(x + side * 1.15, y + up + 120),
				Size = UDim2.fromOffset(0, 0),
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end)
		Debris:AddItem(chip, 0.8)
	end
end

return Ui
