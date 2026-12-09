-- Power Station: makes powered gear (the normal crafting shape plus the cart battery of the same metal) and charges powered gear
-- and cart batteries. A machine on a power network: 1 power per second of work, and up to CHARGE_RATE more into the charge slot.
-- Netherite uses the normal tool shape with netherite ingots.
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize
local NAME = "redalert:power_station"
local CRAFT_SECS, CHARGE_RATE = 10, 20
local NETHERITE, DIAMOND = "mcl_nether:netherite_ingot", "mcl_core:diamond"
local powered = redalert.powered

local function formspec(progress, note)
	local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(C(mcl_formspec.label_color, text)) .. "]" end
	local function slot(list, x, y, w, h) return mcl_formspec.get_itemslot_bg_v4(x, y, w, h) .. "list[context;" .. list .. ";" .. x .. "," .. y .. ";" .. w .. "," .. h .. ";]" end
	return table.concat({
		"formspec_version[4]", "size[11.75,12.2]",
		label(0.375, 0.375, S("Power Station")),
		label(0.375, 0.9, S("Crafting shape")), slot("grid", 0.375, 1.15, 3, 3),
		label(4.5, 2.1, S("Battery")), slot("battery", 4.5, 2.4, 1, 1),
		"image[6.1,2.4;1.5,1;gui_furnace_arrow_bg.png^[lowpart:" .. math.floor(progress * 100) .. ":gui_furnace_arrow_fg.png^[transformR270]",
		slot("out", 8.4, 2.4, 1, 1),
		label(0.375, 5.15, S("Charge here")), slot("charge", 0.375, 5.4, 1, 1),
		label(1.8, 5.9, note),
		label(0.375, 6.9, S("Inventory")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.15, 9, 3), "list[current_player;main;0.375,7.15;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 11.0, 9, 1), "list[current_player;main;0.375,11.0;9,1;]",
		"listring[context;out]", "listring[current_player;main]", "listring[context;charge]", "listring[current_player;main]",
		"listring[context;grid]", "listring[current_player;main]",
	})
end

-- a shape the game has no recipe for (the bows): the same nine cells, or mirrored
local function laid_out(items, shape)
	local straight, mirrored = true, true
	for y = 1, 3 do
		for x = 1, 3 do
			local name = items[(y - 1) * 3 + x]:get_name()
			straight = straight and name == shape[y][x]
			mirrored = mirrored and name == shape[y][4 - x]
		end
	end
	return straight or mirrored
end

-- a shape of our own fits where it is drawn or in one of its other places
local function own_fits(items, g)
	if laid_out(items, g.shape) then return true end
	for _, shape in ipairs(g.alt or {}) do
		if laid_out(items, shape) then return true end
	end
	return false
end

-- what the grid makes: the gear info, or nil
local function shape_of(items)
	for _, g in pairs(powered.bases) do
		if g.own and own_fits(items, g) then return g end
	end
	local netherite, diamond, probe = false, false, {}
	for i, s in ipairs(items) do
		local name = s:get_name()
		if name == NETHERITE then netherite = true; probe[i] = ItemStack(DIAMOND)
		else diamond = diamond or name == DIAMOND; probe[i] = ItemStack(s) end
	end
	if netherite and diamond then return nil end
	local name = core.get_craft_result({ method = "normal", width = 3, items = probe }).item:get_name()
	if netherite then name = name:match("_diamond$") and name:gsub("_diamond$", "_netherite") or "" end
	return powered.bases[name]
end

-- the crafting job: gear info and battery stack; or nil and what is missing
local function job(inv)
	local g = shape_of(inv:get_list("grid"))
	if not g then return nil end
	local battery = inv:get_stack("battery", 1)
	if battery:get_name() ~= "redalert:cell_" .. g.tier then return nil, core.registered_items["redalert:cell_" .. g.tier].description end
	if not inv:get_stack("out", 1):is_empty() then return nil end
	return g, battery
end

local function charge_of(stack)
	local name = stack:get_name()
	if powered.gear[name] then return redalert.gear_charge(stack), powered.gear[name].cap, redalert.gear_set end
	local cap = redalert.cell_capacity(name)
	if cap then return redalert.cell_charge(stack), cap, redalert.cell_set end
end
local function missing(pos)
	local have, cap = charge_of(core.get_meta(pos):get_inventory():get_stack("charge", 1))
	return have and cap - have or 0
end

local function refresh(pos, state)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local g, need = job(inv)
	local have, cap = charge_of(inv:get_stack("charge", 1))
	local note = have and S("Charge: @1 / @2", have, cap) or S("Powered gear or a cart battery")
	if need and not g then note = S("Crafting needs: @1", need) end
	if state then note = note .. "  -  " .. state end
	meta:set_string("formspec", formspec(meta:get_int("progress") / CRAFT_SECS, note))
