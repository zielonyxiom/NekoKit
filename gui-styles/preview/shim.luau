-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
local function tag(t, k, m)
	m = m or {}
	m.__index = m
	m.k = k
	return setmetatable(t, m)
end
local C3 = {}
C3.__index = function(s, k)
	return rawget(s, string.lower(k)) or C3["_" .. k]
end
local Color3 = {
	new = function(r, g, b)
		return setmetatable({ k = "c", r = r or 0, g = g or 0, b = b or 0 }, C3)
	end,
}
function C3._Lerp(a, b, t)
	return Color3.new(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t)
end
Color3.fromHex = function(h)
	assert(#h == 6, "hex " .. tostring(h))
	return Color3.new(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255)
end
Color3.fromRGB = function(r, g, b)
	return Color3.new(r / 255, g / 255, b / 255)
end
local UDim = {
	new = function(s, o)
		return { k = "u", s = s, o = o, Scale = s, Offset = o }
	end,
}
local U2 = {}
U2.__add = function(a, b)
	return setmetatable({ k = "u2", xs = a.xs + b.xs, xo = a.xo + b.xo, ys = a.ys + b.ys, yo = a.yo + b.yo }, U2)
end
U2.__sub = function(a, b)
	return setmetatable({ k = "u2", xs = a.xs - b.xs, xo = a.xo - b.xo, ys = a.ys - b.ys, yo = a.yo - b.yo }, U2)
end
U2.__index = function(s, k)
	if k == "X" then
		return UDim.new(s.xs, s.xo)
	elseif k == "Y" then
		return UDim.new(s.ys, s.yo)
	end
end
local UDim2 = {
	new = function(a, b, c, d)
		return setmetatable({ k = "u2", xs = a or 0, xo = b or 0, ys = c or 0, yo = d or 0 }, U2)
	end,
}
UDim2.fromOffset = function(x, y)
	assert(type(x) == "number" and type(y) == "number")
	return UDim2.new(0, x, 0, y)
end
UDim2.fromScale = function(x, y)
	return UDim2.new(x, 0, y, 0)
end
local V2 = {
	__eq = function(a, b)
		return a.x == b.x and a.y == b.y
	end,
}
local Vector2 = {
	new = function(x, y)
		return setmetatable({ k = "v", X = x, Y = y, x = x, y = y }, V2)
	end,
}
V2.__add = function(a, b)
	return Vector2.new(a.x + b.x, a.y + b.y)
end
V2.__sub = function(a, b)
	return Vector2.new(a.x - b.x, a.y - b.y)
end
V2.__mul = function(a, b)
	if type(a) == "number" then
		a, b = b, a
	end
	return if type(b) == "number" then Vector2.new(a.x * b, a.y * b) else Vector2.new(a.x * b.x, a.y * b.y)
end
V2.__div = function(a, b)
	return if type(b) == "number" then Vector2.new(a.x / b, a.y / b) else Vector2.new(a.x / b.x, a.y / b.y)
end
V2.__unm = function(a)
	return Vector2.new(-a.x, -a.y)
end
V2.__index = function(a, k)
	local long = math.sqrt(rawget(a, "x") ^ 2 + rawget(a, "y") ^ 2)
	if k == "Magnitude" then
		return long
	elseif k == "Unit" then
		return Vector2.new(a.x / long, a.y / long)
	end
	return nil
end
Vector2.zero = Vector2.new(0, 0)
Vector2.one = Vector2.new(1, 1)
local Rect = {
	new = function(a, b, c, d)
		return { k = "r", a = a, b = b, c = c, d = d }
	end,
}
local KEYS = { Time = "t", Value = "v", Keypoints = "keys" } -- the long names Roblox has for the short ones here
local KEY = {
	__index = function(a, name)
		return KEYS[name] and (rawget(a, KEYS[name]) or name == "Value" and rawget(a, "c"))
	end,
}
local ColorSequenceKeypoint = {
	new = function(t, c)
		return setmetatable({ t = t, c = c }, KEY)
	end,
}
local NumberSequenceKeypoint = {
	new = function(t, v)
		return setmetatable({ t = t, v = v }, KEY)
	end,
}
local ColorSequence = {
	new = function(k, b)
		if b then
			k = { ColorSequenceKeypoint.new(0, k), ColorSequenceKeypoint.new(1, b) }
		end
		assert(#k >= 2 and k[1].t == 0 and k[#k].t == 1)
		return setmetatable({ k = "cs", keys = k }, KEY)
	end,
}
local NumberSequence = {
	new = function(k, b)
		if b then
			k = { NumberSequenceKeypoint.new(0, k), NumberSequenceKeypoint.new(1, b) }
		end
		assert(#k >= 2)
		return setmetatable({ k = "ns", keys = k }, KEY)
	end,
}
local Font = {
	new = function(f, w, s)
		return { k = "f", f = f, w = w.Name, s = s and s.Name or "Normal" }
	end,
}
local Enum = setmetatable({}, {
	__index = function(_, a)
		return setmetatable({}, {
			__index = function(_, b)
				return { k = "e", Name = b }
			end,
		})
	end,
})
local GUI = { Frame = 1, TextLabel = 1, TextButton = 1, ImageLabel = 1, ScrollingFrame = 1, TextBox = 1 }
local IM = {}
local M = {}
function M.IsA(s, c)
	return s._c == c or (c == "GuiObject" and GUI[s._c] == 1)
end
function M.SetAttribute(s, k, v)
	s._a[k] = v
end
function M.GetAttribute(s, k)
	return s._a[k]
end
function M.GetChildren(s)
	return table.clone(s._ch)
end
function M.GetDescendants(s)
	local o = {}
	local function g(x)
		for _, c in x._ch do
			table.insert(o, c)
			g(c)
		end
	end
	g(s)
	return o
end
function M.FindFirstChild(s, n)
	for _, c in s._ch do
		if c._p.Name == n then
			return c
		end
	end
end
function M.FindFirstChildOfClass(s, n)
	for _, c in s._ch do
		if c._c == n then
			return c
		end
	end
end
function M.Destroy(s)
	IM.__newindex(s, "Parent", nil)
end
IM.__index = function(s, k)
	if M[k] then
		return M[k]
	end
	local v = s._p[k]
	if v ~= nil then
		return v
	end
	if k == "Parent" then
		return nil
	end
	if k == "AnchorPoint" then
		return Vector2.zero
	end
	local c = M.FindFirstChild(s, k)
	if c then
		return c
	end
	error(s._c .. "." .. tostring(k) .. " missing")
end
IM.__newindex = function(s, k, v)
	if k == "Parent" then
		local o = s._p.Parent
		if o then
			table.remove(o._ch, table.find(o._ch, s))
		end
		s._p.Parent = v
		if v then
			table.insert(v._ch, s)
		end
	else
		s._p[k] = v
	end
end
local Instance = {
	new = function(c)
		return setmetatable({ _c = c, _p = { Name = c }, _a = {}, _ch = {} }, IM)
	end,
}
local function q(s)
	return '"' .. s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"'
end
local function j(v)
	local t = type(v)
	if t == "number" then
		return string.format("%.5g", v)
	elseif t == "string" then
		return q(v)
	elseif t == "boolean" then
		return tostring(v)
	end
	if #v > 0 then
		local o = {}
		for _, x in v do
			table.insert(o, j(x))
		end
		return "[" .. table.concat(o, ",") .. "]"
	end
	local o = {}
	for k, x in v do
		table.insert(o, q(tostring(k)) .. ":" .. j(x))
	end
	return "{" .. table.concat(o, ",") .. "}"
end
local function dump(i)
	local p = {}
	for k, v in i._p do
		if k ~= "Parent" then
			table.insert(p, q(k) .. ":" .. j(v))
		end
	end
	local c = {}
	for _, x in i._ch do
		table.insert(c, dump(x))
	end
	return '{"c":"'
		.. i._c
		.. '","a":'
		.. j(i._a)
		.. ',"p":{'
		.. table.concat(p, ",")
		.. '},"ch":['
		.. table.concat(c, ",")
		.. "]}"
end
local MODS = {}
local script = { Parent = setmetatable({}, {
	__index = function(_, k)
		return k
	end,
}) }
local function require(n)
	return MODS[n]
end
