--!strict
-- ~ nekokit ~
--       /\_____/\
--      (  o   o  )    @Zielonyziomek
--      (   =^=   )    NekoKit
--  -----uu-----uu---- github.com/zielonyxiom/NekoKit
-- ~ ~ ~
-- One place for every sound, played by name. Built from Roblox's audio objects: AudioPlayer, AudioFader, AudioEmitter.
--
--	Sounds.setup({
--		coin = { ids = { "rbxassetid://1", "rbxassetid://2" }, volume = 0.6, most = 4 },
--		tree_fall = { ids = { "rbxassetid://3" }, far = 180 },
--		calm = { ids = { "rbxassetid://4" }, group = "Music", volume = 0.4 },
--	})
--	Sounds.play("coin")                       -- in the player's ears
--	Sounds.play("coin", 1.1)                  -- a little higher, for the fifth hit in a row
--	Sounds.at("tree_fall", position)          -- in the world
--	Sounds.music("calm")                      -- fades over from the old track, nil stops it
--	Sounds.volume("Music", 0.6)               -- for the settings menu: Master, Music, Sfx, Ambience
--	print(table.concat(Sounds.missing(), ", "))  -- a few seconds after the start: names that are still not loaded
--	Sounds.duck(0.4, 2)                       -- music down to 40% for 2 seconds, for a warning
--
-- Never the same variant twice in a row, a slightly different speed each time, a limit per kind, and nothing far away is started.
-- Which sounds a game needs and where to get them: guide 43. An older game with Sound and SoundGroup stays with those.

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = {}
export type Def = {
	ids: { string },
	volume: number?, -- 0.5
	group: string?, -- Sfx
	most: number?, -- at the same time, 5
	vary: number?, -- speed up or down by this share, 0.06
	far: number?, -- studs until it is silent, 120
}

local GROUPS = { "Music", "Sfx", "Ambience" }
local defs: { [string]: Def } = {}
local faders: { [string]: AudioFader } = {}
local root: Folder? = nil
local lastPick: { [string]: number } = {}
local playing: { [string]: number } = {}
local held: { [string]: { AudioPlayer } } = {}
local told: { [string]: boolean } = {}
local track: { name: string, player: AudioPlayer, fader: AudioFader }? = nil
local ducks = 0

local function make(class: string, parent: Instance, props: { [string]: any }?): any
	local thing = Instance.new(class)
	for key, value in props or {} do
		(thing :: any)[key] = value
	end
	thing.Parent = parent
	return thing
end

local function wire(from: Instance, to: Instance)
	make("Wire", to, { SourceInstance = from, TargetInstance = to })
end

-- Each group is a fader. World sounds come in through one listener per group, so the sliders work for them too
local function build(): Folder
	if root then
		return root
	end
	local folder: Folder = make("Folder", SoundService, { Name = "NekoSounds" })
	root = folder
	local ears = make("AudioDeviceOutput", folder, { Player = Players.LocalPlayer })
	local master = make("AudioFader", folder, { Name = "Master" })
	faders.Master = master
	wire(master, ears)
	for _, name in GROUPS do
		local duck = make("AudioFader", folder, { Name = name .. "Duck" })
		local fader = make("AudioFader", folder, { Name = name })
		faders[name], faders[name .. "Duck"] = fader, duck
		wire(fader, duck)
		wire(duck, master)
	end
	-- the camera can be replaced, and then its listeners are gone
	local function follow()
		local camera = workspace.CurrentCamera
		if not camera or camera:FindFirstChild("NekoSfx") then
			return
		end
		for _, name in GROUPS do
			local group = "Neko" .. name
			wire(make("AudioListener", camera, { Name = group, AudioInteractionGroup = group }), faders[name])
		end
	end
	follow()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(follow)
	return folder
end

-- Roblox unloads a sound that nothing holds, and the next one starts a quarter second late. So one silent copy of each
-- variant stays, without a wire, and nobody hears it. Not for music: long files, and a late start hides in the fade
local function hold(name: string, def: Def)
	for _, player in held[name] or {} do
		player:Destroy()
	end
	held[name] = {}
	if def.group == "Music" then
		return
	end
	for _, id in def.ids do
		table.insert(held[name], make("AudioPlayer", build(), { Name = `Hold_{name}`, Asset = id }))
	end
end

