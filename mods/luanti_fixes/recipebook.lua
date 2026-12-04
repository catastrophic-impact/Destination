-- Recipe book: it lists all recipes (no unlocking), and a button narrows it to what can be crafted right now from the
-- player's main inventory. The choice is kept per player. A "Used in" button switches the shown item between its recipes
-- and its uses, and a row of tabs narrows the item list to the categories of the Creative inventory.
local NAME, KEY, BUTTON = "Default progressive filter", "luanti_fixes:recipes_craftable", "luanti_fixes_recipes"
local S = core.get_translator("luanti_fixes")

-- the button's element() is not told who looks: remember whose book is being built
local viewer
local function craft_only(player) return player:get_meta():get_int(KEY) == 1 end

-- the book filters two kinds of lists: "recipes for this item" (the engine's list) and "recipes using this item". When only
-- craftable things are listed, an item must not appear just because it is an ingredient, so we mark the engine's lists.
local is_recipes = setmetatable({}, { __mode = "k" })
local all_recipes = core.get_all_craft_recipes
core.get_all_craft_recipes = function(...)
	local list = all_recipes(...)
	if list then is_recipes[list] = true end
	return list
end

local counts = {} -- player name -> item counts, kept for one server step (the book asks thousands of times)
local function have(player)
	local name = player:get_player_name()
	if not counts[name] then
		local c = {}
		for _, s in ipairs(player:get_inventory():get_list("main") or {}) do
			if not s:is_empty() then c[s:get_name()] = (c[s:get_name()] or 0) + s:get_count() end
		end
		counts[name] = c
		core.after(0, function() counts[name] = nil end)
	end
	return counts[name]
end

local function in_group(item, spec)
	for g in spec:sub(7):gmatch("[^,]+") do
		if core.get_item_group(item, g) == 0 then return false end
	end
	return true
end

local function craftable(recipe, inv)
	if recipe.type ~= "normal" then return false end
	local used, groups = {}, {}
	local function take(item)
		if (inv[item] or 0) <= (used[item] or 0) then return false end
		used[item] = (used[item] or 0) + 1
		return true
	end
	for _, want in pairs(recipe.items) do
		want = want:match("^%S*")
		if want:find("^group:") then groups[#groups + 1] = want
		elseif want ~= "" and not take(core.registered_aliases[want] or want) then return false end
	end
	for _, spec in ipairs(groups) do -- named items first, then the groups take from what is left
		local found = false
		for item in pairs(inv) do
			if in_group(item, spec) and take(item) then found = true; break end
		end
		if not found then return false end
	end
	return true
end

local function known(recipe)
	for _, item in pairs(recipe.items) do
		if not (core.registered_items[item] or item:find("^group:")) then return false end
	end
	return true
end

-- the categories, by the rules of Mineclonia's Creative tabs (its lists are not exported); Mobs is left out: eggs are not crafted
local function group(item, g) return core.get_item_group(item, g) ~= 0 end
local function is_redstone(d) return d._mcl_redstone or d.groups.redstone_wire end
local function is_tool(d) return (d.groups.tool or 0) ~= 0 or (d.tool_capabilities and d.tool_capabilities.damage_groups == nil) end
local function is_combat(d)
	local g = d.groups
	for _, k in ipairs({ "weapon", "weapon_ranged", "ammo", "combat_item" }) do if (g[k] or 0) ~= 0 then return true end end
	for _, k in ipairs({ "armor_head", "armor_torso", "armor_legs", "armor_feet", "horse_armor" }) do
		if (g[k] or 0) ~= 0 then return g.non_combat_armor ~= 1 end
	end
	return false
end
local categories = {
	{ id = "all", name = S("All"), icon = "mcl_compass:compass" },
	{ id = "blocks", name = S("Building Blocks"), icon = "mcl_core:brick_block", has = function(n) return group(n, "building_block") end },
	{ id = "deco", name = S("Decoration Blocks"), icon = "mcl_flowers:peony", has = function(n) return group(n, "deco_block") end },
	{ id = "redstone", name = S("Redstone"), icon = "mcl_redstone:redstone", has = function(_, d) return is_redstone(d) end },
	{ id = "rail", name = S("Transportation"), icon = "mcl_minecarts:golden_rail", has = function(n) return group(n, "transport") end },
	{ id = "food", name = S("Foodstuffs"), icon = "mcl_core:apple", has = function(n) return (group(n, "food") and not group(n, "brewitem")) or group(n, "eatable") end },
	{ id = "tools", name = S("Tools"), icon = "mcl_tools:axe_iron", has = function(_, d) return is_tool(d) end },
	{ id = "combat", name = S("Combat"), icon = "mcl_tools:sword_gold", has = function(_, d) return is_combat(d) end },
	{ id = "brew", name = S("Brewing"), icon = "mcl_potions:dragon_breath", has = function(n) return group(n, "brewitem") end },
	{ id = "matr", name = S("Materials"), icon = "mcl_core:stick", has = function(n) return group(n, "craftitem") end },
}
local by_id = {}
for _, c in ipairs(categories) do by_id[c.id] = c end
categories[#categories + 1] = { id = "misc", name = S("Miscellaneous"), icon = "mcl_buckets:bucket_lava", has = function(n, d)
	for _, c in ipairs(categories) do if c.id ~= "misc" and c.has and c.has(n, d) then return false end end
	return not group(n, "spawn_egg")
end }
by_id.misc = categories[#categories]

local function in_category(list, id)
	local c, out = by_id[id], {}
	for _, item in ipairs(list) do
		local d = core.registered_items[item]
		if d and c.has(item, d) then out[#out + 1] = item end
	end
	return out
end

local used, used_groups -- ingredient names and group specs of all recipes, filled on first use
local function has_uses(item)
	if not used then
		used, used_groups = {}, {}
		for name in pairs(core.registered_items) do
			for _, r in ipairs(name ~= "" and core.get_all_craft_recipes(name) or {}) do
				for _, want in pairs(r.items) do
					want = want:match("^%S*")
					if want:find("^group:") then used_groups[want] = true
					elseif want ~= "" then used[core.registered_aliases[want] or want] = true end
				end
			end
		end
	end
	if used[item] or mcl_util.is_fuel(item) then return true end
	for spec in pairs(used_groups) do if in_group(item, spec) then return true end end
	return false
end

-- the book's data of the screen being built (handed to our button's element() right before it is shown)
local shown

-- this takes the place of Mineclonia's progressive unlocking (same filter name)
mcl_craftguide.add_recipe_filter(NAME, function(recipes, player)
	viewer = player
	local only = craft_only(player)
	if only and not is_recipes[recipes] then return {} end
	local inv, list = only and have(player), {}
	for _, r in ipairs(recipes) do
		if known(r) and (not only or craftable(r, inv)) then list[#list + 1] = r end
	end
	return list
end)
-- paging does not run the filters; callbacks registered later run first, so this runs before the book answers
core.register_on_player_receive_fields(function(player, formname) if formname == "mcl_craftguide" then viewer = player end end)

-- the finished screen: our button and tabs, the narrowed list, and a fitting empty-list text (the book's talks about
-- collecting items). Wrapped once all mods are loaded, so every other screen change sees the final text.
core.register_on_mods_loaded(function()
	local show = core.show_formspec
	core.show_formspec = function(name, form, fs)
		if form == "mcl_craftguide" then
			local data, player = shown, core.get_player_by_name(name)
			shown = nil
			if data and player then
				local cat = data.category or "all"
				if cat ~= "all" then -- narrow the list the book just drew, then draw it again
					local list = in_category(data.items, cat)
					if #list ~= #data.items then
						data.items = list
						data.pagenum = math.max(1, math.min(data.pagenum, math.ceil(#list / (data.iX * (data.iX - 5)))))
						viewer = player
						fs = mcl_craftguide.make_formspec(name)
						shown = nil
					end
				end
				local iY, extra = data.iX - 5, {}
				-- "Used in": a second click on the shown item switches the book between recipes and uses; this button sends that click
				local item = data.query_item
				if item and data.recipes and not craft_only(player) and has_uses(item) then
					local label = data.show_usages and S("Recipes") or S("Used in")
					if not data.show_usages or core.get_all_craft_recipes(item) then
						extra[#extra + 1] = string.format("button[0,%f;1.7,0.8;%s_inv;%s]", iY + 2.45, item, core.formspec_escape(label))
					end
				end
				for i, c in ipairs(categories) do
					local x, y, id = 0.05 + (i - 1) * 0.84, iY + 4.35, "luanti_fixes_cat_" .. c.id
					extra[#extra + 1] = string.format("item_image_button[%f,%f;0.85,0.85;%s;%s;]tooltip[%s;%s]", x, y, c.icon, id, id, core.formspec_escape(c.name))
					if c.id == cat then extra[#extra + 1] = string.format("box[%f,%f;0.72,0.8;#E8E8E8FF]", x - 0.055, y - 0.062) end
				end
				fs = fs:gsub("^size%[([%d%.]+),([%d%.]+)", function(w, h) return string.format("size[%s,%f", w, tonumber(h) + 1.25) end) .. table.concat(extra)
			end
			fs = fs:gsub("\27%(T@mcl_craftguide%)Collect items to reveal more recipes\27E", function() return core.formspec_escape(S("Nothing to craft with your items")) end)
		end
		return show(name, form, fs)
	end
end)

for _, c in ipairs(categories) do -- only the action: the tabs are drawn above, with their tooltips and highlight
	mcl_craftguide.add_formspec_element("luanti_fixes_cat_" .. c.id, {
		type = "button",
		element = function() return nil end,
		action = function(player, data)
			data.category = c.id
			data.pagenum, data.recipes, data.query_item, data.show_usages = 1, nil, nil, nil
			mcl_craftguide.show(player:get_player_name())
		end,
	})
end

mcl_craftguide.add_formspec_element(BUTTON, {
	type = "button",
	element = function(data)
		shown = data
		local only = viewer and viewer:is_player() and craft_only(viewer)
		return { 0, 8.45, 1.9, 0.8, core.formspec_escape(only and S("Can craft") or S("All recipes")) }
	end,
	action = function(player, data)
		player:get_meta():set_int(KEY, craft_only(player) and 0 or 1)
		data.pagenum, data.recipes, data.query_item, data.show_usages = 1, nil, nil, nil
		mcl_craftguide.show(player:get_player_name())
	end,
})
