-- Red Alert Power Hopper: a hopper that works on a powered network. Its big end (the front, facing the player who placed it) and the block above it
-- are pulled from; it pushes out of its back (the direction the player looked). 5 slots. Hoppers' own item moves are reused (mcl_util.move_item_container).
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize
local INTERVAL = 0.4

local last = {}   -- hash -> time of the last move; a "done" pulse follows DONE_AFTER seconds after the last move
local DONE_AFTER, PULSE = 2, 1
local lastmove = {} -- hash -> microsecond time of the last move
function redalert.hopper_busy(pos, secs) local t = lastmove[core.hash_node_position(pos)]; return t ~= nil and (core.get_us_time() - t) < secs * 1e6 end

local formspec = table.concat({
	"formspec_version[4]", "size[11.75,8.175]",
	"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, S("Power Hopper"))) .. "]",
	mcl_formspec.get_itemslot_bg_v4(2.875, 0.75, 5, 1), "list[context;main;2.875,0.75;5,1;]",
	"label[0.375,2.45;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
	mcl_formspec.get_itemslot_bg_v4(0.375, 2.85, 9, 3), "list[current_player;main;0.375,2.85;9,3;9]",
	mcl_formspec.get_itemslot_bg_v4(0.375, 6.8, 9, 1), "list[current_player;main;0.375,6.8;9,1;]",
	"listring[context;main]", "listring[current_player;main]",
})

-- take one item out of the container at from_pos into the hopper
local function pull(from_pos, pos)
	local node = core.get_node(from_pos)
	local def = core.registered_nodes[node.name]
	if not def or core.get_item_group(node.name, "container") == 0 then return false end
	local ok = false
	if def._on_hopper_out then ok = def._on_hopper_out(from_pos, pos) end
	if not ok then ok = mcl_util.move_item_container(from_pos, pos) end
	if ok and def._after_hopper_out then def._after_hopper_out(from_pos) end
	return ok
end

-- push one item from the hopper into the container at to_pos
local function push(pos, to_pos)
	local node = core.get_node(to_pos)
	local def = core.registered_nodes[node.name]
	if not def then return false end
	if def._mcl_allow_hopper_in and not def._mcl_allow_hopper_in(pos, to_pos) then return false end
	local ok = false
	if def._on_hopper_in then ok = def._on_hopper_in(pos, to_pos) end
	local cg = core.get_item_group(node.name, "container")
	if not ok and cg >= 2 and cg <= 6 then ok = mcl_util.move_item_container(pos, to_pos) end
	if ok and def._after_hopper_in then def._after_hopper_in(to_pos) end
	return ok
end

-- Chest and hopper minecarts: same inventory path as Mineclonia's hopper (mcl_entity_invs). Pull from a cart above or in front,
-- push into a cart behind or below. One item per call.
local function cart_cell(obj)
	local p = obj:get_pos()
	return vector.new(math.floor(p.x + 0.5), math.floor(p.y), math.floor(p.z + 0.5))
end
local function cart_move(pos, dir, dry)
	local pull_cells = { vector.offset(pos, 0, 1, 0), vector.subtract(pos, dir) }
	local push_cells = { vector.add(pos, dir), vector.offset(pos, 0, -1, 0) }
	for obj in core.objects_inside_radius(pos, 3) do
		local e = obj:get_luaentity()
		if e and (e.name == "mcl_minecarts:chest_minecart" or e.name == "mcl_minecarts:hopper_minecart") and (e._inv_size or 0) > 0 then
			local cell = cart_cell(obj)
			local mode
			for _, c in ipairs(pull_cells) do if vector.equals(c, cell) then mode = "pull" end end
			for _, c in ipairs(push_cells) do if vector.equals(c, cell) then mode = "push" end end
			local cinv = mode and mcl_entity_invs.load_inv(e, e._inv_size)
			if cinv then
				local hinv = core.get_meta(pos):get_inventory()
				local src, dst = hinv, cinv
				if mode == "pull" then src, dst = cinv, hinv end
				for i = 1, src:get_size("main") do
					local stack = src:get_stack("main", i)
					if not stack:is_empty() and dst:room_for_item("main", stack:peek_item()) then
						if dry then return true end
						dst:add_item("main", stack:take_item())
						src:set_stack("main", i, stack)
						mcl_entity_invs.save_inv(e)
						return true
					end
				end
			end
		end
	end
	return false
end

-- is there anything this hopper could move right now? (it only asks for power then)
local function list_of(def_pos, names)
	local inv = core.get_meta(def_pos):get_inventory()
	for _, n in ipairs(names) do if inv:get_size(n) > 0 then return inv, n end end
