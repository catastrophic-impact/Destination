-- Spotlight: a block that throws a beam (beams.lua) the way it is aimed. It aims along your look when you place it and again
-- when you right-click it; a slight look down stays level, so setting it on the floor does not point it into the floor.
-- A machine on a power network (1 power per second while lit); a redstone signal switches it off.
local S = core.get_translator("redalert")
local TITLE = S("Spotlight")
local LIFE = 2.5 -- the power step renews the beam every second; a cut-off spotlight goes dark after this
local LEVEL_BELOW = 0.707 -- looking down less than 45 degrees (sine) stays level

local function aim_of(player)
	local look = player:get_look_dir()
	if look.y < 0 and look.y > -LEVEL_BELOW then look = vector.new(look.x, 0, look.z) end
	return vector.normalize(look)
end

local function dir_of(pos)
	local d = core.string_to_pos(core.get_meta(pos):get_string("aim"))
	return d and vector.normalize(d) or vector.new(0, 0, 1)
end

local function key_of(pos) return "spotlight:" .. core.hash_node_position(pos) end

local function show_on(pos, on)
	local node = core.get_node(pos)
	if node.name ~= "redalert:spotlight" and node.name ~= "redalert:spotlight_on" then return end
	local want = on and "redalert:spotlight_on" or "redalert:spotlight"
	if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
end

local function shine(pos)
	local dir = dir_of(pos)
	redalert.beams.set(key_of(pos), redalert.beams.trace(vector.add(pos, vector.multiply(dir, 0.5)), dir), LIFE, function() show_on(pos, false) end)
end

local function aim(pos, player)
	local dir = aim_of(player)
	core.get_meta(pos):set_string("aim", core.pos_to_string(dir, 3))
	local node = core.get_node(pos)
	node.param2 = core.dir_to_facedir(vector.multiply(dir, -1), true) -- the lens is the front face
	core.swap_node(pos, node)
	if node.name == "redalert:spotlight_on" then shine(pos) end
end

local def = {
	description = TITLE,
	_tt_help = S("A beam on a powered network (1 power per second)"),
	_doc_items_longdesc = S("Throws a beam of light up to 24 blocks. It aims the way you look when you place it; right-click it to aim it again (look down steeply to tilt it down). Needs a powered network, 1 power per second. A redstone signal switches it off."),
	paramtype2 = "facedir",
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 2,
	_redalert = "machine",
	_redalert_wants = function(pos) return not redalert.signal_at(pos) end,
	_redalert_step = function(pos, powered, wants, show)
		local on = powered and wants
		if on then shine(pos) else redalert.beams.clear(key_of(pos)) end
		show_on(pos, on)
		show(TITLE, (not wants and S("Switched off")) or (powered and S("Lit")) or S("Waiting for power"))
	end,
	_mcl_redstone = { connects_to = function() return true end },
	drop = "redalert:spotlight",
	after_place_node = function(pos, placer) if placer and placer:is_player() then aim(pos, placer) end end,
	on_rightclick = function(pos, _, player, itemstack)
		if not (player and player:is_player()) then return itemstack end
		local name = player:get_player_name()
		if core.is_protected(pos, name) then core.record_protection_violation(pos, name) return itemstack end
		aim(pos, player)
		return itemstack
	end,
	after_destruct = function(pos) redalert.beams.clear(key_of(pos)) end,
}

local function tiles(front) return { "redalert_spotlight_side.png", "redalert_spotlight_side.png", "redalert_spotlight_side.png", "redalert_spotlight_side.png", "redalert_spotlight_back.png", front } end
core.register_node("redalert:spotlight", table.merge(def, { tiles = tiles("redalert_spotlight_front_off.png") }))
core.register_node("redalert:spotlight_on", table.merge(def, {
	tiles = tiles("redalert_spotlight_front_on.png"),
	light_source = 4,
	groups = table.merge(def.groups, { not_in_creative_inventory = 1 }),
	_doc_items_create_entry = false,
}))

core.register_craft({
	output = "redalert:spotlight",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:glass", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_redstone_lamp:lamp_off", "mcl_core:iron_ingot" },
		{ "", "mcl_core:iron_ingot", "" },
	},
})
