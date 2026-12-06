-- Red Alert supply: batteries, the generator (fuel, window), solar generators and their nodes. Shared state: I (init.lua).
local I = ...
local S, F, C = I.S, I.F, I.C
local UP = I.UP
local CAPACITY, GEN_RATE, SOLAR_LIGHT = I.CAPACITY, I.GEN_RATE, I.SOLAR_LIGHT
local register_anchor, unregister_anchor = I.register_anchor, I.unregister_anchor

---------------------------------------------------------------- battery
local BARS = 10             -- steps of the charge picture on the side of a battery
local function battery_level(charge) if charge <= 0 then return 0 end return math.min(BARS, math.ceil(charge / (CAPACITY / BARS))) end
local battery_names = {}
local function battery_name(level, lit) return "redalert:battery_" .. level .. (lit and "_c" or "") end

local function battery_set(pos, charge, lit)
	local meta = core.get_meta(pos)
	meta:set_int("charge", charge)
	meta:set_string("infotext", S("Redstone Battery") .. "\n" .. S("Charge: @1 / @2", charge, CAPACITY))
	local want = battery_name(battery_level(charge), lit)
	if core.get_node(pos).name ~= want then core.swap_node(pos, { name = want }) end
end

redalert.set_battery = battery_set
for level = 0, BARS do
	for _, lit in ipairs({ false, true }) do
		local suffix = (lit and "_c" or "")
		local name = battery_name(level, lit)
		battery_names[#battery_names + 1] = name
		core.register_node(name, {
			description = S("Redstone Battery"),
			_tt_help = S("Stores 500 power. Optional: keeps spare power for the night and for bursts."),
			_doc_items_longdesc = S("Optional storage for a power network: spare power from generators and solar generators charges it, and the network draws on it when they do not make enough."),
			tiles = { "redalert_battery_top" .. suffix .. ".png", "redalert_battery_top" .. suffix .. ".png", "redalert_battery_side_" .. level .. suffix .. ".png" },
			light_source = lit and 8 or 0,
			groups = { handy = 1, pickaxey = 1, not_in_creative_inventory = (level == 0 and not lit) and 0 or 1 },
			is_ground_content = false,
			sounds = mcl_sounds.node_sound_metal_defaults(),
			_mcl_hardness = 1,
			drop = "redalert:battery_0",
			_redalert = "battery",
			_mcl_redstone = { connects_to = function() return true end },
			on_construct = function(pos) register_anchor(pos); battery_set(pos, 0, false) end,
			after_destruct = function(pos) unregister_anchor(pos) end,
			-- the charge travels with the item (item meta) and returns when it is placed again
			preserve_metadata = function(pos, oldnode, oldmeta, drops)
				local charge = tonumber(oldmeta and oldmeta.charge) or 0
				if charge > 0 and drops[1] then
					local m = drops[1]:get_meta()
					m:set_int("charge", charge)
					m:set_string("description", S("Redstone Battery") .. "\n" .. C("#bbb", S("Charge: @1 / @2", charge, CAPACITY)))
				end
			end,
			after_place_node = function(pos, placer, itemstack)
				local charge = itemstack and itemstack:get_meta():get_int("charge") or 0
				if charge > 0 then battery_set(pos, math.min(CAPACITY, charge), false) end
			end,
		})
	end
end
core.register_craft({
	output = "redalert:battery_0",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
		{ "mcl_redstone:redstone", "mcl_redstone_lamp:lamp_off", "mcl_redstone:redstone" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
	},
})

---------------------------------------------------------------- generator formspec
local function gen_formspec(left, total)
	local pct = (total > 0 and left > 0) and math.floor(left / total * 100) or 0
	return table.concat({
		"formspec_version[4]", "size[11.75,8.6]",
		"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, S("Redstone Generator"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(3.5, 1.3, 1, 1),
		"list[context;src;3.5,1.3;1,1;]",
		"image[3.5,0.1;1,1;default_furnace_fire_bg.png^[lowpart:" .. pct .. ":default_furnace_fire_fg.png]",
		"label[5.2,1.8;" .. F(C(mcl_formspec.label_color, S("Up to @1 power per second, as needed", GEN_RATE))) .. "]",
		"label[0.375,2.9;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 3.3, 9, 3),
		"list[current_player;main;0.375,3.3;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.25, 9, 1),
		"list[current_player;main;0.375,7.25;9,1;]",
		"listring[context;src]", "listring[current_player;main]",
	})
end

---------------------------------------------------------------- generator and solar supply
local function fuel_time(stack)
	local res = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
	return res.time
end
-- power left in the fire (older worlds stored seconds of burning)
local function fire_power(meta)
	local old = meta:get_int("burn_left")
	if old > 0 then
		meta:set_int("fuel_power", meta:get_int("fuel_power") + old * GEN_RATE); meta:set_int("fuel_total", old * GEN_RATE); meta:set_int("burn_left", 0)
	end
	return meta:get_int("fuel_power")
end
local function gen_available(pos)
	local meta = core.get_meta(pos)
	local have = fire_power(meta)
	if have < GEN_RATE then
		local stack = meta:get_inventory():get_stack("src", 1)
		if not stack:is_empty() then have = have + math.ceil(fuel_time(stack)) * GEN_RATE end
	end
	return math.min(GEN_RATE, have)
end
local function gen_set_active(pos, active)
	local node = core.get_node(pos)
	local want = active and "redalert:generator_on" or "redalert:generator"
	if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
end
-- take amount power out of a generator, lighting new fuel only when the fire does not hold enough
local function gen_draw(pos, amount)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local have, total = fire_power(meta), meta:get_int("fuel_total")
	while have < amount do
		local stack = inv:get_stack("src", 1)
		if stack:is_empty() then break end
		local res, after = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
		if res.time <= 0 then break end
		inv:set_stack("src", 1, after.items[1])
		total = math.ceil(res.time) * GEN_RATE; have = have + total
	end
	have = have - math.min(have, amount)
	meta:set_int("fuel_power", have); meta:set_int("fuel_total", total)
	meta:set_string("formspec", gen_formspec(have, total))
	gen_set_active(pos, amount > 0)
end
-- rain or snow falling on the panel (not in dry biomes, where Mineclonia shows none)
local function precipitation(pos)
	local state = mcl_weather and mcl_weather.get_weather()
	local above = vector.add(pos, UP)
	if state == "rain" or state == "thunder" then return mcl_weather.has_rain(above) or mcl_weather.has_snow(above) end
	return state == "snow" and mcl_weather.has_snow(above)
end
local function sunlit(pos) return (core.get_natural_light(vector.add(pos, UP)) or 0) >= SOLAR_LIGHT and not precipitation(pos) end

---------------------------------------------------------------- generator and solar generator nodes
local gen_def = {
	description = S("Redstone Generator"),
	_tt_help = S("Burns fuel for the network (up to 5 power per second, only as much as is needed)"),
	_doc_items_longdesc = S("Burns coal, wood or other fuel for the power network it touches. It burns only as fast as something needs power or a battery has room."),
	paramtype2 = "facedir",
	groups = { pickaxey = 1, container = 4, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "generator",
	_mcl_redstone = { connects_to = function() return true end },
	drop = "redalert:generator",
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:get_inventory():set_size("src", 1)
		meta:set_string("formspec", gen_formspec(0, 0))
		register_anchor(pos)
	end,
	after_destruct = function(pos) unregister_anchor(pos) end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "src" }),
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		if listname == "src" and fuel_time(stack) > 0 then return stack:get_count() end
		return 0
	end,
	allow_metadata_inventory_take = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_move = function() return 0 end,
}
core.register_node("redalert:generator", table.merge(gen_def, {
	tiles = { "redalert_generator_top.png", "redalert_generator_top.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_front_off.png" },
}))
core.register_node("redalert:generator_on", table.merge(gen_def, {
	tiles = { "redalert_generator_top.png", "redalert_generator_top.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_front_on.png" },
	light_source = 9,
	groups = table.merge(gen_def.groups, { not_in_creative_inventory = 1 }),
}))
core.register_craft({
	output = "redalert:generator",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_furnaces:furnace", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
	},
})

