-- Red Alert machines: grinder (ore -> 2 dust; more recipes in grinding.lua) and redstone furnace (cooks like a furnace, twice as fast, on power instead of fuel).
-- A machine works only while its network is alive and costs 1 power per second of work. Lists: src (input; hoppers fill it), dst (output; hoppers empty it).
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize

-- dusts
local dusts = {
	iron = { desc = S("Iron Dust"), ingot = "mcl_core:iron_ingot", ores = { "mcl_core:stone_with_iron", "mcl_deepslate:deepslate_with_iron", "mcl_raw_ores:raw_iron" } },
	gold = { desc = S("Gold Dust"), ingot = "mcl_core:gold_ingot", ores = { "mcl_core:stone_with_gold", "mcl_deepslate:deepslate_with_gold", "mcl_raw_ores:raw_gold" } },
	copper = { desc = S("Copper Dust"), ingot = "mcl_copper:copper_ingot", ores = { "mcl_copper:stone_with_copper", "mcl_deepslate:deepslate_with_copper", "mcl_raw_ores:raw_copper" } },
}
local grind = {} -- input item name -> { out = output itemstring, secs }
for id, d in pairs(dusts) do
	core.register_craftitem("redalert:dust_" .. id, {
		description = d.desc,
		_doc_items_longdesc = S("Ground ore. Smelt it into an ingot."),
		inventory_image = "redalert_dust_" .. id .. ".png",
		groups = { craftitem = 1, blast_furnace_smeltable = 1 },
		_mcl_cooking_output = d.ingot,
	})
	for _, ore in ipairs(d.ores) do grind[ore] = { out = "redalert:dust_" .. id .. " 2", secs = 4 } end
end

local function machine_formspec(title, progress)
	return table.concat({
		"formspec_version[4]", "size[11.75,8.6]",
		"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, title)) .. "]",
		"label[0.375,0.85;" .. F(C(mcl_formspec.label_color, S("No fuel needed: coal goes into a Redstone Generator."))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(3.5, 1.3, 1, 1), "list[context;src;3.5,1.3;1,1;]",
		"image[5.25,1.3;1.5,1;gui_furnace_arrow_bg.png^[lowpart:" .. math.floor(progress * 100) .. ":gui_furnace_arrow_fg.png^[transformR270]",
		mcl_formspec.get_itemslot_bg_v4(7.875, 1.3, 1, 1, 0.2), "list[context;dst;7.875,1.3;1,1;]",
		"label[0.375,2.9;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 3.3, 9, 3), "list[current_player;main;0.375,3.3;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.25, 9, 1), "list[current_player;main;0.375,7.25;9,1;]",
		"listring[context;dst]", "listring[current_player;main]", "listring[context;src]", "listring[current_player;main]",
	})
end

-- recipe(stack) -> output ItemStack, seconds, rest of the input stack   (nil when the stack cannot be processed)
local function grinder_recipe(stack)
	local g = grind[stack:get_name()]
	if not g then return nil end
	local rest = ItemStack(stack); rest:take_item()
	return ItemStack(g.out), g.secs, rest
end
local function furnace_recipe(stack)
	local res, after = core.get_craft_result({ method = "cooking", width = 1, items = { stack } })
	if res.time <= 0 or res.item:is_empty() then return nil end
	return res.item, math.max(1, math.ceil(res.time / 2)), after.items[1]
end

