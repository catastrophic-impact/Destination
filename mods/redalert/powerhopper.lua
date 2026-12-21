-- Red Alert Power Hopper: a hopper that works on a powered network. Shaped and placed like a stock hopper: it takes in through the top only
-- and puts out through its tube, which points down (placed on a block or ceiling) or sideways (placed against a block's side).
-- The Horizontal Power Hopper is a straight funnel: mouth on one end, tube on the other, takes in at the mouth. The screwdriver turns it
-- any way, also mouth down (lifting items). Stock hoppers are left alone.
-- 5 slots, and 5 sample slots for sorting (sorting.lua). Hoppers' own item moves are reused (mcl_util.move_item_container).
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize
local INTERVAL = 0.4
local sorting = dofile(core.get_modpath("redalert") .. "/sorting.lua")

local last = {}   -- hash -> time of the last move; a "done" pulse follows DONE_AFTER seconds after the last move
local DONE_AFTER, PULSE = 2, 1
local lastmove = {} -- hash -> microsecond time of the last move
function redalert.hopper_busy(pos, secs) local t = lastmove[core.hash_node_position(pos)]; return t ~= nil and (core.get_us_time() - t) < secs * 1e6 end

local formspec = table.concat({
	"formspec_version[4]", "size[11.75,10.05]",
	"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, S("Power Hopper"))) .. "]",
	mcl_formspec.get_itemslot_bg_v4(2.875, 0.75, 5, 1), "list[context;main;2.875,0.75;5,1;]",
	"label[0.375,2.25;" .. F(C(mcl_formspec.label_color, S("Only take these (samples; empty = everything)"))) .. "]",
	mcl_formspec.get_itemslot_bg_v4(2.875, 2.55, 5, 1), "list[context;filter;2.875,2.55;5,1;]",
	"label[0.375,4.3;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
	mcl_formspec.get_itemslot_bg_v4(0.375, 4.7, 9, 3), "list[current_player;main;0.375,4.7;9,3;9]",
	mcl_formspec.get_itemslot_bg_v4(0.375, 8.65, 9, 1), "list[current_player;main;0.375,8.65;9,1;]",
	"listring[context;main]", "listring[current_player;main]",
})

-- take one item out of the container at from_pos into the hopper
local function pull(from_pos, pos)
	if sorting.filtering(pos) then return sorting.pull(from_pos, pos) end
	local node = core.get_node(from_pos)
	local def = core.registered_nodes[node.name]
	if not def or core.get_item_group(node.name, "container") == 0 then return false end
	local ok = false
	if def._on_hopper_out then ok = def._on_hopper_out(from_pos, pos) end
	if not ok then ok = mcl_util.move_item_container(from_pos, pos) end
	if ok and def._after_hopper_out then def._after_hopper_out(from_pos) end
	return ok
end

-- A hopper ABOVE a furnace: Mineclonia's furnace only sorts fuel into its fuel slot for a hopper at its side, so the generic move put saplings
-- into the one input slot, where they never burn and block the logs. Here smeltable items go to the input and fuel that cannot be smelted
-- (saplings, coal, sticks) to the fuel slot; anything else stays in the hopper. Returns the hopper slot and the furnace list, or nil.
local function furnace_below(pos, to_pos)
	return to_pos.y < pos.y and (core.get_node(to_pos).name == "mcl_furnaces:furnace" or core.get_node(to_pos).name == "mcl_furnaces:furnace_active")
end
local function furnace_choice(pos, to_pos)
	local hinv, finv = core.get_meta(pos):get_inventory(), core.get_meta(to_pos):get_inventory()
	for i, stack in ipairs(hinv:get_list("main")) do
		if not stack:is_empty() then
			local one = stack:peek_item()
			local smeltable = core.get_craft_result({ method = "cooking", width = 1, items = { one } }).time > 0
			if smeltable then
				if finv:room_for_item("src", one) then return i, "src" end
			elseif mcl_util.is_fuel(one) and mcl_furnaces.is_transferrable_fuel(one, nil, nil, finv, "fuel") and finv:room_for_item("fuel", one) then
				return i, "fuel"
			end
		end
	end
end

-- push one item from the hopper into the container at to_pos
local function push(pos, to_pos)
	if furnace_below(pos, to_pos) then
		local slot, list = furnace_choice(pos, to_pos)
		return slot ~= nil and mcl_util.move_item_container(pos, to_pos, nil, slot, list) and true or false
	end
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

