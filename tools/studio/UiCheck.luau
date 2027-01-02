--!strict
-- ~ nekokit ~
--    /\_/\     _n__n_
--   ( ^.^ )   |      |   @Zielonyziomek
--   /  _  \o--|______|   NekoKit
--  (__/ \__)             github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	UiCheck: finds what is wrong on a screen before a player does. Changes nothing.

	While playing, on the client, once for each window and each device (StudioDeviceSimulatorService:SetDeviceAsync before Play):
	local UiCheck = require(path.UiCheck)
	print(UiCheck.report(game:GetService("Players").LocalPlayer.PlayerGui))

	outside: text or button that leaves the safe part of the screen (camera hole, round corners)
	under:   it lies under Roblox's own buttons at the top left, under the stick or under the jump button
	small:   a button lower or narrower than 24 points. An unseen larger button around it fixes that without a new look
	tiny:    a text lower than 9 points. Text that shrinks to fit (TextScaled) can end at 4 with a long name
	overlap: two buttons or two texts on each other
	number:  a text with 30.000000000000004, 1000K, nan, inf, nil or 1e+21 in it

	Read the list, don't fix blindly: a badge on an icon is listed too.
]]
local UiCheck = {}

export type Box = { x: number, y: number, w: number, h: number }
export type Item = {
	name: string,
	kind: "text" | "button",
	box: Box,
	cut: boolean?,
	inside: { [any]: boolean },
	id: any,
	words: string?,
}
export type Screen = { safe: Box, taken: { { name: string, box: Box } } }
export type Finding = { rule: string, name: string, more: string, id: any? }

local SMALL = 24
local TINY = 9 -- height of one line of letters

local function shared(a: Box, b: Box): number
	local w = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
	local h = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
	return if w > 0 and h > 0 then w * h else 0
end

-- What a player must never read. Returns the piece
local NEVER = {
	"%d+%.%d%d%d%d+", -- a long tail
	"%f[%d]%d%d%d%d+[KMBTQ][ai]?%f[%W]", -- 1000K
	"%d%.?%d*e%+%d+",
	"%f[%w]nan%f[%W]",
	"%f[%w]inf%f[%W]",
	"%f[%w]nil%f[%W]",
	"table: 0x%x+",
}
local function odd(words: string): string?
	local plain = words:gsub("<[^>]*>", "") -- RichText has colors with digits in them
	for _, pattern in NEVER do
		local piece = plain:match(pattern)
		if piece then
			return piece
		end
	end
	return nil
end

-- Only numbers in, only findings out, so the rules can be tested without Studio
function UiCheck.judge(items: { Item }, screen: Screen): { Finding }
	local found: { Finding } = {}
	local safe = screen.safe
	for i, item in items do
		local box = item.box
		local out =
			math.max(safe.x - box.x, safe.y - box.y, box.x + box.w - safe.x - safe.w, box.y + box.h - safe.y - safe.h)
		if out > 1 and not item.cut then
			table.insert(found, { rule = "outside", name = item.name, more = `by {math.ceil(out)}`, id = item.id })
		end
		for _, taken in screen.taken do
			if shared(box, taken.box) > 4 then
				table.insert(found, { rule = "under", name = item.name, more = taken.name, id = item.id })
			end
		end
		if item.kind == "text" and box.h > 0 and box.h < TINY then
			table.insert(found, { rule = "tiny", name = item.name, more = `{math.round(box.h)} high`, id = item.id })
		end
		local piece = if item.words then odd(item.words) else nil
		if piece then
			table.insert(found, { rule = "number", name = item.name, more = piece, id = item.id })
		end
		if item.kind == "button" and not item.cut and math.min(box.w, box.h) < SMALL then
			table.insert(
				found,
				{ rule = "small", name = item.name, more = `{math.round(box.w)} x {math.round(box.h)}`, id = item.id }
			)
		end
		for j = i + 1, #items do
			local other = items[j]
			-- a label inside its own button is no overlap
			if other.kind == item.kind and not item.inside[other.id] and not other.inside[item.id] then
				local smaller = math.min(box.w * box.h, other.box.w * other.box.h)
				if shared(box, other.box) > smaller * 0.15 then
					table.insert(found, { rule = "overlap", name = item.name, more = other.name, id = item.id })
				end
			end
		end
	end
	return found
end

local function boxOf(gui: any): Box
	return { x = gui.AbsolutePosition.X, y = gui.AbsolutePosition.Y, w = gui.AbsoluteSize.X, h = gui.AbsoluteSize.Y }
end

