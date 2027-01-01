--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
--[[
	Film: camera moves written as data, for trailers, Shorts and thumbnails. Runs on the client.

		Film.play({
			{ time = 3, from = { Vector3.new(0, 4, 40), Vector3.new(0, 6, 0), 40 }, to = { Vector3.new(6, 3, 22), Vector3.new(0, 7, 0), 32 } },
			{ time = 2, frame = workspace.Boss, side = Vector3.new(1, 0.2, 1), fill = 0.7, drift = 2 },
			{ time = 3.5, path = { muzzle, Vector3.new(8, 3, -200), boss }, thing = bullet, floor = 2 },
			{ time = 6, eye = head, looks = { { 0, Vector3.new(-40, 2, -300), 16 }, { 1.2, deer, 9 }, { 2, deer, 9 }, { 4, boss, 4 } } },
		})

	A point is { camera position, look at, field of view }. A `frame` shot measures the thing and fills the picture with it.
	`path` flies with `thing` along a curve, `around` turns the camera about it. `looks` is the view through a scope: it
	searches, rests on something, goes on, and locks on the last one. Both are calculated in Shots.luau.
	It draws after the game's own camera, gives the view back at the end, and hides the UI if `hideUi` isn't false.
	Meant for Studio and the owner. Check one still of every shot before you record.
]]
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shots = require(script.Parent.Shots)

export type Point = { any } -- { Vector3, Vector3, number }
export type Shot = {
	time: number,
	from: Point?,
	to: Point?,
	frame: Instance?, -- Model or BasePart
	side: Vector3?, -- from where, in the thing's own directions: +X its right, -Z its front
	fill: number?, -- how much of the picture's height it fills, 0.1 to 1
	fov: number?,
	drift: number?, -- studs the camera slides sideways during the shot
	linear: boolean?, -- no slow start and end
	path: { Vector3 }?, -- flying with something
	thing: PVInstance?, -- it is moved along the path, its front first
	pace: ((t: number) -> number)?, -- how far it is at each moment, 0 to 1. Normal: a bullet, slow, fast, a breath before the hit
	around: { { number } }?, -- { moment 0 to 1, turn in degrees, distance, height, field of view }
	floor: number?, -- the camera stays above it
	eye: Vector3?, -- looking through a scope
	looks: { { any } }?, -- { second, place or model, field of view }
	sway: number?, -- 1 is a normal hand, 0 a tripod
}

local Film = {}
local BIND = "PrepkitFilm"
local running = false

local function box(thing: Instance): (CFrame, Vector3)
	if thing:IsA("Model") then
		return thing:GetBoundingBox()
	end
	assert(thing:IsA("BasePart"), "[Film] frame needs a Model or a part")
	return (thing :: BasePart).CFrame, (thing :: BasePart).Size
end

local function pointsOf(shot: Shot): (Point, Point)
	local thing = shot.frame
	if not thing then
		assert(shot.from, "[Film] a shot needs `from` or `frame`")
		local first = shot.from :: Point
		return first, shot.to or first
	end
	local cf, size = box(thing)
	local fov = shot.fov or 35
	local view = workspace.CurrentCamera.ViewportSize
	-- far enough that the whole thing fits, whatever way it is turned
	local wide = math.max(size.X, size.Z)
	local tan = math.tan(math.rad(fov) / 2)
	local need = math.max(size.Y / (2 * tan), wide / (2 * tan * math.max(0.1, view.X / math.max(1, view.Y))))
	local away = need / math.clamp(shot.fill or 0.7, 0.1, 1) + wide / 2
	local dir = cf:VectorToWorldSpace(shot.side or Vector3.new(0.5, 0.1, -1)).Unit
	local at = cf.Position + dir * away
	local across = CFrame.lookAt(at, cf.Position).RightVector * (shot.drift or 0) / 2
	return { at - across, cf.Position, fov }, { at + across, cf.Position, fov }
end

local function middle(place: any): Vector3
	return if typeof(place) == "Vector3" then place else box(place).Position
end

-- What the camera does at each moment of a shot, t from 0 to 1
local function mover(shot: Shot): (t: number) -> (CFrame, number)
	if shot.path then
		local way, pace = Shots.way(shot.path), shot.pace or Shots.bullet
		return function(t)
			local camera, view, at = Shots.flight(shot :: any, way, pace(t), t)
			if shot.thing then
				shot.thing:PivotTo(at)
			end
			return camera, view
		end
	elseif shot.looks then
		assert(shot.eye, "[Film] `looks` needs `eye`, the place of the camera")
		return function(t)
			return Shots.look(shot :: any, t * shot.time, middle)
		end
	end
	local a, b = pointsOf(shot)
	return function(t)
		local u = if shot.linear then t else t * t * (3 - 2 * t)
		local f0, f1 = a[3] or 70, b[3] or a[3] or 70
		return CFrame.lookAt((a[1] :: Vector3):Lerp(b[1], u), (a[2] :: Vector3):Lerp(b[2], u)), f0 + (f1 - f0) * u
	end
end

-- Plays the shots one after the other and returns when they are over. Returns false if a film is already running.
function Film.play(shots: { Shot }, options: { hideUi: boolean?, wait: number? }?): boolean
	if running then
		return false
	end
	running = true
	local camera = workspace.CurrentCamera
	local oldType, oldView, oldFrame = camera.CameraType, camera.FieldOfView, camera.CFrame
	local hidden: { ScreenGui } = {}
	local touchControls = GuiService.TouchControlsEnabled
	if not options or options.hideUi ~= false then
		local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, screen in if gui then gui:GetChildren() else {} do
			if screen:IsA("ScreenGui") and screen.Enabled then
				screen.Enabled = false
				table.insert(hidden, screen)
			end
		end
		GuiService.TouchControlsEnabled = false
	end

	local ok, err = pcall(function()
		task.wait(if options then options.wait or 0 else 0)
		camera.CameraType = Enum.CameraType.Scriptable
		for _, shot in shots do
			local see = mover(shot)
			local length, start = math.max(shot.time, 1 / 60), os.clock()
			local over = false
			local function draw()
				local t = math.min(1, (os.clock() - start) / length)
				camera.CFrame, camera.FieldOfView = see(t)
				over = t >= 1
			end
			RunService:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, draw)
			repeat
				RunService.Heartbeat:Wait()
			until over
			RunService:UnbindFromRenderStep(BIND)
		end
	end)

	pcall(RunService.UnbindFromRenderStep, RunService, BIND)
	camera.CameraType, camera.FieldOfView, camera.CFrame = oldType, oldView, oldFrame
	for _, screen in hidden do
		screen.Enabled = true
	end
	GuiService.TouchControlsEnabled = touchControls
	running = false
	if not ok then
		warn("[Film]", err)
	end
	return ok
end

return Film
