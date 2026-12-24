--!strict
-- ~ prepkit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    Roblox Prepkit
--  -----uu-----uu---- github.com/zielonyxiom/roblox-prepkit
-- ~ ~ ~
-- Decides what may be on screen. There is always exactly one thing that has the player's attention, and this list says
-- what else may stay next to it. Everything asks here before it shows itself, nothing decides alone.

local Stage = {}
export type Focus = "Title" | "Cutscene" | "Menu" | "Dialog" | "Vehicle" | "News" | "Work" | "Prompt" | "Free"

-- CHANGE THIS TABLE PER GAME. Left: what has the player's attention. Right: what may stay next to it.
local ALLOWED: { [string]: { [string]: boolean } } = {
	Title = {},
	Cutscene = {},
	Menu = {},
	Dialog = { Health = true },
	Vehicle = { Health = true, Goals = true, Map = true, News = true },
	News = { Health = true, Goals = true, News = true, Prompt = true },
	Work = { Health = true, Goals = true, Money = true },
	Prompt = { Health = true, Goals = true, Money = true, Prompt = true },
	Free = { Health = true, Goals = true, Money = true, Prompt = true, Map = true, News = true, Marker = true },
}
local focus: Focus = "Free"
local since = os.clock()

function Stage.set(new: Focus)
	if new ~= focus then
		focus, since = new, os.clock()
	end
end

function Stage.now(): (Focus, number)
	return focus, os.clock() - since
end

function Stage.ok(what: string): boolean
	return ALLOWED[focus][what] == true
end

return Stage
