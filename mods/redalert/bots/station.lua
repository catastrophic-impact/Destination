-- Bot Station: builds bots from parts and repairs broken ones. A machine on a power network: 1 power per second of work. The parts may
-- lie anywhere in the grid. Bots are listed in B.bots, so later bots only add an entry there.
local B = ...
local S = B.S
local F = core.formspec_escape
local C = core.colorize
local NAME = "redalert:bot_station"
local SECS = 10

local function chosen(meta) return B.bots[meta:get_int("choice")] or B.bots[1] end

local function count(list, item)
	local n = 0
	for _, s in ipairs(list) do if s:get_name() == item then n = n + s:get_count() end end
	return n
end
local function has(list, parts)
	for _, p in ipairs(parts) do if count(list, p[1]) < p[2] then return false end end
	return true
end

-- the job in the grid: a repair when a broken bot with its parts lies there, else the chosen bot. Returns bot, parts, broken slot.
local function job(meta)
	local inv = meta:get_inventory()
	if not inv:get_stack("out", 1):is_empty() then return nil end
	local list = inv:get_list("grid")
	for _, bot in ipairs(B.bots) do
		for i, s in ipairs(list) do
			if s:get_name() == bot.broken then
				if has(list, bot.repair) then return bot, bot.repair, i end
				return nil
			end
		end
	end
	local bot = chosen(meta)
	if has(list, bot.parts) then return bot, bot.parts end
end