function Sounds.setup(list: { [string]: Def })
	build()
	for name, def in list do
		assert(#def.ids > 0, `[Sounds] {name} has no ids`)
		assert(faders[def.group or "Sfx"], `[Sounds] {name}: unknown group {def.group}`)
		defs[name] = def
		hold(name, def)
	end
end

-- Names with at least one variant that is not loaded. Wrong id, no permission, or simply too early
function Sounds.missing(): { string }
	local out: { string } = {}
	for name, players in held do
		for _, player in players do
			if not player.IsReady then
				table.insert(out, name)
				break
			end
		end
	end
	table.sort(out)
	return out
end

local function find(name: string): Def?
	local def = defs[name]
	if not def and not told[name] then
		told[name] = true
		warn(`[Sounds] '{name}' is not in the list`)
	end
	return def
end

-- Which variant: never the one from last time
local function variant(name: string, def: Def): string
	local n = #def.ids
	local last = lastPick[name]
	local i = if last and n > 1 then (last + math.random(1, n - 1) - 1) % n + 1 else math.random(1, n)
	lastPick[name] = i
	return def.ids[i]
end

local function start(
	name: string,
	def: Def,
	parent: Instance,
	to: Instance,
	pitch: number?,
	over: () -> ()
): AudioPlayer
	local vary = def.vary or 0.06
	local player: AudioPlayer = make("AudioPlayer", parent, {
		Asset = variant(name, def),
		Volume = def.volume or 0.5,
		PlaybackSpeed = (pitch or 1) * (1 + (math.random() * 2 - 1) * vary),
	})
	wire(player, to)
	playing[name] = (playing[name] or 0) + 1
	local done = false
	local function finish()
		if not done then
			done = true
			playing[name] -= 1
			over()
		end
	end
	player.Ended:Connect(finish)
	task.delay(20, function()
		if not player.IsReady then -- it never loaded. Without this it would block its kind forever
			finish()
		end
	end)
	player:Play()
	return player
end

local function free(name: string, def: Def): boolean
	return (playing[name] or 0) < (def.most or 5)
end

function Sounds.play(name: string, pitch: number?)
	local def = find(name)
	if not def or not free(name, def) then
		return
	end
	local holder = make("Folder", build(), { Name = name })
	start(name, def, holder, faders[def.group or "Sfx"], pitch, function()
		holder:Destroy()
	end)
end

function Sounds.at(name: string, position: Vector3, pitch: number?)
	local def = find(name)
	local camera = workspace.CurrentCamera
	local far = def and def.far or 120
	if not def or not camera or not free(name, def) or (camera.CFrame.Position - position).Magnitude > far then
		return
	end
	local spot = make("Attachment", workspace.Terrain, { Name = name, WorldPosition = position })
	local emitter: AudioEmitter = make("AudioEmitter", spot, { AudioInteractionGroup = "Neko" .. (def.group or "Sfx") })
	emitter:SetDistanceAttenuation({ [0] = 1, [far * 0.1] = 1, [far * 0.35] = 0.4, [far] = 0 })
	start(name, def, spot, emitter, pitch, function()
		spot:Destroy()
	end)
end

local function fade(fader: AudioFader, to: number, seconds: number): Tween
	local tween = TweenService:Create(fader, TweenInfo.new(seconds, Enum.EasingStyle.Sine), { Volume = to })
	tween:Play()
	return tween
end

function Sounds.music(name: string?, seconds: number?)
	if track and track.name == name then
		return
	end
	local time = seconds or 2
	local old = track
	track = nil
	if old then
		fade(old.fader, 0, time).Completed:Once(function()
			old.player:Destroy()
			old.fader:Destroy()
		end)
	end
	local def = name and find(name)
	if not name or not def then
		return
	end
	local fader: AudioFader = make("AudioFader", build(), { Name = name, Volume = 0 })
	wire(fader, faders[def.group or "Music"])
	local player: AudioPlayer =
		make("AudioPlayer", fader, { Asset = variant(name, def), Volume = def.volume or 0.4, Looping = true })
	wire(player, fader)
	player:Play()
	track = { name = name, player = player, fader = fader }
	fade(fader, 1, time)
end

function Sounds.volume(group: string, value: number)
	build()
	local fader = faders[group]
	if fader then
		fader.Volume = math.clamp(value, 0, 1)
	end
end

function Sounds.duck(to: number, seconds: number)
	build()
	ducks += 1
	local mine = ducks
	fade(faders.MusicDuck, to, 0.15)
	task.delay(seconds, function()
		if mine == ducks then -- a newer warning keeps the music down
			fade(faders.MusicDuck, 1, 0.8)
		end
	end)
end

return Sounds
