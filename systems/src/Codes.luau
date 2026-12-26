--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Codes players type in. The list lives on the server only: in ReplicatedStorage everybody could read it.
--
--	local result, code = Codes.redeem(state, CODES, text, os.time())
--	if result == "ok" then give(CODES[code].reward) end
--
-- Limit how often a player may try (one try per second), so nobody guesses codes by machine.

local Codes = {}
export type Def = { reward: any, from: number?, to: number? }
export type State = { [string]: number }

-- "  Winter 26 " and "WINTER26" are the same code
function Codes.clean(text: string): string
	return string.upper((string.gsub(string.sub(text, 1, 64), "%s+", "")))
end

function Codes.redeem(
	state: State,
	defs: { [string]: Def },
	text: string,
	now: number
): ("ok" | "unknown" | "already" | "too_early" | "over", string)
	local code = Codes.clean(text)
	local def = defs[code]
	if not def then
		return "unknown", code
	elseif state[code] then
		return "already", code
	elseif def.from and now < def.from then
		return "too_early", code
	elseif def.to and now >= def.to then
		return "over", code
	end
	state[code] = now
	return "ok", code
end

return Codes