-- Where the letters are, not the whole label
local function letters(gui: any): Box
	local box = boxOf(gui)
	local w, h = math.min(gui.TextBounds.X, box.w), math.min(gui.TextBounds.Y, box.h)
	local left = gui.TextXAlignment.Name == "Left"
	local top = gui.TextYAlignment.Name == "Top"
	return {
		x = if left
			then box.x
			elseif gui.TextXAlignment.Name == "Right" then box.x + box.w - w
			else box.x + (box.w - w) / 2,
		y = if top
			then box.y
			elseif gui.TextYAlignment.Name == "Bottom" then box.y + box.h - h
			else box.y + (box.h - h) / 2,
		w = w,
		h = h,
	}
end

function UiCheck.items(root: Instance, screen: Box): { Item }
	local items: { Item } = {}
	local function walk(thing: Instance, inside: { [any]: boolean }, clip: Box?)
		local gui = thing :: any
		if thing:IsA("ScreenGui") then
			if not gui.Enabled or thing.Name == "TouchGui" then
				return
			end
		elseif thing:IsA("GuiObject") then
			if not gui.Visible then
				return
			end
			local function add(kind: "text" | "button", box: Box)
				local part = if clip then shared(box, clip) else box.w * box.h
				if part > 0 then
					table.insert(items, {
						name = thing:GetFullName():gsub("^.-PlayerGui%.", ""),
						kind = kind,
						box = box,
						cut = part < box.w * box.h * 0.99,
						inside = inside,
						id = thing,
						words = if kind == "text" then gui.Text else nil,
					})
				end
			end
			-- a button over most of the screen is the dark area that closes a window
			if thing:IsA("GuiButton") and gui.AbsoluteSize.X * gui.AbsoluteSize.Y < screen.w * screen.h * 0.6 then
				add("button", boxOf(gui))
			end
			if (thing:IsA("TextLabel") or thing:IsA("TextButton")) and gui.Text ~= "" and gui.TextTransparency < 1 then
				add("text", letters(gui))
			end
			if gui.ClipsDescendants then
				local box = boxOf(gui)
				if clip then
					local x, y = math.max(box.x, clip.x), math.max(box.y, clip.y)
					local right, low =
						math.min(box.x + box.w, clip.x + clip.w), math.min(box.y + box.h, clip.y + clip.h)
					box = { x = x, y = y, w = math.max(right - x, 0), h = math.max(low - y, 0) }
				end
				clip = box
			end
		end
		local deeper = table.clone(inside)
		deeper[thing] = true
		for _, child in thing:GetChildren() do
			walk(child, deeper, clip)
		end
	end
	walk(root, {}, nil)
	return items
end

-- Measured with screens that are always on: a disabled ScreenGui reports a wrong size
local function measure(playerGui: Instance, insets: Enum.ScreenInsets): Box
	local probe = Instance.new("ScreenGui")
	probe.ScreenInsets = insets
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	frame.Parent, probe.Parent = probe, playerGui
	task.wait()
	task.wait()
	local box = boxOf(frame)
	probe:Destroy()
	return box
end

function UiCheck.screen(playerGui: Instance): (Screen, Box)
	local full = measure(playerGui, Enum.ScreenInsets.None)
	local taken = {}
	local free = game:GetService("GuiService").TopbarInset
	if free.Min.X > 0 then
		table.insert(
			taken,
			{ name = "Roblox's buttons", box = { x = full.x, y = full.y, w = free.Min.X, h = free.Max.Y } }
		)
	end
	local hands: { [string]: string } =
		{ JumpButton = "jump button", ThumbstickStart = "stick", ThumbstickFrame = "stick" }
	local touch = playerGui:FindFirstChild("TouchGui")
	for name, say in hands do
		local thing: any = touch and touch:FindFirstChild(name, true)
		if thing and thing.Visible then
			table.insert(taken, { name = say, box = boxOf(thing) })
		end
	end
	return { safe = measure(playerGui, Enum.ScreenInsets.DeviceSafeInsets), taken = taken }, full
end

function UiCheck.report(playerGui: Instance): string
	local screen, full = UiCheck.screen(playerGui)
	local items = UiCheck.items(playerGui, full)
	local lines = { `UiCheck: {#items} texts and buttons on {math.round(full.w)} x {math.round(full.h)}` }
	for _, f in UiCheck.judge(items, screen) do
		table.insert(lines, `{f.rule}: {f.name} ({f.more})`)
	end
	if #lines == 1 then
		table.insert(lines, "nothing found")
	end
	return table.concat(lines, "\n")
end

return UiCheck
