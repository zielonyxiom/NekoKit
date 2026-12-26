--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
--[[
	SystemsService: remembers what the ready systems (src/shared/Systems) know about each player.

		local state = SystemsService:State(player, "Daily", Daily.new)   -- a copy you may change, or nil while data is loading
		local answer, day = Daily.claim(state, os.time(), 7)
		if answer == "ok" then
			SystemsService:Save(player, "Daily", state)                  -- saved, and the player's own client can watch it
		end

	Never wait (task.wait, network, saving) between State and Save, or two clicks can both win.
	The client reads it with DataController:Watch({ "Systems", "Daily" }, fn).
]]
local DataService = require(script.Parent.DataService)

local SystemsService = { Name = "SystemsService", Priority = 60 }

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = copy(v)
	end
	return out
end

function SystemsService.State(_self: any, player: Player, name: string, fresh: () -> any): any
	local data = DataService:Get(player) :: any
	if not data then
		return nil
	end
	local all = data.Systems
	if all and all[name] ~= nil then
		return copy(all[name])
	end
	return fresh()
end

function SystemsService.Save(_self: any, player: Player, name: string, state: any): boolean
	return DataService:Set(player, { "Systems", name }, copy(state))
end

return SystemsService
