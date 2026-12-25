--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- World: the words over plants, pets and stands. Give a part the tag PatchSign and the attributes you need:
-- Left (seconds, with a clock), Stock (small and blue), Title, Level, Price, Count, Color (hex, for the title).
local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Motion = require(script.Parent.Motion)

local World = {}

local function clock(n: number): string
	return `{n // 60}m {n % 60}s Left`
end

local function sign(part: any, where: Instance)
	local g = Kit.new("BillboardGui", {
		Name = "Sign " .. part.Name,
		Adornee = part,
		StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 2, 0),
		MaxDistance = 90,
		ResetOnSpawn = false,
		LightInfluence = 0,
	})
	local all = Kit.box(g, { 0, 0, 260, 0 }, { Name = "All" })
	local y = 0
	local function line(name: string, size: number, fill: { string }?, write: ((any) -> string)?): any
		local value = part:GetAttribute(name)
		if value == nil then
			return nil
		end
		local text = if write then write(value) else tostring(value)
		local t = Kit.words(all, text, { 0, y, 260, size * 1.2 }, { Size = size, Fill = fill, Thick = 1.6 })
		t.Name = name
		y += size * 1.16
		return t
	end
	local left = line("Left", 24, nil, clock)
	line("Stock", 17, { "8CE0FF", "4CB4FF" })
	local color = part:GetAttribute("Color")
	line("Title", 25, if color then { color, color } else nil)
	line("Level", 18, { "8CE0FF", "4CB4FF" })
	line("Price", 26, Look.Text.Gold)
	line("Count", 16, { "D8FF9A", "A8F05A" }, function(v)
		return `[ {v} ]`
	end)
	g.Size = UDim2.fromOffset(260, y)
	g.StudsOffsetWorldSpace += Vector3.new(0, 1, 0)
	if left then
		Kit.picture(all, "Alarm", { 34, 1, 27, 27 }):SetAttribute("Rock", 1)
		task.spawn(function()
			local full = part:GetAttribute("Left")
			local n = full
			while part.Parent do
				task.wait(1)
				n = if n > 0 then n - 1 else full
				left.Text = clock(n)
			end
		end)
	end
	g.Parent = where
	Motion.pop(all, 0.4)
end

function World.start(where: Instance)
	local function add(part: any)
		sign(part, where)
	end
	for _, part in CollectionService:GetTagged("PatchSign") do
		task.spawn(add, part)
	end
	CollectionService:GetInstanceAddedSignal("PatchSign"):Connect(add)
end

return World
