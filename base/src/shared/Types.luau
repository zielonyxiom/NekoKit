--!strict
-- ~ nekokit ~
--    /\_/\
--   ( o.o )    @Zielonyziomek
--    > ^ <     NekoKit
--   /|   |\    github.com/zielonyxiom/NekoKit
--  (_|   |_)
-- ~ ~ ~
-- Shared types. ProfileData must match Config.ProfileTemplate exactly.

export type Currencies = { Coins: number, Gems: number }

export type ProfileData = {
	Version: number,
	Currencies: Currencies,
	Stats: { Joins: number, PlaySeconds: number, FirstJoin: number },
	Settings: { Music: number, Sfx: number, ReduceMotion: boolean },
	Funnel: { Onboarding: number },
	Purchases: { Passes: { [string]: boolean }, Receipts: { string } },
	NextSerial: number,
	Systems: { [string]: any },
}

-- Public service results never throw across the boundary.
export type Result<T> = { ok: true, value: T } | { ok: false, err: string }

return nil
