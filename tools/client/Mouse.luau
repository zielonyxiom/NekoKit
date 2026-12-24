--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- Frees the mouse while something waits for a click. In first person the camera script locks the mouse again every frame,
-- so a pop-up that opens by itself can't be answered on a PC. This runs right after the camera and wins.
-- Every free() needs its own release. When the last one is released, the camera script takes the mouse back.
--
--	local release = Mouse.free()      -- the pop-up opens
--	release()                         -- it closes. Calling it twice does no harm
--
--	Mouse.during(function()           -- a window that Roblox opens itself and that waits for the answer
--		GroupService:PromptJoinAsync(groupId)
--	end)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Mouse = {}
local NAME = "KitFreeMouse"
local waiting = 0

function Mouse.free(): () -> ()
	waiting += 1
	if waiting == 1 then
		RunService:BindToRenderStep(NAME, Enum.RenderPriority.Camera.Value + 5, function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end)
	end
	local done = false
	return function()
		if done then
			return
		end
		done = true
		waiting -= 1
		if waiting == 0 then
			RunService:UnbindFromRenderStep(NAME)
		end
	end
end

-- Only for calls that wait until the window is closed. If one comes back at once, use free() and release it
-- when the matching "closed" event fires.
function Mouse.during(call: () -> ()): (boolean, any)
	local release = Mouse.free()
	local ok, err = pcall(call)
	release()
	return ok, err
end

return Mouse
