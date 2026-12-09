-- Red Alert Auto Crafter: a 3x3 grid of samples (list "filter": marks only, nothing is used up) says what to craft; the
-- ingredients come from 9 storage slots (list "src") and the result goes to list "dst". 2 s and 1 power per second per craft.
-- Only the exact sample items are used, and only plain ones (no metadata: a filled shulker box or a named item stays).
-- Mineclonia's craft hooks (core.register_on_craft) do not run here.
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize
local SECONDS = 2
local GRID, STORE, OUT = 9, 9, 3
local TITLE = S("Auto Crafter")
local marks = dofile(core.get_modpath("redalert") .. "/sorting.lua") -- sample slots behave like a Power Hopper's

local function plain(stack) return next(stack:get_meta():to_table().fields) == nil end

local function add_to(list, stack)
	for i = 1, #list do
		stack = list[i]:add_item(stack)
		if stack:is_empty() then return true end
	end
	return false
end

-- one craft, worked out on copies: the new storage and output lists, or nil when it cannot be done now
local function plan(inv)
	if inv:is_empty("filter") then return nil end
	local src, grid = inv:get_list("src"), {}
	for i = 1, GRID do
		local want = inv:get_stack("filter", i):get_name()
		grid[i] = ItemStack()
		if want ~= "" then
			for _, stack in ipairs(src) do
				if stack:get_name() == want and plain(stack) then grid[i] = stack:take_item(); break end
			end
			if grid[i]:is_empty() then return nil end
		end
	end
	local res, after = core.get_craft_result({ method = "normal", width = 3, items = grid })
	if res.item:is_empty() then return nil end
	local dst = inv:get_list("dst")
	if not add_to(dst, res.item) then return nil end
	for _, list in ipairs({ res.replacements or {}, after.items }) do -- empty buckets and the like
		for _, left in ipairs(list) do
			if not left:is_empty() and not add_to(dst, left) then return nil end
		end
	end
	return src, dst
end

-- what the samples make (for the window)
local function result_of(inv)
	local grid = {}
	for i = 1, GRID do grid[i] = inv:get_stack("filter", i) end
	return core.get_craft_result({ method = "normal", width = 3, items = grid }).item
end

local function refresh(pos)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local made = result_of(inv)
	local need = meta:get_float("progress") / SECONDS
	local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(C(mcl_formspec.label_color, text)) .. "]" end
	meta:set_string("formspec", table.concat({
		"formspec_version[4]", "size[11.75,12.35]",
		label(0.375, 0.375, TITLE),
		label(0.375, 0.9, S("Samples (the recipe)")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 1.2, 3, 3), "list[context;filter;0.375,1.2;3,3;]",
		"image[4.4,2.45;1.5,1;gui_furnace_arrow_bg.png^[lowpart:" .. math.floor(need * 100) .. ":gui_furnace_arrow_fg.png^[transformR270]",
		made:is_empty() and label(4.4, 1.9, inv:is_empty("filter") and "" or S("No recipe"))
			or "item_image[4.65,1.35;1,1;" .. F(made:to_string()) .. "]",
		label(6.5, 2.15, S("Output")),
		mcl_formspec.get_itemslot_bg_v4(6.5, 2.45, OUT, 1), "list[context;dst;6.5,2.45;" .. OUT .. ",1;]",
		label(0.375, 5.1, S("Ingredients")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 5.4, STORE, 1), "list[context;src;0.375,5.4;" .. STORE .. ",1;]",
		label(0.375, 6.9, S("Inventory")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.2, 9, 3), "list[current_player;main;0.375,7.2;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 11.0, 9, 1), "list[current_player;main;0.375,11.0;9,1;]",
		"listring[context;dst]", "listring[current_player;main]", "listring[context;src]", "listring[current_player;main]",
	}))
end

-- Hoppers may put in any item, but they leave one empty slot free for every sample item the storage has none of, so one
-- plentiful ingredient cannot crowd out the others.
local function takes(inv, stack)
	local missing, name = {}, stack:get_name()
	for i = 1, GRID do
		local want = inv:get_stack("filter", i):get_name()
		if want ~= "" and want ~= name then missing[want] = true end
	end
	local empty = 0
	for _, have in ipairs(inv:get_list("src")) do
		if have:is_empty() then empty = empty + 1
		else
			missing[have:get_name()] = nil
			if have:get_name() == name and have:item_fits(stack:peek_item()) then return true end
		end
	end
	local reserved = 0
	for _ in pairs(missing) do reserved = reserved + 1 end
	return empty > reserved
