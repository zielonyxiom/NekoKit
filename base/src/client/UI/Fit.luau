--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	Fit: one size factor for every screen, so nothing overlaps when a phone makes one part smaller.
	1 on a 1080p screen, never smaller than 0.7: words must stay readable on a phone.

		create("UIScale")({ Scale = Fit() })     -- inside a component
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))

return function(): () -> number
	local scale = Vide.source(1)
	local camera = workspace.CurrentCamera
	local function fit()
		scale(math.clamp(camera.ViewportSize.Y / 1080, 0.7, 2))
	end
	fit()
	local resized = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	Vide.cleanup(function()
		resized:Disconnect()
	end)
	return scale
end