-- Chest and hopper minecarts: same inventory path as Mineclonia's hopper (mcl_entity_invs). Pull from a cart at the mouth,
-- push into a cart where the tube points. One item per call.
local function cart_cell(obj)
	local p = obj:get_pos()
	return vector.new(math.floor(p.x + 0.5), math.floor(p.y), math.floor(p.z + 0.5))
end
local function cart_move(pos, mouth, dir, dry, red_only)
	local pull_cells = { mouth }
	local push_cells = { vector.add(pos, dir) }
	for obj in core.objects_inside_radius(pos, 3) do
		local e = obj:get_luaentity()
		if e and (redalert.carts[e.name] or (not red_only and (e.name == "mcl_minecarts:chest_minecart" or e.name == "mcl_minecarts:hopper_minecart"))) and (e._inv_size or 0) > 0 then
			local cell = cart_cell(obj)
			local mode
			for _, c in ipairs(pull_cells) do if vector.equals(c, cell) then mode = "pull" end end
			for _, c in ipairs(push_cells) do if vector.equals(c, cell) then mode = "push" end end
			local cinv = mode and mcl_entity_invs.load_inv(e, e._inv_size)
			if cinv then
				local hinv = core.get_meta(pos):get_inventory()
				local src, dst = hinv, cinv
				if mode == "pull" then src, dst = cinv, hinv end
				local keep = mode == "pull" and redalert.carts[e.name] and redalert.carts[e.name].keep
				local held = 0
				if keep then
					for _, stack in ipairs(src:get_list("main")) do if core.get_item_group(stack:get_name(), keep.group) > 0 then held = held + stack:get_count() end end
				end
				for i = 1, src:get_size("main") do
					local stack = src:get_stack("main", i)
					local reserved = keep and held <= keep.count and core.get_item_group(stack:get_name(), keep.group) > 0
					if not stack:is_empty() and not reserved and (mode ~= "pull" or red_only or sorting.accepts(pos, stack:get_name())) and dst:room_for_item("main", stack:peek_item()) then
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

-- Mineclonia's own hoppers only know their own cart names: give them our red carts too (they take from a cart above, fill one below)
core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_nodes) do
		local timer = def.on_timer
		if timer and name:find("^mcl_hoppers:") and (def.groups.hopper or 0) > 0 then
			core.override_item(name, { on_timer = function(pos, ...)
				local result = timer(pos, ...)
				cart_move(pos, vector.offset(pos, 0, 1, 0), vector.new(0, -1, 0), false, true)
				return result
			end })
		end
	end
end)

-- is there anything this hopper could move right now? (it only asks for power then)
local function list_of(def_pos, names)
	local inv = core.get_meta(def_pos):get_inventory()
	for _, n in ipairs(names) do if inv:get_size(n) > 0 then return inv, n end end
end
local function can_pull(from_pos, pos)
	if sorting.filtering(pos) then return sorting.can_pull(from_pos, pos) end
	local hinv = core.get_meta(pos):get_inventory()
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
local function can_push(pos, to_pos)
	local hinv = core.get_meta(pos):get_inventory()
	if hinv:is_empty("main") then return false end
	local node = core.get_node(to_pos)
	local to_def = core.registered_nodes[node.name] or {}
	if to_def._redalert_can_take then return to_def._redalert_can_take(pos, to_pos) end
	if furnace_below(pos, to_pos) then return furnace_choice(pos, to_pos) ~= nil end
	if to_def._redalert_sorts then
		if sorting.filtering(to_pos) then return sorting.allow_hopper_in(pos, to_pos) end
	elseif to_def._on_hopper_in then return true end
	local cg = core.get_item_group(node.name, "container")
	if cg < 2 or cg > 6 then return false end
	local inv, list = list_of(to_pos, { "src", "main" })
	if not inv then return false end
	for _, stack in ipairs(hinv:get_list("main")) do
		if not stack:is_empty() and inv:room_for_item(list, stack:peek_item()) then return true end
	end
	return false
