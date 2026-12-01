local function log(s) core.log("action", "[GAMEMODE_PLAY_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local pos = vector.add(vector.round(player:get_pos()), {x = 3, y = 0, z = 0})
		local function dig_count(mode)
			mcl_gamemode.set_gamemode(player, mode)
			for _, o in ipairs(core.get_objects_inside_radius(pos, 6)) do local e = o:get_luaentity(); if e and e.name == "__builtin:item" then o:remove() end end
			player:get_inventory():set_list("main", {})
			core.set_node(pos, {name = "mcl_core:dirt"})
			player:set_wielded_item(ItemStack(""))
			local node = core.get_node(pos)
			core.node_dig(pos, node, player)
			local inv = player:get_inventory():contains_item("main", "mcl_core:dirt")
			local items = 0
			for _, o in ipairs(core.get_objects_inside_radius(pos, 3)) do local e = o:get_luaentity(); if e and e.name == "__builtin:item" then items = items + 1 end end
			log("DIAG " .. mode .. ": in inventory=" .. tostring(inv) .. " dropped item entities=" .. items)
			return inv, items
		end
		log("DIAG world creative=" .. tostring(core.is_creative_enabled("")))
		local s_inv, s_items = dig_count("survival")
		check("survival player in creative world: dirt drops as an item (not auto-added)", s_items >= 1 and not s_inv)
		local c_inv, c_items = dig_count("creative")
		check("creative player: dirt goes straight to inventory, no item entity", c_inv and c_items == 0)
		mcl_gamemode.set_gamemode(player, "survival")
		-- inventory formspec
		mcl_gamemode.set_gamemode(player, "survival")
		local f = mcl_inventory.update_inventory_formspec and (function() mcl_inventory.update_inventory_formspec(player); return player:get_inventory_formspec() end)()
		local s_form = f or ""
		mcl_gamemode.set_gamemode(player, "creative")
		mcl_inventory.update_inventory_formspec(player)
		local c_form = player:get_inventory_formspec()
		log("DIAG formspec sizes survival=" .. #s_form .. " creative=" .. #c_form)
		check("inventory formspec differs between survival and creative", s_form ~= c_form and #s_form > 0)
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