end
local function can_pull(from_pos, hinv)
	local node = core.get_node(from_pos)
	if core.get_item_group(node.name, "container") == 0 then return false end
	if (core.registered_nodes[node.name] or {})._on_hopper_out then return true end
	local inv, list = list_of(from_pos, { "dst", "main" })
	if not inv then return false end
	for _, stack in ipairs(inv:get_list(list)) do
		if not stack:is_empty() and hinv:room_for_item("main", stack:peek_item()) then return true end
	end
	return false
end
local function can_push(to_pos, hinv)
	if hinv:is_empty("main") then return false end
	local node = core.get_node(to_pos)
	if (core.registered_nodes[node.name] or {})._on_hopper_in then return true end
	local cg = core.get_item_group(node.name, "container")
	if cg < 2 or cg > 6 then return false end
	local inv, list = list_of(to_pos, { "src", "main" })
	if not inv then return false end
	for _, stack in ipairs(hinv:get_list("main")) do
		if not stack:is_empty() and inv:room_for_item(list, stack:peek_item()) then return true end
	end
	return false
end
local function has_work(pos)
	local dir = core.facedir_to_dir(core.get_node(pos).param2)
	local hinv = core.get_meta(pos):get_inventory()
	return can_push(vector.add(pos, dir), hinv) or can_pull(vector.subtract(pos, dir), hinv) or can_pull(vector.offset(pos, 0, 1, 0), hinv) or cart_move(pos, dir, true)
end

local function on_timer(pos)
	local h = core.hash_node_position(pos)
	if has_work(pos) and redalert.request(pos) then
		local dir = core.facedir_to_dir(core.get_node(pos).param2)
		local did = push(pos, vector.add(pos, dir))
		did = pull(vector.subtract(pos, dir), pos) or did
		did = pull(vector.offset(pos, 0, 1, 0), pos) or did
		did = cart_move(pos, dir) or did
		if did then last[h] = core.get_gametime(); lastmove[h] = core.get_us_time() end
	end
	if last[h] and core.get_gametime() - last[h] >= DONE_AFTER then
		last[h] = nil
		local node = core.get_node(pos)
		mcl_redstone.swap_node(pos, { name = "redalert:power_hopper_on", param2 = node.param2 })
		core.after(PULSE, function()
			local n = core.get_node(pos)
			if n.name == "redalert:power_hopper_on" then mcl_redstone.swap_node(pos, { name = "redalert:power_hopper", param2 = n.param2 }) end
		end)
	end
	core.get_node_timer(pos):start(INTERVAL)
	return false
end

local def = {
	description = S("Power Hopper"),
	_tt_help = S("A hopper for a powered network: pulls from its front and from above, pushes out of its back"),
	_doc_items_longdesc = S("Works like a hopper, but only on a powered network (1 power per second while it moves items). It pulls from the container in front of it (the big end faces you when you place it) and from the container above it, and pushes into the container behind it. Rotate it with a screwdriver."),
	inventory_image = "redalert_powerhopper_item.png",
	wield_image = "redalert_powerhopper_item.png",
	tiles = { "redalert_powerhopper_top.png", "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_back.png", "redalert_powerhopper_front.png" },
	paramtype2 = "facedir",
	groups = { pickaxey = 1, container = 2, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "machine",
	drop = "redalert:power_hopper",
	_redalert_priority = true,
	_redalert_wants = function(pos) return has_work(pos) end,
	_redalert_step = function(pos, powered, wants, show)
		show(S("Power Hopper"), (not wants and S("Idle")) or (powered and S("Running")) or S("Waiting for power"))
	end,
	_mcl_redstone = { connects_to = function() return true end },
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:get_inventory():set_size("main", 5)
		meta:set_string("formspec", formspec)
		core.get_node_timer(pos):start(INTERVAL)
	end,
	on_timer = on_timer,
	after_destruct = function(pos)
		local h = core.hash_node_position(pos)
		last[h] = nil
	end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "main" }),
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_take = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		return stack:get_count()
	end,
}
core.register_node("redalert:power_hopper", def)
-- the "done" pulse: 1 s of full power on every side (drives a golden rail so a loaded/emptied cart rolls on)
core.register_node("redalert:power_hopper_on", table.merge(def, {
	groups = table.merge(def.groups, { not_in_creative_inventory = 1 }),
	drop = "redalert:power_hopper",
	_mcl_redstone = { connects_to = function() return true end, get_power = function() return 15, false end },
}))

core.register_lbm({
	label = "Restart Power Hopper timers",
	name = "redalert:power_hopper_timers",
	nodenames = { "redalert:power_hopper", "redalert:power_hopper_on" },
	run_at_every_load = true,
	action = function(pos) core.get_node_timer(pos):start(INTERVAL) end,
})

core.register_craft({
	type = "shapeless",
	output = "redalert:power_hopper",
	recipe = { "mcl_hoppers:hopper", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
})
