--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- The best players of all servers, without running into the limits of the DataStore. Server only.
--
--	local board = Board.new({ store = DataStoreService:GetOrderedDataStore("Coins_1"), clock = os.clock, every = 60, top = 50 })
--	Board.set(board, player.UserId, coins)      -- as often as you like, it only remembers
--	Board.gone(board, player.UserId)            -- on leaving
--	local list = Board.step(board)              -- in a loop, once a second. A list when there is a new one: { { id, value, place } }
--
-- One call to the store per step, never a burst. Values are whole numbers from 0 to 2^53, more doesn't fit into the store.
-- Weekly board: put the week into the name, "Coins_w" .. math.floor(os.time() / 604800).

local Board = {}
export type Row = { id: number, value: number, place: number }
export type Setup = { store: any, clock: () -> number, every: number, top: number }
export type State = {
	setup: Setup,
	want: { [number]: number }, -- newest number
	sent: { [number]: number }, -- number the store has
	queue: { number },
	nextRead: number,
	rows: { Row },
}

function Board.new(setup: Setup): State
	return { setup = setup, want = {}, sent = {}, queue = {}, nextRead = 0, rows = {} }
end

function Board.set(state: State, id: number, value: number)
	if value ~= value then
		return
	end
	local whole = math.floor(math.clamp(value, 0, 2 ^ 53))
	if state.want[id] ~= whole then
		state.want[id] = whole
		if state.sent[id] ~= whole and not table.find(state.queue, id) then
			table.insert(state.queue, id)
		end
	end
end

-- The last number still gets written, then the player is forgotten
function Board.gone(state: State, id: number)
	if not table.find(state.queue, id) then
		state.want[id], state.sent[id] = nil, nil
	else
		state.sent[id] = -1 -- a mark: forget after writing
	end
end

local function read(state: State): { Row }?
	local ok, page = pcall(function()
		return state.setup.store:GetSortedAsync(false, state.setup.top):GetCurrentPage()
	end)
	if not ok then
		return nil
	end
	local rows: { Row } = {}
	for i, entry in page :: { any } do
		-- the same number is the same place
		local before = rows[i - 1]
		local place = if before and before.value == entry.value then before.place else i
		rows[i] = { id = tonumber(entry.key) or 0, value = entry.value, place = place }
	end
	state.rows = rows
	return rows
end

function Board.step(state: State): { Row }?
	local now = state.setup.clock()
	if now >= state.nextRead then
		state.nextRead = now + state.setup.every
		return read(state)
	end
	local id = table.remove(state.queue, 1)
	if id then
		local value = state.want[id]
		local leaving = state.sent[id] == -1
		local ok = pcall(function()
			state.setup.store:SetAsync(tostring(id), value)
		end)
		if not ok then
			table.insert(state.queue, id) -- again later, at the end of the line
		elseif leaving then
			state.want[id], state.sent[id] = nil, nil
		else
			state.sent[id] = value
			if state.want[id] ~= value and not table.find(state.queue, id) then
				table.insert(state.queue, id) -- it changed while we were writing
			end
		end
	end
	return nil
end

return Board