local function register_machine(id, title, recipe, tiles, longdesc, tt)
	local function set_active(pos, on)
		local node = core.get_node(pos)
		local want = "redalert:" .. id .. (on and "_on" or "")
		if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
	end
	-- what the input slot would make now (nil when there is nothing to do)
	local function job(pos)
		local inv = core.get_meta(pos):get_inventory()
		local src = inv:get_stack("src", 1)
		if src:is_empty() then return nil end
		local out, secs, rest = recipe(src)
		if not out or not inv:room_for_item("dst", out) then return nil end
		return out, secs, rest, src:get_name()
	end
	local function wants(pos) return job(pos) ~= nil end
	local function step(pos, powered, _, show)
		local meta = core.get_meta(pos)
		local inv = meta:get_inventory()
		local progress, need = meta:get_float("progress"), meta:get_float("need")
		local out, secs, rest, item = job(pos)
		if not out then
			progress = 0
		else
			if item ~= meta:get_string("item") or need ~= secs then need = secs; progress = 0; meta:set_string("item", item) end -- the input changed
			if powered then -- without power the progress stays
				progress = progress + 1
				if progress >= need then
					inv:set_stack("src", 1, rest)
					inv:add_item("dst", out)
					progress = 0
				end
			end
		end
		meta:set_float("progress", progress); meta:set_float("need", need)
		meta:set_string("formspec", machine_formspec(title, need > 0 and progress / need or 0))
		show(title, (not out and S("Idle")) or (powered and S("Running")) or S("Waiting for power"))
		set_active(pos, out ~= nil and powered)
	end
	local def = {
		description = title,
		_tt_help = tt,
		_doc_items_longdesc = longdesc,
		paramtype2 = "facedir",
		groups = { pickaxey = 1, container = 4, unmovable_by_piston = 1 },
		is_ground_content = false,
		sounds = mcl_sounds.node_sound_metal_defaults(),
		_mcl_hardness = 3,
		_redalert = "machine",
		_redalert_step = step,
		_redalert_wants = wants,
		_mcl_redstone = { connects_to = function() return true end },
		drop = "redalert:" .. id,
		on_construct = function(pos)
			local meta = core.get_meta(pos)
			local inv = meta:get_inventory()
			inv:set_size("src", 1); inv:set_size("dst", 1)
			meta:set_string("formspec", machine_formspec(title, 0))
		end,
		after_dig_node = mcl_util.drop_items_from_meta_container({ "src", "dst" }),
		allow_metadata_inventory_put = function(pos, listname, index, stack, player)
			if core.is_protected(pos, player:get_player_name()) then return 0 end
			if listname == "src" and recipe(stack) then return stack:get_count() end
			return 0
		end,
		allow_metadata_inventory_take = function(pos, listname, index, stack, player)
			if core.is_protected(pos, player:get_player_name()) then return 0 end
			return stack:get_count()
		end,
		allow_metadata_inventory_move = function() return 0 end,
	}
	core.register_node("redalert:" .. id, table.merge(def, { tiles = { tiles.top, tiles.top, tiles.side, tiles.side, tiles.side, tiles.front_off } }))
	core.register_node("redalert:" .. id .. "_on", table.merge(def, {
		tiles = { tiles.top, tiles.top, tiles.side, tiles.side, tiles.side, tiles.front_on },
		light_source = 6,
		groups = table.merge(def.groups, { not_in_creative_inventory = 1 }),
	}))
end

-- the recipe book shows what the grinder makes
local book = core.global_exists("mcl_craftguide")
if book then mcl_craftguide.register_craft_type("redalert_grinder", { description = S("Redstone Grinder"), icon = "redalert_grinder_front_off.png" }) end
function redalert.grinder_book(input, out)
	if book then mcl_craftguide.register_craft({ type = "redalert_grinder", width = 1, items = { input }, output = out }) end
end
assert(loadfile(core.get_modpath("redalert") .. "/grinding.lua"))(grind, S)

register_machine("grinder", S("Redstone Grinder"), grinder_recipe,
	{ top = "redalert_grinder_top.png", side = "redalert_grinder_side.png", front_off = "redalert_grinder_front_off.png", front_on = "redalert_grinder_front_on.png" },
	S("Grinds iron, gold and copper ore (or raw ore) into 2 dust (4 s). Also, 2 s each: wheat into flour, cobblestone into gravel, gravel into flint, sandstone into 4 sand, sugar cane into 2 sugar, a bone into 4 bone meal, a blaze rod into 3 powder, a flower into double dye, wool into 3 string, a block of quartz into 4 quartz. Needs a powered network; 1 power per second of work."),
	S("Grinds ore into 2 dust and more (1 power per second)"))
register_machine("rsfurnace", S("Redstone Furnace"), furnace_recipe,
	{ top = "redalert_rsfurnace_top.png", side = "redalert_rsfurnace_side.png", front_off = "redalert_rsfurnace_front_off.png", front_on = "redalert_rsfurnace_front_on.png" },
	S("Cooks and smelts like a furnace, twice as fast, with power instead of fuel. Needs a powered network; 1 power per second of work."),
	S("Smelts twice as fast, no fuel (1 power per second)"))

-- machines that are not on a network never step: give placed ones the current screen
core.register_lbm({
	label = "Red Alert: refresh machine screens",
	name = "redalert:machine_screens",
	nodenames = { "redalert:grinder", "redalert:rsfurnace" },
	run_at_every_load = true,
	action = function(pos, node)
		core.get_meta(pos):set_string("formspec", machine_formspec(core.registered_nodes[node.name].description, 0))
	end,
})

core.register_craft({
	output = "redalert:grinder",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:flint", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
		{ "mcl_core:cobble", "mcl_core:cobble", "mcl_core:cobble" },
	},
})
core.register_craft({
	output = "redalert:rsfurnace",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_furnaces:furnace", "mcl_core:iron_ingot" },
		{ "mcl_redstone:redstone", "mcl_redstone:redstone", "mcl_redstone:redstone" },
	},
})
