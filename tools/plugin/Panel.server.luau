--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	NekoKit panel: the kit's checks and looks as buttons inside Roblox Studio. For people, an AI calls the modules itself.

	Install: gamekit plugin        then restart Studio, the button is in the tab Plugins
	Everything it changes can be undone with Ctrl+Z. It sends nothing anywhere and touches no scripts.
]]
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local StarterGui = game:GetService("StarterGui")

local WorldCheck = require(script.WorldCheck)
local Audit = require(script.Audit)
local UiCheck = require(script.UiCheck)
local Presets = require(script.Presets)

local INDIGO, STITCH, PAPER = Color3.fromHex("#22406F"), Color3.fromHex("#5F7FB0"), Color3.fromHex("#F7F9FC")
local NIGHT, CARD, SOFT = Color3.fromHex("#151D2E"), Color3.fromHex("#1F2A42"), Color3.fromHex("#A9B8D3")
local RED, GREEN = Color3.fromHex("#FF7A63"), Color3.fromHex("#7FD6A2")
local MOST = 12

local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"NekoKitPanel",
	DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 320, 640, 260, 300)
)
widget.Title = "NekoKit"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local button =
	plugin:CreateToolbar("NekoKit"):CreateButton("NekoKitPanel", "Checks and looks for your game", "", "(=^.^=)")
button.ClickableWhenViewportHidden = true
button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	button:SetActive(widget.Enabled)
end)
button:SetActive(widget.Enabled)

-- drawing -------------------------------------------------------------------------------------------------------------
local order = 0
local function make(class: string, parent: Instance, props: { [string]: any }): any
	local made: any = Instance.new(class)
	order += 1
	if made:IsA("GuiObject") then
		made.BorderSizePixel, made.LayoutOrder = 0, order
	end
	for key, value in props do
		made[key] = value
	end
	made.Parent = parent
	return made
end

local function round(thing: Instance, by: number)
	make("UICorner", thing, { CornerRadius = UDim.new(0, by) })
end

local function label(parent: Instance, text: string, size: number, color: Color3, bold: boolean?): TextLabel
	return make("TextLabel", parent, {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = Font.fromEnum(if bold then Enum.Font.GothamBold else Enum.Font.Gotham),
		Text = text,
		TextColor3 = color,
		TextSize = size,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local page = make("ScrollingFrame", widget, {
	BackgroundColor3 = NIGHT,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = STITCH,
})
make("UIListLayout", page, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) })
make("UIPadding", page, { PaddingBottom = UDim.new(0, 16) })

local head = make("Frame", page, { BackgroundColor3 = INDIGO, Size = UDim2.new(1, 0, 0, 44) })
local title = label(head, "(=^.^=)  NekoKit", 17, PAPER, true)
title.Position, title.Size, title.AutomaticSize =
	UDim2.fromOffset(12, 0), UDim2.new(1, -24, 1, 0), Enum.AutomaticSize.None

local function section(name: string, about: string): Frame
	local card = make("Frame", page, {
		BackgroundColor3 = CARD,
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	round(card, 8)
	-- a list layout ignores positions, so the free space at the left comes from a padding around the whole card
	make("UIPadding", card, {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 10),
	})
	make("UIListLayout", card, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) })
	label(card, name, 15, PAPER, true)
	label(card, about, 12, SOFT)
	return card