end
-- where the tube points, and the cell the mouth takes from (above, except for the horizontal one: opposite the tube)
local function ends(pos)
	local node = core.get_node(pos)
	if node.name:find("^redalert:power_hopper_flat") then
		local dir = core.facedir_to_dir(node.param2)
		return dir, vector.subtract(pos, dir)
	end
	local dir = node.name:find("^redalert:power_hopper_side") and core.facedir_to_dir(node.param2) or vector.new(0, -1, 0)
	return dir, vector.offset(pos, 0, 1, 0)
end
local function has_work(pos)
	local dir, mouth = ends(pos)
	return can_push(pos, vector.add(pos, dir)) or can_pull(mouth, pos) or cart_move(pos, mouth, dir, true)
end

local function on_timer(pos)
	local h = core.hash_node_position(pos)
	if has_work(pos) and redalert.request(pos) then
		local dir, mouth = ends(pos)
		local did = push(pos, vector.add(pos, dir))
		did = pull(mouth, pos) or did
		did = cart_move(pos, mouth, dir) or did
		if did then last[h] = core.get_gametime(); lastmove[h] = core.get_us_time() end
	end
	if last[h] and core.get_gametime() - last[h] >= DONE_AFTER then
		last[h] = nil
		local node = core.get_node(pos)
		local off = node.name:gsub("_on$", "")
		mcl_redstone.swap_node(pos, { name = off .. "_on", param2 = node.param2 })
		core.after(PULSE, function()
			local n = core.get_node(pos)
			if n.name == off .. "_on" then mcl_redstone.swap_node(pos, { name = off, param2 = n.param2 }) end
		end)
	end
	core.get_node_timer(pos):start(INTERVAL)
	return false
end

-- the shapes of the stock hoppers; the sideways tube points to +Z (facedir 0)
local function shape(tube)
	return {
		{ -0.5, 0.0, 0.4, 0.5, 0.5, 0.5 }, { 0.4, 0.0, -0.5, 0.5, 0.5, 0.5 }, { -0.5, 0.0, -0.5, -0.4, 0.5, 0.5 }, { -0.5, 0.0, -0.5, 0.5, 0.5, -0.4 }, -- funnel walls
		{ -0.5, 0.0, -0.5, 0.5, 0.1, 0.5 }, { -0.3, -0.3, -0.3, 0.3, 0.0, 0.3 }, tube,
	}
end
local down, side = shape({ -0.1, -0.5, -0.1, 0.1, -0.3, 0.1 }), shape({ -0.1, -0.3, -0.1, 0.1, -0.1, 0.5 })
local function selection(boxes) return { type = "fixed", fixed = { { -0.5, 0.0, -0.5, 0.5, 0.5, 0.5 }, boxes[6], boxes[7] } } end
-- the down shape tipped over: mouth towards -Z, tube towards +Z
local function tip(b) return { b[1], b[3], -b[5], b[4], b[6], -b[2] } end
local flat = {}
for i, b in ipairs(down) do flat[i] = tip(b) end