core.register_node("redalert:solar", {
	description = S("Solar Generator"),
	_tt_help = S("Makes 1 power per second in daylight"),
	_doc_items_longdesc = S("A red solar panel. In daylight it powers the network it touches; what is not used charges batteries."),
	drawtype = "nodebox",
	paramtype = "light",
	node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.125, 0.5 } },
	selection_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.125, 0.5 } },
	tiles = { "redalert_solar_top.png", "redalert_solar_side.png", "redalert_solar_side.png" },
	groups = { handy = 1, pickaxey = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_glass_defaults(),
	_mcl_hardness = 0.5,
	_redalert = "solar",
	_mcl_redstone = { connects_to = function() return true end },
	on_construct = function(pos) register_anchor(pos) end,
	after_destruct = function(pos) unregister_anchor(pos) end,
})
core.register_craft({
	output = "redalert:solar",
	recipe = {
		{ "mcl_core:glass", "mcl_core:glass", "mcl_core:glass" },
		{ "mcl_redstone:redstone", "mcl_redstone:redstone", "mcl_redstone:redstone" },
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
	},
})

core.register_lbm({
	label = "Red Alert: register batteries and generators",
	name = "redalert:register_anchors",
	nodenames = (function() local t = table.copy(battery_names); table.insert(t, "redalert:generator"); table.insert(t, "redalert:generator_on"); table.insert(t, "redalert:solar"); return t end)(),
	run_at_every_load = true,
	action = function(pos) register_anchor(pos) end,
})

I.battery_set, I.gen_available, I.gen_draw, I.sunlit, I.precipitation = battery_set, gen_available, gen_draw, sunlit, precipitation