local function parts_text(parts)
	local t = {}
	for _, p in ipairs(parts) do
		local d = core.registered_items[p[1]]
		t[#t + 1] = p[2] .. " " .. (d and (d.short_description or d.description:match("^[^\n]*")) or p[1])
	end
	return t
end

local function refresh(pos, state)
	local meta = core.get_meta(pos)
	local bot = chosen(meta)
	local names, at = {}, 1
	for i, b in ipairs(B.bots) do names[i] = F(core.get_translated_string("", b.name)); if b == bot then at = i end end
	local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(C(mcl_formspec.label_color, text)) .. "]" end
	local function slot(list, x, y, w, h) return mcl_formspec.get_itemslot_bg_v4(x, y, w, h) .. "list[context;" .. list .. ";" .. x .. "," .. y .. ";" .. w .. "," .. h .. ";]" end
	local fs = {
		"formspec_version[4]", "size[11.75,11.4]",
		label(0.375, 0.375, S("Bot Station")),
		"dropdown[0.375,0.75;4,0.8;bot;" .. table.concat(names, ",") .. ";" .. at .. ";true]",
		slot("grid", 0.375, 1.85, 3, 3),
		"image[4.4,3.1;1.5,1;gui_furnace_arrow_bg.png^[lowpart:" .. math.floor(meta:get_int("progress") / SECS * 100) .. ":gui_furnace_arrow_fg.png^[transformR270]",
		slot("out", 6.4, 3.1, 1, 1),
		label(7.9, 1.2, S("Parts")),
		label(0.375, 5.6, state or ""),
		label(0.375, 6.1, S("Inventory")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 6.35, 9, 3), "list[current_player;main;0.375,6.35;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 10.2, 9, 1), "list[current_player;main;0.375,10.2;9,1;]",
		"listring[context;out]", "listring[current_player;main]", "listring[context;grid]", "listring[current_player;main]",
	}
	local y = 1.7
	for _, line in ipairs(parts_text(bot.parts)) do fs[#fs + 1] = label(7.9, y, line); y = y + 0.45 end
	fs[#fs + 1] = label(7.9, y + 0.25, S("Repair: broken bot and"))
	for _, line in ipairs(parts_text(bot.repair)) do y = y + 0.45; fs[#fs + 1] = label(7.9, y + 0.25, line) end
	meta:set_string("formspec", table.concat(fs))
end

local function step(pos, powered, wants, show)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local bot, parts, broken = job(meta)
	local progress = meta:get_int("progress")
	if not bot then progress = 0
	elseif powered then
		progress = progress + 1
		if progress >= SECS then
			local out = ItemStack(bot.item)
			if broken then -- the repaired bot keeps its battery and list
				local m = inv:get_stack("grid", broken):get_meta()
				out:get_meta():set_string("bot", m:get_string("bot"))
				local charge = m:get_string("description"):match("\n.*$")
				if charge then out:get_meta():set_string("description", core.registered_items[bot.item].description .. charge) end
				inv:set_stack("grid", broken, ItemStack())
			end
			for _, p in ipairs(parts) do
				local need = p[2]
				for i, s in ipairs(inv:get_list("grid")) do
					if need > 0 and s:get_name() == p[1] then
						need = need - s:take_item(need):get_count()
						inv:set_stack("grid", i, s)
					end
				end
			end
			inv:set_stack("out", 1, out)
			progress = 0
		end
	end
	meta:set_int("progress", progress)
	local state = (not wants and S("Idle")) or (powered and (broken and S("Repairing") or S("Building"))) or S("Waiting for power")
	refresh(pos, state)
	show(S("Bot Station"), state)
end

local function allowed(pos, player)
	if not core.is_protected(pos, player:get_player_name()) then return true end
	core.record_protection_violation(pos, player:get_player_name())
	return false
end
local function touched(pos) core.get_meta(pos):set_int("progress", 0); refresh(pos) end

core.register_node(NAME, {
	description = S("Bot Station"),
	_tt_help = S("Builds and repairs bots"),
	_doc_items_longdesc = S("Builds bots and repairs broken ones. Put the parts shown in its window anywhere into the grid and wait 10 seconds. Needs a powered network; 1 power per second of work."),
	paramtype2 = "facedir",
	tiles = { "redalert_botstation_top.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_rsfurnace_side.png", "redalert_botstation_front.png" },
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "machine",
	_redalert_priority = true,
	_redalert_step = step,
	_redalert_wants = function(pos) return job(core.get_meta(pos)) ~= nil end,
	_mcl_redstone = { connects_to = function() return true end },
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		local inv = meta:get_inventory()
		inv:set_size("grid", 9); inv:set_width("grid", 3); inv:set_size("out", 1)
		refresh(pos)
	end,
	on_receive_fields = function(pos, _, fields, player)
		local i = tonumber(fields.bot)
		if not i or not B.bots[i] or not allowed(pos, player) then return end
		if core.get_meta(pos):get_int("choice") ~= i then core.get_meta(pos):set_int("choice", i); touched(pos) end
	end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "grid", "out" }),
	allow_metadata_inventory_put = function(pos, listname, _, stack, player)
		if listname ~= "grid" or not allowed(pos, player) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_take = function(pos, _, _, stack, player)
		if not allowed(pos, player) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_move = function(pos, _, _, to, _, n, player)
		if to ~= "grid" or not allowed(pos, player) then return 0 end
		return n
	end,
	on_metadata_inventory_put = function(pos) touched(pos) end,
	on_metadata_inventory_take = function(pos, listname) if listname == "grid" then touched(pos) else refresh(pos) end end,
	on_metadata_inventory_move = function(pos) touched(pos) end,
})

core.register_craft({
	output = NAME,
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
		{ "redalert:wire", "mcl_crafting_table:crafting_table", "redalert:wire" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
	},
})

if core.global_exists("mcl_craftguide") then
	mcl_craftguide.register_craft_type("redalert_botstation", { description = S("Bot Station"), icon = "redalert_botstation_front.png" })
	local function book(output, parts, first)
		local items = { first }
		for _, p in ipairs(parts) do items[#items + 1] = p[1] .. " " .. p[2] end
		mcl_craftguide.register_craft({ type = "redalert_botstation", width = 3, items = items, output = output })
	end
	for _, bot in ipairs(B.bots) do book(bot.item, bot.parts); book(bot.item, bot.repair, bot.broken) end
end
