-- Charging Pad: a flat pad, kept for drones later (nothing uses it yet). Bots charge at a Charging Rail or a Station Rail (rails.lua).
local B = ...
local S = B.S
B.PAD = "redalert:charge_pad"

core.register_node(B.PAD, {
	description = S("Charging Pad"),
	_tt_help = S("A landing pad for drones later"),
	_doc_items_longdesc = S("A flat pad, kept for drones. Nothing uses it yet; bots charge at a Charging Rail or a Station Rail."),
	drawtype = "nodebox",
	node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.375, 0.5 } },
	paramtype = "light",
	tiles = { "redalert_pad_top.png", "redalert_pad_side.png" },
	use_texture_alpha = "opaque",
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 2,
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
