-- Legendary gear. A legendary is ANY base item (leather helmet ... netherite sword) carrying a god theme and 3 properties:
-- Unbreaking (always) + 2 properties drawn from the god's list for that kind of item. Properties are enchants or potion effects.
-- legendary.make(stack, opts) turns a stack into a legendary; legendary.get(stack) reads it back. Item meta "legendary:data" holds the data.
legendary = {}
local modpath = core.get_modpath("legendary")
local S = core.get_translator("legendary")
dofile(modpath .. "/themes.lua")
dofile(modpath .. "/core.lua")
dofile(modpath .. "/procs.lua")

-- /legendary [god]            turns the item in your hand into a legendary (a random god that fits, or the one you name)
-- /legendary give <item> [god]  gives a new legendary item
-- For creative players and operators; /legendary list shows the gods.
local function allowed(name) return core.is_creative_enabled(name) or core.check_player_privs(name, { server = true }) end
core.register_chatcommand("legendary", {
	params = "[god] | give <item> [god] | list", description = S("Make a legendary item (creative or server privilege)"),
	func = function(name, param)
		if not allowed(name) then return false, S("Only in creative mode or with the server privilege.") end
		local player = core.get_player_by_name(name)
		local a, b, c = param:match("^(%S*)%s*(%S*)%s*(%S*)")
		if a == "list" then return true, table.concat(legendary.theme_order, ", ") end
		local stack, god
		if a == "give" then
			stack, god = ItemStack(b), (c ~= "" and c or nil)
			if stack:is_empty() or not core.registered_items[b] then return false, S("unknown item: @1", b) end
		else
			stack, god = player:get_wielded_item(), (a ~= "" and a or nil)
			if stack:is_empty() then return false, S("Hold the item you want to make legendary, or use /legendary give <item>.") end
		end
		local res, why = legendary.make(stack, { theme = god })
		if not res then return false, tostring(why) end
		if a == "give" then
			local left = player:get_inventory():add_item("main", res)
			if not left:is_empty() then core.add_item(player:get_pos(), left) end
		else
			player:set_wielded_item(res)
		end
		return true, S("Made: @1", legendary.get(res).name)
	end,
})
