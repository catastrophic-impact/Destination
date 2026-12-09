-- Red Alert: a power system for redstone.
-- A network is the conductors that touch each other (power wire, batteries, generators, solar, machines; never plain blocks
-- or redstone wire) plus the consumers (doors, lamps, hoppers ...) that touch a conductor. Redstone only signals; acting costs
-- power (see "the gate"). A network runs on what its generators and solar generators make, plus its batteries (optional storage,
-- 500 power). When power is short, as many as fit run: doors and pistons first, then the other redstone things, hoppers and
-- station rails in a fixed order; grinders, furnaces and charging carts share what is left, taking turns, and keep their progress.
-- Wraps (listed in patches/MINECLONIA_CHANGES.md): mcl_redstone.get_power. Calls mcl_redstone.update_node.
if destination_features and not destination_features.enabled("redalert") then return end -- switched off for this world
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize

redalert = {}
redalert = {}
redalert.carts = {}   -- our cart entities by name (carts.lua); every place that handles carts by name must read this

-- I: what the internal files (network, supply, gate, step) share. Anything that is reassigned lives here, not in a local.
local I = {
	S = S, F = F, C = C,
	CAPACITY = 500,        -- power per battery
	GEN_RATE = 5,          -- most power per second from one generator
	SOLAR_RATE = 1,        -- power per second from a solar generator in daylight
	SOLAR_LIGHT = 12,      -- natural light needed (Mineclonia: 14 = full day)
	MAX_NET = 3000,        -- members per network
	REBUILD_EVERY = 20,
	hash = core.hash_node_position,
	get_node_or_nil = core.get_node_or_nil,
	UP = vector.new(0, 1, 0), DOWN = vector.new(0, -1, 0),
	sixdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) },
	member_map = {},   -- hash -> net: nets with an anchor (battery/generator/solar). Kept between periods (rebuilt when something changes, and every ~20 s per net).
	lazy_map = {},     -- hash -> net: nets without an anchor, built on demand and thrown away every period
	cur_nets = {},     -- the anchored nets
	dirty_all = true,  -- a node that matters was placed/removed: rebuild every net next period
	period = 0,
	owed = {},         -- hash -> switched on between two steps: pays at the next one
	prev_on = {},      -- hash -> was a consumer with a signal served in the previous step (to refresh it when that changes)
}
I.hdirs = { I.sixdirs[1], I.sixdirs[2], I.sixdirs[5], I.sixdirs[6] }

local modpath = core.get_modpath("redalert")
for _, file in ipairs({ "network", "supply", "gate", "step" }) do assert(loadfile(modpath .. "/" .. file .. ".lua"))(I) end

dofile(modpath .. "/wire.lua")
dofile(modpath .. "/wallwire.lua")
dofile(modpath .. "/machines.lua")
dofile(modpath .. "/autocrafter.lua")
dofile(modpath .. "/rails.lua")
dofile(modpath .. "/cartbattery.lua")
dofile(modpath .. "/powered.lua")
dofile(modpath .. "/poweredarmor.lua")
dofile(modpath .. "/scuba.lua")
dofile(modpath .. "/beams.lua")
dofile(modpath .. "/flashlight.lua")
dofile(modpath .. "/spotlight.lua")
dofile(modpath .. "/bows.lua")
dofile(modpath .. "/powerstation.lua")
dofile(modpath .. "/carts.lua")
dofile(modpath .. "/powerhopper.lua")
dofile(modpath .. "/frame.lua")
dofile(modpath .. "/cameras/init.lua")
dofile(modpath .. "/bots/init.lua")


-- for tests
redalert.step = I.step
function redalert.in_network(pos) return I.member_map[I.hash(pos)] ~= nil end
function redalert.charge_at(pos) local n = I.net_at(pos); return n.charge, n.alive, n.made, n.cost end
function redalert.stats_at(pos) return I.net_at(pos).stats end
dofile(modpath .. "/settings.lua")
