-- The Red Alert bot and its station. The files share one table B (settings and the functions one file offers the others):
--   look.lua        the robot's model, float, facing and arm
--   motion.lua      how it moves: whole moves into a cell, turn, work, turn, set off
--   state.lua       the charger scan and the status line
--   pad.lua         the Charging Pad (kept for drones)
--   path.lua        one bot per rail path
--   bot.lua         the bot itself: tool slot decides the job, window, loot job, unloading at stations
--   forestry.lua    axe job          farming.lua  hoe job          mining.lua  pickaxe job
--   sentry.lua      bow job and its bolt          sentrymenu.lua   the window of an armed bot
--   station.lua     the Bot Station: builds the bots
local B = {
	S = core.get_translator("redalert"),
	-- per weapon: damage per bolt, seconds between bolts, knockback of a bolt (1 = like an arrow)
	WEAPONS = { bow = { damage = 4, gap = 1.0, knock = 0.5 }, crossbow = { damage = 6, gap = 1.8, knock = 1 } },
	COST = 1,             -- power per bolt
	RANGE = 20,           -- how far it sees and shoots (nodes)
	bots = {},            -- what the Bot Station builds: { name, item }
}
redalert.bots = B

local path = core.get_modpath("redalert") .. "/bots/"
for _, name in ipairs({ "look", "motion", "state", "drive", "path", "pad", "bot", "forestry", "farming", "mining", "sentry", "sentrymenu", "station" }) do
	assert(loadfile(path .. name .. ".lua"))(B)
end
