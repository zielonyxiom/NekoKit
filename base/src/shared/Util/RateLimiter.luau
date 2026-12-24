--!strict
-- ~ prepkit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     Roblox Prepkit
--   /|   |\    github.com/zielonyxiom/roblox-prepkit
--  (_|   |_)
-- ~ ~ ~
--[[
	Token bucket per key (usually a Player or userId).

		local limiter = RateLimiter.new(5, 2) -- burst 5, refill 2 tokens per second
		if not limiter:take(player) then return end

	Call `forget(key)` on PlayerRemoving so the table never grows.
	`now` is injectable so tests are deterministic.
]]

export type RateLimiter = {
	take: (self: RateLimiter, key: any, cost: number?) -> boolean,
	forget: (self: RateLimiter, key: any) -> (),
}

type Bucket = { tokens: number, at: number }

local RateLimiter = {}

function RateLimiter.new(burst: number, perSecond: number, now: (() -> number)?): RateLimiter
	assert(burst > 0 and perSecond > 0, "RateLimiter needs positive burst and rate")
	local clock = now or os.clock
	local buckets: { [any]: Bucket } = {}

	local self = {} :: RateLimiter

	function self.take(_: RateLimiter, key: any, cost: number?): boolean
		local price = cost or 1
		local t = clock()
		local bucket = buckets[key]
		if not bucket then
			bucket = { tokens = burst, at = t }
			buckets[key] = bucket
		end
		bucket.tokens = math.min(burst, bucket.tokens + (t - bucket.at) * perSecond)
		bucket.at = t
		if bucket.tokens < price then
			return false
		end
		bucket.tokens -= price
		return true
	end

	function self.forget(_: RateLimiter, key: any)
		buckets[key] = nil
	end

	return self
end

return table.freeze(RateLimiter)