end
page.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function press(parent: Instance, text: string, run: () -> ()): TextButton
	local b = make("TextButton", parent, {
		BackgroundColor3 = INDIGO,
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = Font.fromEnum(Enum.Font.GothamMedium),
		Text = text,
		TextColor3 = PAPER,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	round(b, 6)
	b.MouseEnter:Connect(function()
		b.BackgroundColor3 = STITCH
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundColor3 = INDIGO
	end)
	b.Activated:Connect(run)
	return b
end

local function rowOf(parent: Instance, across: number, high: number): Frame
	local grid = make("Frame", parent, {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	make("UIGridLayout", grid, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		CellPadding = UDim2.fromOffset(6, 6),
		-- the whole gap comes off each cell: shared out exactly, rounding pushes the last one into a new row
		CellSize = UDim2.new(1 / across, -6, 0, high),
	})
	return grid
end

local function many(n: number): string
	return if n == 1 then "1 part" else `{n} parts`
end

type Row = { text: string, thing: Instance?, color: Color3? }
type Results = { frame: Frame, show: (rows: { Row }) -> () }

local function lookAt(thing: Instance)
	Selection:Set({ thing })
	local camera = workspace.CurrentCamera
	local cf: CFrame?, size: Vector3?
	if thing:IsA("Model") then
		cf, size = thing:GetBoundingBox()
	elseif thing:IsA("BasePart") then
		cf, size = thing.CFrame, thing.Size
	end
	if camera and cf and size and thing:IsDescendantOf(workspace) then
		local far = math.max(size.Magnitude * 1.1, 8)
		camera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.7, 0.5, 0.7).Unit * far, cf.Position)
		camera.Focus = CFrame.new(cf.Position)
	end
end

local function results(parent: Instance): Results
	local frame = make("Frame", parent, {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	make("UIListLayout", frame, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) })
	return {
		frame = frame,
		show = function(rows)
			for _, old in frame:GetChildren() do
				if old:IsA("GuiObject") then
					old:Destroy()
				end
			end
			for _, row in rows do
				local thing = row.thing
				if thing then
					local b = press(frame, `  {row.text}`, function()
						if thing.Parent then
							lookAt(thing)
						end
					end)
					b.Size, b.TextXAlignment, b.TextSize = UDim2.new(1, 0, 0, 24), Enum.TextXAlignment.Left, 12
				else
					label(frame, row.text, 12, row.color or SOFT)
				end
			end
		end,
	}
end

-- One change, one step back with Ctrl+Z. While playing there is nothing to undo
local function change(name: string, run: () -> ())
	local id = if RunService:IsRunning() then nil else ChangeHistoryService:TryBeginRecording("NekoKit", name)
	local ok, err = pcall(run)
	if id then
		ChangeHistoryService:FinishRecording(
			id,
			if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
		)
	end
	if not ok then
		warn(`[NekoKit] {name}: {err}`)
	end
end

local function chosen(class: string): { any }
	local list = {}
	for _, thing in Selection:Get() do
		if thing:IsA(class) then
			table.insert(list, thing)
		end
	end
	return list
end

-- world ---------------------------------------------------------------------------------------------------------------
do
	local card = section("World", "Looks at the folder you selected, or at everything. Click a line to fly there.")
	local list: Results
	press(card, "Find mistakes in the world", function()
		local picked = Selection:Get()[1]
		local root: Instance = if picked
				and (picked:IsA("Folder") or picked:IsA("Model"))
				and picked:IsDescendantOf(workspace)
			then picked
			else workspace
		local r = WorldCheck.run(root)
		local rows: { Row } = { { text = `{root.Name}: {many(r.parts)}` } }
		local function group(name: string, found: { any }, say: (any) -> (string, Instance))
			table.insert(rows, {
				text = `{if #found == 0 then "✓" else "!"} {name}: {#found}`,
				color = if #found == 0 then GREEN else RED,
			})
			for i = 1, math.min(MOST, #found) do
				local text, thing = say(found[i])
				table.insert(rows, { text = text, thing = thing })
			end
		end
		group("hang in the air", r.floating, function(f)
			return if f.gap >= 199 then `{f.model.Name}, nothing below` else `{f.model.Name}, {f.gap} studs`, f.model
		end)
		group("may be an invisible wall", r.walls, function(p)
			return p.Name, p
		end)
		group("not anchored, will fall", r.loose, function(p)
			return p.Name, p
		end)
		table.insert(rows, { text = "Most parts:" })
		for i = 1, math.min(5, #r.heavy) do
			if r.heavy[i].parts > 0 then
				table.insert(
					rows,
					{ text = `{r.heavy[i].model.Name}, {many(r.heavy[i].parts)}`, thing = r.heavy[i].model }
				)
			end
		end
		table.insert(rows, { text = "Birds, lamps and wall signs are listed too. Look before you change something." })
		list.show(rows)
	end)
	local two = rowOf(card, 2, 30)
	press(two, "Flickering faces?", function()
		local models = chosen("Model")
		if #models == 0 then
			list.show({ { text = "Select one or more models first.", color = RED } })
			return
		end
		local rows: { Row } = {}
		for i = 1, math.min(5, #models) do
			local spots = 0
			for _, f in Audit.run(models[i]) do
				spots += if f.n >= 2 then 1 else 0
			end
			table.insert(rows, {
				text = `{models[i].Name}: {if spots == 0 then "clean" else `{spots} places flicker`}`,
				thing = models[i],
			})
		end
		list.show(rows)
	end)
	press(two, "Stand on ground", function()
		local moved = 0
		change("Stand on ground", function()
			for _, thing in chosen("PVInstance") do
				local gap = WorldCheck.gap(thing)
				if gap then
					thing:PivotTo(thing:GetPivot() - Vector3.yAxis * gap)
					moved += 1
				end
			end
		end)
		list.show({
			{
				text = if moved > 0
					then `{moved} moved. Ctrl+Z brings them back.`
					else "Select things that stand above some ground.",
			},
		})
	end)
	list = results(card)
end

-- what is selected ----------------------------------------------------------------------------------------------------
do
	local card = section("Selected", "Size and weight of what you selected.")
	local text = label(card, "nothing", 12, PAPER)
	local waiting = false
	local function tell()
		waiting = false
		local thing = Selection:Get()[1]
		if not thing or not thing:IsA("PVInstance") then
			text.Text = "nothing"
			return
		end
		local size = if thing:IsA("Model") then thing:GetExtentsSize() else (thing :: BasePart).Size
		local parts, free = 0, 0
		local all = thing:GetDescendants()
		table.insert(all, thing)
		for _, d in all do
			if d:IsA("BasePart") then
				parts += 1
				free += if d.Anchored then 0 else 1
			end
		end
		text.Text = string.format(
			"%s\n%.1f wide, %.1f high, %.1f deep. A player is about 5 high, so this is %.1f players high\n%s, %d not anchored",
			thing.Name,
			size.X,
			size.Y,
			size.Z,
			size.Y / 5,
			many(parts),
			free
		)
	end
	Selection.SelectionChanged:Connect(function()
		if not waiting then
			waiting = true
			task.delay(0.15, tell)
		end
	end)
	tell()
end

-- screens -------------------------------------------------------------------------------------------------------------
do
	local card = section("Screens", "Best while playing, with a phone in Studio's device emulator and one window open.")
	local list: Results
	press(card, "Check texts and buttons", function()
		local me = Players.LocalPlayer
		local gui: Instance = if RunService:IsRunning() and me
			then me:WaitForChild("PlayerGui", 5) or StarterGui
			else StarterGui
		local screen, full = UiCheck.screen(gui)
		local items = UiCheck.items(gui, full)
		local found = UiCheck.judge(items, screen)
		if #items == 0 then
			-- nothing to read is not the same as nothing wrong
			list.show({
				{ text = "No texts or buttons here. Press Play, open one window, then click again.", color = RED },
			})
			return
		end
		local rows: { Row } = {
			{ text = `{#items} texts and buttons on {math.round(full.w)} x {math.round(full.h)}` },
			{
				text = if #found == 0 then "✓ nothing found" else `! {#found} to look at`,
				color = if #found == 0 then GREEN else RED,
			},
		}
		for i = 1, math.min(MOST * 2, #found) do
			local f = found[i]
			table.insert(rows, { text = `{f.rule}: {f.name} ({f.more})`, thing = f.id })
		end
		list.show(rows)
	end)
	list = results(card)
end

-- light ---------------------------------------------------------------------------------------------------------------
do
	local card = section("Light", "One click changes sky, light and color of the whole place. Ctrl+Z takes it back.")
	local about = label(card, "Not sure? Start with Bright Sim.", 12, SOFT)
	local names: { string } = {}
	for name in Presets.Lighting do
		table.insert(names, name)
	end
	table.sort(names)
	local grid = rowOf(card, 2, 28)
	for _, name in names do
		-- GoldenHour reads as Golden Hour
		press(grid, (name:gsub("(%l)(%u)", "%1 %2")), function()
			change(`Light {name}`, function()
				Presets.applyLighting(name)
			end)
			about.Text = `{name}: {Presets.Lighting[name].mood}`
		end)
	end
end

-- colors --------------------------------------------------------------------------------------------------------------
do
	local card = section("Colors", "Select parts, then click a color. Order: main, second, accent, dark, light.")
	local about = label(card, " ", 12, SOFT)
	local names: { string } = {}
	for name in Presets.Palettes do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local palette = Presets.Palettes[name]
		label(card, palette.name, 12, PAPER)
		local grid = rowOf(card, 5, 24)
		for _, hex in palette.hex do
			local b =
				make("TextButton", grid, { BackgroundColor3 = Presets.toColor(hex), Text = "", AutoButtonColor = true })
			round(b, 5)
			make("UIStroke", b, { Color = STITCH, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.4 })
			b.Activated:Connect(function()
				local parts = chosen("BasePart")
				if #parts == 0 then
					about.Text = `{hex} from {palette.name}. Select parts first, then click`
					return
				end
				change(`Color {hex}`, function()
					for _, part in parts do
						part.Color = Presets.toColor(hex)
					end
				end)
				about.Text = `{hex} from {palette.name}, on {many(#parts)}`
			end)
		end
	end
end
