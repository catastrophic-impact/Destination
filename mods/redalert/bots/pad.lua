-- Charging pad: a flat block on the power network. A sentry bot that is low or hurt walks onto the nearest free, powered pad within reach
-- of its post. The pad is a machine: 1 power per second while a bot is served, plus up to PAD_RATE into its battery; it heals PAD_HEAL.
local B = ...
local S = B.S
local hash = core.hash_node_position
local taken = {} -- hash of a pad -> the bot that walks to it or stands on it

local function holder(pos)
	local e = taken[hash(pos)]
	if e and e.object:is_valid() and not e.dead and e._ra_pad and vector.equals(e._ra_pad, pos) then return e end
	taken[hash(pos)] = nil
end

-- at_pad: close enough to step to the middle; on_pad: standing in the middle, the only place it charges
local function within(pos, pad, d) return math.abs(pos.x - pad.x) < d and math.abs(pos.z - pad.z) < d and math.abs(pos.y - pad.y) < 1.2 end
function B.at_pad(pos, pad) return within(pos, pad, 0.6) end
function B.on_pad(pos, pad) return within(pos, pad, B.CENTRE) end
function B.release(e)
	if e._ra_pad and taken[hash(e._ra_pad)] == e then taken[hash(e._ra_pad)] = nil end
	e._ra_pad = nil
end
function B.occupy(pad, e) taken[hash(pad)] = e end

local function usable(e, pos)
	if core.get_node(pos).name ~= B.PAD then return false end
	local h = holder(pos)
	if h and h ~= e then return false end
	local _, alive = redalert.charge_at(pos)
	return alive == true
end

-- the pad this bot goes to (kept until it stops being usable); nil when there is none
function B.seek_pad(e, dtime)
	e._ra_padlook = (e._ra_padlook or 0) - dtime
	if e._ra_pad and core.get_node(e._ra_pad).name ~= B.PAD then B.release(e); e._ra_padlook = 0 end -- the pad was taken away
	if e._ra_padlook > 0 then return e._ra_pad end
	e._ra_padlook = 2
	if e._ra_pad and usable(e, e._ra_pad) then return e._ra_pad end
	B.release(e)
	local post, r = e._ra_post, B.PAD_REACH
	local found = core.find_nodes_in_area(vector.offset(post, -r, -8, -r), vector.offset(post, r, 8, r), B.PAD)
	local here = e.object:get_pos()
	table.sort(found, function(a, b) return vector.distance(here, a) < vector.distance(here, b) end)
	for _, p in ipairs(found) do
		if vector.distance(post, p) <= r and usable(e, p) then
			e._ra_pad = p
			taken[hash(p)] = e
			return p
		end
	end
end

-- the bot standing on this pad, if it still has room in its battery or is hurt; with the room left
local function charging(pos)
	local e = holder(pos)
	if not e or not B.on_pad(e.object:get_pos(), pos) then return nil end
	local have, cap = B.charge(e)
	if cap > have or e.health < B.HEALTH then return e, cap - have end
end

core.register_node(B.PAD, {
	description = S("Charging Pad"),
	_tt_help = S("Sentry bots recharge and heal on it"),
	_doc_items_longdesc = S("A flat pad that touches a power network. A sentry bot whose battery runs low (an empty one crawls) walks onto the nearest free, powered pad within 24 blocks of its post, charges at up to 20 power per second and goes back on duty. A hurt bot with nothing to fight comes too and heals 1 health per second. The pad costs 1 more power per second while a bot uses it."),
	drawtype = "nodebox",
	node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.375, 0.5 } },
	paramtype = "light",
	tiles = { "redalert_pad_top.png", "redalert_pad_side.png" },
	use_texture_alpha = "opaque",
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 2,
	_redalert = "machine",
	_redalert_priority = true,
	_redalert_wants = function(pos) return charging(pos) ~= nil end,
	_redalert_charge = function(pos) local _, room = charging(pos); return math.min(B.PAD_RATE, room or 0) end,
	_redalert_charged = function(pos, n)
		local e = charging(pos)
		if e then B.set_charge(e, B.charge(e) + n) end
	end,
	_redalert_step = function(pos, powered, wants, show)
		local e = powered and charging(pos)
		if e then e.health = math.min(B.HEALTH, e.health + B.PAD_HEAL) end
		show(S("Charging Pad"), (not wants and S("Idle")) or (powered and S("Serving a bot")) or S("Waiting for power"))
	end,
	_mcl_redstone = { connects_to = function() return true end },
})

core.register_craft({
	output = B.PAD,
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "redalert:wire", "redalert:wire", "redalert:wire" },
		{ "mcl_core:stone", "mcl_core:stone", "mcl_core:stone" },
	},
})
