--!strict
-- ~ nekokit ~
--   /\_/\ ________
--  ( o.o )        \_/     @Zielonyziomek
--   \_=_/  ______  \      NekoKit
--     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Run from base/: lune run ../tests/uicheck.luau
-- UiCheck must name each fault once and stay silent on a clean screen. The objects are plain tables that answer like Roblox's.
local UiCheck = require("../tools/studio/UiCheck")

local KIN = {
	ScreenGui = {},
	Frame = { GuiObject = true },
	TextLabel = { GuiObject = true },
	TextButton = { GuiObject = true, GuiButton = true },
}

local function make(class: string, name: string, box: { number }, props: { [string]: any }?, children: { any }?): any
	local thing: any = {
		Name = name,
		Visible = true,
		Enabled = true,
		ClipsDescendants = false,
		Text = "",
		TextTransparency = 0,
		TextXAlignment = { Name = "Center" },
		TextYAlignment = { Name = "Center" },
		AbsolutePosition = { X = box[1], Y = box[2] },
		AbsoluteSize = { X = box[3], Y = box[4] },
		TextBounds = { X = box[3], Y = box[4] },
	}
	for key, value in props or {} do
		thing[key] = value
	end
	function thing.IsA(_: any, what: string): boolean
		return what == class or (KIN :: any)[class][what] == true
	end
	function thing.GetFullName(_: any): string
		return "Players.Me.PlayerGui." .. name
	end
	function thing.GetChildren(_: any): { any }
		return children or {}
	end
	return thing
end

local FULL = { x = 0, y = 0, w = 844, h = 390 }
local SCREEN = {
	safe = { x = 47, y = 0, w = 750, h = 390 },
	taken = {
		{ name = "Roblox's buttons", box = { x = 0, y = 0, w = 208, h = 58 } },
		{ name = "jump button", box = { x = 700, y = 280, w = 90, h = 90 } },
	},
}
local function look(children: { any }): string
	local root = make("Frame", "Root", { 0, 0, 844, 390 }, nil, children)
	local lines = {}
	for _, f in UiCheck.judge(UiCheck.items(root, FULL), SCREEN) do
		table.insert(lines, `{f.rule} {f.name} {f.more}`)
	end
	return table.concat(lines, "; ")
end
local function same(got: string, want: string)
	assert(got == want, `expected "{want}", got "{got}"`)
end

-- clean: a button with its own text, beside another one, on a dark area that closes the window
same(
	look({
		make("TextButton", "Dark", { 0, 0, 844, 390 }),
		make(
			"TextButton",
			"Buy",
			{ 300, 100, 100, 40 },
			{ Text = "Buy" },
			{ make("TextLabel", "Price", { 310, 105, 20, 10 }) }
		),
		make("TextButton", "Close", { 401, 100, 40, 40 }),
	}),
	""
)
same(look({ make("TextButton", "A", { 30, 100, 60, 40 }) }), "outside A by 17")
same(look({ make("TextButton", "A", { 100, 20, 60, 60 }) }), "under A Roblox's buttons")
same(look({ make("TextLabel", "Coins", { 690, 300, 60, 20 }, { Text = "12" }) }), "under Coins jump button")
same(look({ make("TextButton", "X", { 400, 100, 60, 20 }) }), "small X 60 x 20")
same(
	look({
		make("TextLabel", "Name", { 400, 100, 60, 20 }, { Text = "Crystal Rainbow", TextBounds = { X = 60, Y = 4 } }),
		make("TextLabel", "Fine", { 500, 100, 60, 20 }, { Text = "Crystal", TextBounds = { X = 60, Y = 9 } }),
	}),
	"tiny Name 4 high"
)
local WORDS = {
	["30.000000000000004%"] = "30.000000000000004",
	["Costs 1000K"] = "1000K",
	["2500Qa!"] = "2500Qa",
	["1e+21"] = "1e+21",
	["nan coins"] = "nan",
	["Level nil"] = "nil",
	["+inf"] = "inf",
	["21.9K of 1,000,000"] = "",
	["1000 Kills in 2026"] = "",
	["Info for Nancy, x1.25"] = "",
	['<font color="#11000B">3</font>'] = "",
}
for words, piece in WORDS do
	local found = look({ make("TextLabel", "T", { 400, 100, 60, 20 }, { Text = words }) })
	same(found, if piece == "" then "" else `number T {piece}`)
end
same(
	look({ make("TextButton", "A", { 400, 100, 60, 60 }), make("TextButton", "B", { 440, 100, 60, 60 }) }),
	"overlap A B"
)
-- hidden things, switched off screens and empty texts don't count
same(
	look({
		make("Frame", "Hidden", { 0, 0, 10, 10 }, { Visible = false }, { make("TextButton", "A", { 0, 0, 5, 5 }) }),
		make("ScreenGui", "Off", { 0, 0, 10, 10 }, { Enabled = false }, { make("TextButton", "B", { 0, 0, 5, 5 }) }),
		make("TextLabel", "Empty", { 0, 0, 5, 5 }),
	}),
	""
)
-- a list: the row below the edge is hidden, the one that is cut in half is neither small nor outside
same(
	look({
		make("Frame", "List", { 300, 100, 200, 100 }, { ClipsDescendants = true }, {
			make("TextButton", "Row1", { 300, 110, 200, 40 }),
			make("TextButton", "Row2", { 300, 190, 200, 20 }),
			make("TextButton", "Row9", { 300, 380, 200, 40 }),
		}),
	}),
	""
)
print("UiCheck: 9 screens judged right")
