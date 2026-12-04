-- Recipe book: it lists all recipes (no unlocking), and a button narrows it to what can be crafted right now from the
-- player's main inventory. The choice is kept per player.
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

-- the book's empty-list text talks about collecting items
local show = core.show_formspec
core.show_formspec = function(name, form, fs)
	if form == "mcl_craftguide" then
		fs = fs:gsub("\27%(T@mcl_craftguide%)Collect items to reveal more recipes\27E", function() return core.formspec_escape(S("Nothing to craft with your items")) end)
	end
	return show(name, form, fs)
end

mcl_craftguide.add_formspec_element(BUTTON, {
	type = "button",
	element = function()
		local only = viewer and viewer:is_player() and craft_only(viewer)
		return { 0, 8.45, 1.9, 0.8, core.formspec_escape(only and S("Can craft") or S("All recipes")) }
	end,
	action = function(player, data)
		player:get_meta():set_int(KEY, craft_only(player) and 0 or 1)
		data.pagenum, data.recipes, data.query_item, data.show_usages = 1, nil, nil, nil
		mcl_craftguide.show(player:get_player_name())
	end,
})
