-- lt scene creative_swap_shots, then lt ptr / lt snap. Logs hotbar, rest of main and the first catalog slots on every change.
local function log(s) core.log("action", "[CSWAP] " .. s) end
local items = { "mcl_core:dirt", "mcl_core:cobble", "mcl_core:apple", "mcl_core:stick", "mcl_core:coal_lump", "mcl_core:iron_ingot", "mcl_core:gold_ingot", "mcl_core:diamond", "mcl_core:flint" }
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local inv = player:get_inventory()
		local list = {}
		for i = 1, inv:get_size("main") do list[i] = items[i] and (items[i] .. " " .. i) or "" end
		inv:set_list("main", list)
		mcl_gamemode.set_gamemode(player, "creative")
		mcl_inventory.set_creative_formspec(player)
		core.show_formspec("tester", "", player:get_inventory_formspec())
		local last
		local function tick()
			local cat = core.get_inventory({ type = "detached", name = "creative_tester" })
			local h, r, c = {}, {}, {}
			for i = 1, 9 do h[i] = inv:get_stack("main", i):to_string() end
			for i = 10, inv:get_size("main") do local s = inv:get_stack("main", i); if not s:is_empty() then r[#r + 1] = i .. "=" .. s:to_string() end end
			for i = 1, 3 do c[i] = cat:get_stack("main", i):to_string() end
			local line = "hotbar [" .. table.concat(h, ", ") .. "] rest {" .. table.concat(r, ", ") .. "} catalog [" .. table.concat(c, ", ") .. "]"
			if line ~= last then last = line; log(line) end
			core.after(0.3, tick)
		end
		tick()
		log("SHOT_READY open")
	end)
end)

-- probe: every allow/action step of a click, and every field the screen sends
core.register_on_mods_loaded(function()
	core.register_allow_player_inventory_action(function(_, action, _, i) log(("player allow %s %s %s %s"):format(action, i.listname or i.from_list, tostring(i.index or i.from_index), i.stack and i.stack:to_string() or "")) end)
end)
core.register_on_player_receive_fields(function(_, formname, f) log("fields '" .. formname .. "' " .. core.serialize(f)) end)
core.register_on_joinplayer(function(player)
	core.after(13, function() log("formspec bytes " .. #player:get_inventory_formspec() .. " catalog size " .. core.get_inventory({ type = "detached", name = "creative_tester" }):get_size("main")) end)
end)
-- the mouse tool cannot type: clicking the combat tab runs a search for "copper ing" (one result)
core.register_on_player_receive_fields(function(player, formname, f)
	if formname ~= "" or not f.combat then return end
	core.after(0.5, function()
		for _, fn in ipairs(core.registered_on_player_receive_fields) do fn(player, "", { search = "copper ing", key_enter = "true", key_enter_field = "search" }) end
		log("searched, catalog size " .. core.get_inventory({ type = "detached", name = "creative_tester" }):get_size("main"))
	end)
end)
