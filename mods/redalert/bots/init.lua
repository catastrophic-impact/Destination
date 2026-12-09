-- Red Alert bots. The files share one table B (settings and the functions one file offers the others):
--   rock.lua     the thrown rock: flies at one target and can only hurt that one
--   sentry.lua   the sentry bot (mob), its two items, battery and looks
--   duty.lua     what it does: orders, targets, walking, charging
--   beam.lua     its teleport (fade out, move, fade in)
--   menu.lua     the sentry bot's window (owner only)
--   pad.lua      the charging pad block on the power network
--   station.lua  the Bot Station: builds and repairs bots
--   sentrycart.lua, cartmenu.lua  the Sentry Cart (the sentry riding rails as a red cart) and its window
local B = {
	S = core.get_translator("redalert"),
	SENTRY = "redalert:sentry",          -- the mob
	ITEM = "redalert:sentry_bot",        -- the bot as an item
	BROKEN = "redalert:sentry_bot_broken",
	PAD = "redalert:charge_pad",
	HEALTH = 40,
	DAMAGE = 2,           -- per rock
	ROCK_GAP = 0.5,       -- seconds between rocks
	ROCK_COST = 1,        -- power per rock
	RANGE = 20,           -- how far it sees and throws (nodes)
	WALK_PER_POWER = 5,   -- nodes walked for 1 power
	LOW = 0.25,           -- below this share of its battery it goes to a pad
	PAD_REACH = 48,       -- a pad this close counts, and it follows only this near one
	HEEL = 1.7,           -- walking speed while following (of the normal speed; speed grows about with its square)
	LEFT_BEHIND = 12,     -- following: farther than this from the owner it teleports
	STUCK = 3,            -- seconds without moving that count as stuck
	NO_NEARER = 10,       -- seconds without getting nearer to a fixed goal that count too
	STRIKES = 3,          -- this many times stuck within STRIKE_TIME seconds and it drops its order
	STRIKE_TIME = 60,
	FADE = 1.5,           -- seconds to fade out, and again to fade in
	PAD_RATE = 20,        -- most power per second into a bot
	PAD_HEAL = 1,         -- health per second on a pad
	KNOCK = 0.5,          -- knockback of a rock (1 = like an arrow)
	CENTRE = 0.15,        -- how close to the middle of a pad it must stand to charge
	CRAWL = 0.6,          -- walking speed with an empty battery (of the normal speed)
	bots = {},            -- what the Bot Station builds: { name, item, broken, parts, repair }
}
redalert.bots = B

local path = core.get_modpath("redalert") .. "/bots/"
for _, name in ipairs({ "rock", "sentry", "duty", "beam", "menu", "pad", "station", "cartmenu", "sentrycart" }) do
	assert(loadfile(path .. name .. ".lua"))(B)
end
