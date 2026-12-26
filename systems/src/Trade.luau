--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- A trade between two players that can't be used to cheat. Any change takes both yes away, and nothing
-- can be changed quietly in the last second.
--
--	local trade = Trade.new(a.UserId, b.UserId, 5)
--	Trade.offer(trade, a.UserId, { sword = 1 })
--	Trade.accept(trade, a.UserId, true, seen)     -- seen: trade.version the client showed
--	if Trade.tick(trade, dt) == "done" then ... end
--
-- On "done": check on the server that both still own everything and have room, then change both bags in one go,
-- without waiting in between, and save both. If one check fails, nothing happens.

local Trade = {}
type Offer = { [string]: number }
export type State = {
	who: { number },
	offers: { Offer },
	yes: { boolean },
	version: number,
	pause: number,
	left: number,
	phase: "open" | "count" | "done" | "off",
}

function Trade.new(a: number, b: number, pause: number?): State
	return {
		who = { a, b },
		offers = { {}, {} },
		yes = { false, false },
		version = 1,
		pause = pause or 5,
		left = 0,
		phase = "open",
	}
end

local function side(trade: State, who: number): number?
	return if trade.phase == "done" or trade.phase == "off" then nil else table.find(trade.who, who)
end

function Trade.offer(trade: State, who: number, things: Offer): boolean
	local i = side(trade, who)
	if not i then
		return false
	end
	local clean: Offer, kinds = {}, 0
	for id, n in things do
		if type(id) ~= "string" or type(n) ~= "number" or n ~= n or n < 1 or n % 1 ~= 0 or n > 1e6 then
			return false
		end
		clean[id] = n
		kinds += 1
	end
	if kinds > 20 then
		return false
	end
	trade.offers[i] = clean
	trade.yes = { false, false }
	trade.version += 1
	trade.phase = "open"
	return true
end

-- A yes to an older offer doesn't count: the player saw something else
function Trade.accept(trade: State, who: number, yes: boolean, version: number): boolean
	local i = side(trade, who)
	if not i or version ~= trade.version then
		return false
	end
	trade.yes[i] = yes
	if trade.yes[1] and trade.yes[2] then
		trade.phase, trade.left = "count", trade.pause
	else
		trade.phase = "open"
	end
	return true
end

-- Somebody closed the window or left the game
function Trade.stop(trade: State)
	if trade.phase ~= "done" then
		trade.phase = "off"
	end
end

-- Says "done" exactly once
function Trade.tick(trade: State, dt: number): "done" | nil
	if trade.phase == "count" then
		trade.left -= dt
		if trade.left <= 0 then
			trade.phase = "done"
			return "done"
		end
	end
	return nil
end

return Trade