end
local function hopper_slot(from, pos)
	local from_inv, inv = core.get_meta(from):get_inventory(), core.get_meta(pos):get_inventory()
	for i, stack in ipairs(from_inv:get_list("main") or {}) do
		if not stack:is_empty() and takes(inv, stack) then return i, from_inv, inv end
	end
end
local function allow_hopper_in(from, pos) return hopper_slot(from, pos) ~= nil end

local function job(pos) return plan(core.get_meta(pos):get_inventory()) end

local function set_active(pos, on)
	local node = core.get_node(pos)
	local want = "redalert:autocrafter" .. (on and "_on" or "")
	if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
end

local function step(pos, powered, _, show)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local progress = meta:get_float("progress")
	local src, dst = plan(inv)
	if not src then
		progress = 0
	elseif powered then -- without power the progress stays
		progress = progress + 1
		if progress >= SECONDS then
			inv:set_list("src", src)
			inv:set_list("dst", dst)
			progress = 0
		end
	end
	meta:set_float("progress", progress)
	refresh(pos)
	show(TITLE, (not src and S("Idle")) or (powered and S("Running")) or S("Waiting for power"))
	set_active(pos, src ~= nil and powered)
end

-- a changed sample restarts the craft and shows at once, also off a network
local function changed(pos)
	core.get_meta(pos):set_float("progress", 0)
	refresh(pos)
end

local def = {
	description = TITLE,
	_tt_help = S("Crafts the recipe you lay out, over and over (2 power per craft)"),
	_doc_items_longdesc = S("Lay out a recipe with samples in the 3x3 grid (a sample is only a mark, nothing is used up) and put ingredients into its storage, by hand or with a hopper. It crafts on a powered network whenever it has the ingredients and room for the result: 2 s and 2 power per craft. Hoppers take the result out."),
	paramtype2 = "facedir",
	groups = { pickaxey = 1, container = 4, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "machine",
	_redalert_step = step,
	_redalert_wants = function(pos) return job(pos) ~= nil end,
	_redalert_can_take = allow_hopper_in,
	_mcl_allow_hopper_in = allow_hopper_in,
	_on_hopper_in = function(from, pos)
		local i, from_inv, inv = hopper_slot(from, pos)
		return i ~= nil and mcl_util.move_item(from_inv, "main", i, inv, "src")
	end,
	_mcl_redstone = { connects_to = function() return true end },
	drop = "redalert:autocrafter",
	on_construct = function(pos)
		local inv = core.get_meta(pos):get_inventory()
		inv:set_size("filter", GRID); inv:set_width("filter", 3)
		inv:set_size("src", STORE); inv:set_size("dst", OUT)
		refresh(pos)
	end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "src", "dst" }),
	-- player actions: the sample grid only marks (done inside marks.allow_*), the output only gives
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if listname == "dst" then return 0 end
		local count = marks.allow_put(pos, listname, index, stack, player)
		if listname == "filter" then changed(pos) end
		return count
	end,
	allow_metadata_inventory_take = function(pos, listname, index, stack, player)
		local count = marks.allow_take(pos, listname, index, stack, player)
		if listname == "filter" then changed(pos) end
		return count
	end,
	allow_metadata_inventory_move = function(pos, from_list, from_index, to_list, to_index, count, player)
		if to_list == "dst" and from_list ~= "dst" then return 0 end
		if from_list == "dst" and to_list == "filter" then return 0 end
		local n = marks.allow_move(pos, from_list, from_index, to_list, to_index, count, player)
		if from_list == "filter" or to_list == "filter" then changed(pos) end
		return n
	end,
	on_metadata_inventory_move = function(pos, from_list) if from_list == "filter" then refresh(pos) end end,
}

local function tiles(front) return { "redalert_autocrafter_top.png", "redalert_autocrafter_side.png", "redalert_autocrafter_side.png", "redalert_autocrafter_side.png", "redalert_autocrafter_side.png", front } end
core.register_node("redalert:autocrafter", table.merge(def, { tiles = tiles("redalert_autocrafter_front_off.png") }))
core.register_node("redalert:autocrafter_on", table.merge(def, {
	tiles = tiles("redalert_autocrafter_front_on.png"),
	light_source = 6,
	groups = table.merge(def.groups, { not_in_creative_inventory = 1 }),
	_doc_items_create_entry = false,
}))

core.register_craft({
	output = "redalert:autocrafter",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_crafting_table:crafting_table", "mcl_core:iron_ingot" },
		{ "mcl_redstone:redstone", "mcl_redstone:redstone", "mcl_redstone:redstone" },
	},
})