end

local function step(pos, is_powered, wants, show)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local g, battery = job(inv)
	local progress = meta:get_int("progress")
	if not g then progress = 0
	else
		if meta:get_string("making") ~= g.full then progress = 0; meta:set_string("making", g.full) end
		if is_powered then
			progress = progress + 1
			if progress >= CRAFT_SECS then
				inv:set_stack("out", 1, redalert.gear_set(ItemStack(g.full), redalert.cell_charge(battery)))
				for i, s in ipairs(inv:get_list("grid")) do s:take_item(); inv:set_stack("grid", i, s) end
				inv:set_stack("battery", 1, ItemStack())
				progress = 0
			end
		end
	end
	meta:set_int("progress", progress)
	local state = (not wants and S("Idle")) or (is_powered and S("Running")) or S("Waiting for power")
	refresh(pos, state)
	show(S("Power Station"), state)
end

local function allowed(pos, player)
	if not core.is_protected(pos, player:get_player_name()) then return true end
	core.record_protection_violation(pos, player:get_player_name())
	return false
end
local function fits(list, stack)
	if list == "grid" then return true end
	if list == "battery" then return redalert.cell_capacity(stack:get_name()) ~= nil end
	if list == "charge" then return charge_of(stack) ~= nil end
	return false
end
local function touched(pos) core.get_meta(pos):set_int("progress", 0); refresh(pos) end

core.register_node(NAME, {
	description = S("Power Station"),
	_tt_help = S("Makes and charges powered gear"),
	_doc_items_longdesc = S("Makes powered tools, armour, bows, crossbows, scuba helmets and flashlights: lay out the normal crafting shape (bows and crossbows take the metal in place of the sticks, a scuba helmet is a helmet with glass in the middle, a flashlight is glass over two pieces of metal in a column), put the cart battery of the same metal beside it, and wait 10 seconds (netherite uses the same shape with netherite ingots). The charge slot refills powered gear and cart batteries, up to 20 power per second. Needs a powered network; 1 power per second of work."),
	paramtype2 = "facedir",
	tiles = { "redalert_station_top.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_station_front.png" },
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "machine",
	_redalert_priority = true,
	_redalert_step = step,
	_redalert_wants = function(pos) return job(core.get_meta(pos):get_inventory()) ~= nil or missing(pos) > 0 end,
	_redalert_charge = function(pos) return math.min(CHARGE_RATE, missing(pos)) end,
	_redalert_charged = function(pos, n)
		local inv = core.get_meta(pos):get_inventory()
		local stack = inv:get_stack("charge", 1)
		local have, _, set = charge_of(stack)
		if have then inv:set_stack("charge", 1, set(stack, have + n)) end
	end,
	_mcl_redstone = { connects_to = function() return true end },
	on_construct = function(pos)
		local inv = core.get_meta(pos):get_inventory()
		inv:set_size("grid", 9); inv:set_width("grid", 3)
		inv:set_size("battery", 1); inv:set_size("out", 1); inv:set_size("charge", 1)
		refresh(pos)
	end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "grid", "battery", "out", "charge" }),
	allow_metadata_inventory_put = function(pos, listname, _, stack, player)
		if not allowed(pos, player) or not fits(listname, stack) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_take = function(pos, _, _, stack, player)
		if not allowed(pos, player) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_move = function(pos, from, index, to, _, count, player)
		if not allowed(pos, player) or not fits(to, core.get_meta(pos):get_inventory():get_stack(from, index)) then return 0 end
		return count
	end,
	on_metadata_inventory_put = function(pos, listname) if listname == "grid" then touched(pos) else refresh(pos) end end,
	on_metadata_inventory_take = function(pos, listname) if listname == "grid" then touched(pos) else refresh(pos) end end,
	on_metadata_inventory_move = function(pos) touched(pos) end,
})

-- the recipe book shows the shapes
if core.global_exists("mcl_craftguide") then
	mcl_craftguide.register_craft_type("redalert_station", { description = S("Power Station, with a battery of the same metal"), icon = "redalert_station_front.png" })
	for _, g in pairs(powered.bases) do
		local items, width, n = {}, #g.shape[1], 0
		for _, line in ipairs(g.shape) do
			for _, item in ipairs(line) do
				n = n + 1
				if item ~= "" then items[n] = item end -- blank cells stay out: the book cannot read ""
			end
		end
		mcl_craftguide.register_craft({ type = "redalert_station", width = width, items = items, output = g.full })
	end
end

core.register_craft({
	output = NAME,
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "mcl_redstone:redstone", "mcl_crafting_table:crafting_table", "mcl_redstone:redstone" },
		{ "mcl_core:iron_ingot", "redalert:wire", "mcl_core:iron_ingot" },
	},
})