local def = {
	description = S("Power Hopper"),
	_tt_help = S("A hopper for a powered network: takes in from the top, puts out through its tube"),
	_doc_items_longdesc = S("Works like a hopper, but only on a powered network (1 power per second while it moves items). Sample slots in its window sort: with samples it takes in only those items. It takes in from the container or minecart above it and puts out where its tube points: down when placed on a block, sideways when placed against the side of a block."),
	inventory_image = "redalert_powerhopper_item.png",
	wield_image = "redalert_powerhopper_item.png",
	tiles = { "redalert_powerhopper_top.png", "redalert_powerhopper_side.png" },
	drawtype = "nodebox",
	node_box = { type = "fixed", fixed = down },
	selection_box = selection(down),
	paramtype = "light",
	-- placed like a stock hopper: against a side face the tube points into that block
	on_place = function(itemstack, placer, pointed_thing)
		if pointed_thing.type ~= "node" then return itemstack end
		local rc = mcl_util.call_on_rightclick(itemstack, placer, pointed_thing)
		if rc then return rc end
		local face = vector.subtract(pointed_thing.above, pointed_thing.under)
		local fake, param2 = ItemStack(itemstack), nil
		if face.y == 0 then
			fake:set_name("redalert:power_hopper_side")
			param2 = core.dir_to_facedir(vector.multiply(face, -1))
		end
		local left = core.item_place_node(fake, placer, pointed_thing, param2)
		left:set_name("redalert:power_hopper")
		return left
	end,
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
		sorting.setup(meta)
		meta:set_string("formspec", formspec)
		core.get_node_timer(pos):start(INTERVAL)
	end,
	on_timer = on_timer,
	after_destruct = function(pos)
		local h = core.hash_node_position(pos)
		last[h] = nil
	end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "main" }),
	allow_metadata_inventory_put = sorting.allow_put,
	allow_metadata_inventory_take = sorting.allow_take,
	allow_metadata_inventory_move = sorting.allow_move,
	_redalert_sorts = true,
	_mcl_allow_hopper_in = sorting.allow_hopper_in,
	_on_hopper_in = sorting.on_hopper_in,
}
local sideways = table.merge(def, {
	node_box = { type = "fixed", fixed = side }, selection_box = selection(side), paramtype2 = "facedir",
	groups = table.merge(def.groups, { not_in_creative_inventory = 1 }),
	on_rotate = rawget(_G, "screwdriver") and screwdriver.rotate_simple,
	_doc_items_create_entry = false,
})
local horizontal = table.merge(def, {
	description = S("Horizontal Power Hopper"),
	_tt_help = S("Takes in at its mouth, puts out through the tube on the other end. Turn it with a screwdriver"),
	_doc_items_longdesc = S("A Power Hopper lying on its side: it takes in from the container or minecart at its mouth and puts out into whatever the tube on the other end points at. Placed against a block's side, the tube points into that block. A screwdriver turns it any way, also with the mouth down, which lifts items."),
	inventory_image = "redalert_powerhopper_item.png^[transformR90",
	wield_image = "redalert_powerhopper_item.png^[transformR90",
	-- top, bottom, right, left, back, front (the mouth)
	tiles = { "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_side.png", "redalert_powerhopper_top.png" },
	node_box = { type = "fixed", fixed = flat },
	selection_box = { type = "fixed", fixed = { tip({ -0.5, 0.0, -0.5, 0.5, 0.5, 0.5 }), flat[6], flat[7] } },
	paramtype2 = "facedir",
	drop = "redalert:power_hopper_flat",
	on_place = function(itemstack, placer, pointed_thing)
		if pointed_thing.type ~= "node" then return itemstack end
		local rc = mcl_util.call_on_rightclick(itemstack, placer, pointed_thing)
		if rc then return rc end
		local face = vector.subtract(pointed_thing.above, pointed_thing.under)
		local look = placer and placer:get_look_dir() or vector.new(0, 0, 1)
		local tube = face.y == 0 and vector.multiply(face, -1) or vector.new(look.x, 0, look.z)
		return core.item_place_node(itemstack, placer, pointed_thing, core.dir_to_facedir(tube))
	end,
})
for name, d in pairs({ ["redalert:power_hopper"] = def, ["redalert:power_hopper_side"] = sideways, ["redalert:power_hopper_flat"] = horizontal }) do
	core.register_node(name, d)
	-- the "done" pulse: 1 s of full power on every side (drives a golden rail so a loaded/emptied cart rolls on)
	core.register_node(name .. "_on", table.merge(d, {
		groups = table.merge(d.groups, { not_in_creative_inventory = 1 }),
		_doc_items_create_entry = false,
		_mcl_redstone = { connects_to = function() return true end, get_power = function() return 15, false end },
	}))
end

core.register_lbm({
	label = "Restart Power Hopper timers and refresh their windows",
	name = "redalert:power_hopper_timers",
	nodenames = { "redalert:power_hopper", "redalert:power_hopper_on", "redalert:power_hopper_side", "redalert:power_hopper_side_on", "redalert:power_hopper_flat", "redalert:power_hopper_flat_on" },
	run_at_every_load = true,
	action = function(pos)
		local meta = core.get_meta(pos)
		sorting.setup(meta) -- hoppers placed before sorting have no sample slots yet
		meta:set_string("formspec", formspec)
		core.get_node_timer(pos):start(INTERVAL)
	end,
})

core.register_craft({
	output = "redalert:power_hopper",
	recipe = { { "mcl_redstone:redstone" }, { "mcl_hoppers:hopper" }, { "mcl_core:iron_ingot" } },
})
-- the two Power Hoppers turn into each other
core.register_craft({ type = "shapeless", output = "redalert:power_hopper_flat", recipe = { "redalert:power_hopper" } })
core.register_craft({ type = "shapeless", output = "redalert:power_hopper", recipe = { "redalert:power_hopper_flat" } })
