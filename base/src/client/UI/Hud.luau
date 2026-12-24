--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Hud: currency pills, top-left under the Roblox buttons. Example of the Vide pattern:
	  * state comes from DataController:Watch -> Vide source
	  * every number is formatted with Shared.Util.Format
	  * sizes use Scale + UIScale so phones and 4K both read
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Format = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("Format"))
local Theme = require(script.Parent:WaitForChild("Theme"))

-- Vide's bundled class list lags new Roblox classes (UIStroke etc.), so `create` is untyped here.
local create: any = Vide.create
local source = Vide.source
local cleanup = Vide.cleanup

type Props = { Data: any }

local function pill(label: string, value: () -> string, color: Color3, order: number)
	return create("Frame")({
		Name = label,
		LayoutOrder = order,
		Size = UDim2.fromOffset(170, 44),
		BackgroundColor3 = Theme.Color.Surface,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIStroke")({ Color = Theme.Color.Stroke, Thickness = Theme.Stroke }),
		create("Frame")({
			Name = "Dot",
			Size = UDim2.fromOffset(26, 26),
			Position = UDim2.new(0, 10, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color,
			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		}),
		create("TextLabel")({
			Name = "Value",
			Size = UDim2.new(1, -48, 1, 0),
			Position = UDim2.fromOffset(44, 0),
			BackgroundTransparency = 1,
			FontFace = Theme.Font.Display,
			TextColor3 = Theme.Color.Ink,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = value,
			create("UITextSizeConstraint")({ MaxTextSize = 26 }),
		}),
	})
end

return function(props: Props)
	local coins = source(0)
	local gems = source(0)

	local stopCoins: () -> () = props.Data:Watch({ "Currencies", "Coins" }, function(v: number?)
		coins(v or 0)
	end)
	local stopGems: () -> () = props.Data:Watch({ "Currencies", "Gems" }, function(v: number?)
		gems(v or 0)
	end)
	cleanup(stopCoins)
	cleanup(stopGems)

	local inset = GuiService.TopbarInset

	return create("ScreenGui")({
		Name = "Hud",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = Theme.DisplayOrder.Hud,
		create("Frame")({
			Name = "Currencies",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, inset.Height + 12),
			Size = UDim2.fromOffset(180, 110),
			create("UIListLayout")({ Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			pill("Coins", function()
				return Format.abbreviate(coins())
			end, Theme.Color.Warn, 1),
			pill("Gems", function()
				return Format.abbreviate(gems())
			end, Theme.Color.Accent, 2),
		}),
	})
end
