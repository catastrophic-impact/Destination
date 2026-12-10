-- Red Alert bots and the sentry's weapon. The files share one table B (settings and the functions one file offers the others):
--   rock.lua       the thrown rock: flies at one target and can only hurt that one
--   cartmenu.lua   the window of the Sentry Cart and Sentry Bot
--   sentrycart.lua the Sentry Cart and Sentry Bot
--   station.lua    the Bot Station: builds the bots (the forester, farmer and mining ones are registered beside their carts)
local B = {
	S = core.get_translator("redalert"),
	DAMAGE = 2,           -- per rock
	ROCK_GAP = 0.5,       -- seconds between rocks
	ROCK_COST = 1,        -- power per rock
	RANGE = 20,           -- how far it sees and throws (nodes)
	KNOCK = 0.5,          -- knockback of a rock (1 = like an arrow)
	bots = {},            -- what the Bot Station builds: { name, item, shape }
}
redalert.bots = B

local path = core.get_modpath("redalert") .. "/bots/"
for _, name in ipairs({ "rock", "cartmenu", "sentrycart", "station" }) do
	assert(loadfile(path .. name .. ".lua"))(B)
end
