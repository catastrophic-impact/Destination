-- Charging Pad: a flat block on the power network that charges a bot. It stands beside a plain rail cell (orthogonally, same height); a bot
-- that rolls into that cell with room in its battery stops there until it is full, then rolls on. The bot never leaves the rail.
-- Bots only (carts use Station Rails); one bot at a time; charging only (a Station Rail still unloads).
local B = ...
local S = B.S
B.PAD = "redalert:charge_pad"
local SIDES = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local hash = core.hash_node_position
local docked = {} -- hash of a pad -> the bot standing at it

-- the live pad beside a rail cell, if the cell is a plain rail (a Station Rail does its own charging)
function B.pad_beside(cell)
	local name = core.get_node(cell).name
	if core.get_item_group(name, "rail") == 0 or name == "redalert:station_rail" then return nil end
	for _, s in ipairs(SIDES) do
		local p = vector.add(cell, s)
		if core.get_node(p).name == B.PAD and redalert.in_network(p) then
			local _, alive = redalert.charge_at(p)
			if alive == true then return p end
		end
	end
end

function B.pad_holder(pad)
	local e = docked[hash(pad)]
	if e and e.object:is_valid() and e._ra_dock and vector.equals(e._ra_dock, pad) then return e end
	docked[hash(pad)] = nil
end
function B.dock(e, pad) docked[hash(pad)] = e; e._ra_dock = pad end
function B.undock(e)
	if e._ra_dock and docked[hash(e._ra_dock)] == e then docked[hash(e._ra_dock)] = nil end
	e._ra_dock = nil
end

core.register_node(B.PAD, {
	description = S("Charging Pad"),
	_tt_help = S("Charges a bot that stops on the rail beside it"),
	_doc_items_longdesc = S("A flat pad that touches a power network. Set it right beside a plain rail (not a Station Rail). A bot that rolls past with room in its battery stops on the rail cell next to it, charges at up to 20 power per second and rolls on when full. One bot at a time; carts cannot use it, and it does not unload a bot (a Station Rail does). It costs power only while it charges."),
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
	_redalert_wants = function(pos) local e = B.pad_holder(pos); return e ~= nil and redalert.cart_missing(e) > 0 end,
	_redalert_charge = function(pos) local e = B.pad_holder(pos); return e and math.min(redalert.CART_CHARGE_RATE, redalert.cart_missing(e)) or 0 end,
	_redalert_charged = function(pos, n)
		local e = B.pad_holder(pos)
		if e then redalert.cart_set_charge(e, e._redalert_charge + n); redalert.cart_at_station(e) end
	end,
	_redalert_step = function(pos, powered, wants, show)
		show(S("Charging Pad"), (not wants and S("Waiting for a bot")) or (powered and S("Charging a bot")) or S("Waiting for power"))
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
