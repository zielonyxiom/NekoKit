--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Toasts: short messages at the top of the screen. The server sends a key, the words live here,
	so nobody can make the game show their own text, and translating needs one file.

		Net.fire("Ui.Notify", player, "purchase_ok", "Gems_Small")
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local Fit = require(script.Parent:WaitForChild("Fit"))
local Theme = require(script.Parent:WaitForChild("Theme"))

local create: any = Vide.create
local source = Vide.source
local cleanup = Vide.cleanup

local SECONDS = 3
local MOST = 3 -- more than three at once and nobody reads any

local TEXT: { [string]: (...any) -> string } = {
	purchase_ok = function()
		return "Thank you! It's yours."
	end,
	restart = function(minutes: number)
		return `This server updates in {minutes} min. You come right back.`
	end,
}

type Toast = { id: number, text: string }

return function()
	local toasts = source({} :: { Toast })
	local last = 0

	local function drop(id: number)
		local rest = {}
		for _, t in toasts() do
			if t.id ~= id then
				table.insert(rest, t)
			end
		end
		toasts(rest)
	end

	cleanup(Net.listen("Ui.Notify", function(key: string, ...: any)
		local words = TEXT[key]
		if not words then
			warn(`[Toasts] no text for '{key}'`)
			return
		end
		last += 1
		local id = last
		local list = table.clone(toasts())
		table.insert(list, { id = id, text = words(...) })
		while #list > MOST do
			table.remove(list, 1)
		end
		toasts(list)
		task.delay(SECONDS, drop, id)
	end))

	return create("ScreenGui")({
		Name = "Toasts",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = Theme.DisplayOrder.Popup,
		create("Frame")({
			Name = "List",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.new(0.8, 0, 0, 160),
			create("UIScale")({ Scale = Fit() }),
			create("UIListLayout")({
				Padding = UDim.new(0, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			(Vide :: any).values(toasts, function(toast: Toast)
				return create("TextLabel")({
					Name = "Toast",
					LayoutOrder = toast.id,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 40),
					BackgroundColor3 = Theme.Color.Surface,
					FontFace = Theme.Font.Body,
					TextColor3 = Theme.Color.Ink,
					TextSize = 20,
					Text = toast.text,
					create("UICorner")({ CornerRadius = Theme.Corner }),
					create("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Color.Stroke,
						Thickness = Theme.Stroke,
					}),
					create("UIPadding")({ PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }),
				})
			end),
		}),
	})
end
