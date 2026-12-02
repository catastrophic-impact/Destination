local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 6 do for y = 0, 4 do for z = -3, 6 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local p1, p2 = vector.offset(base, 0, 1, 0), vector.offset(base, 3, 1, 0)
			core.set_node(p1, { name = "redalert:battery_0" }); redalert.set_battery(p1, 321, false)
			local node = core.get_node(p1)
			local oldmeta = core.get_meta(p1):to_table().fields
			local drops = { ItemStack("redalert:battery_0") }
			core.registered_nodes[node.name].preserve_metadata(p1, node, oldmeta, drops)
			check("dropped item carries the charge", drops[1]:get_meta():get_int("charge") == 321, drops[1]:get_meta():get_string("description"):gsub("\n", " | "))
			-- an empty battery drops a plain item
			local d2 = { ItemStack("redalert:battery_0") }
			core.registered_nodes[node.name].preserve_metadata(p1, node, { charge = "0" }, d2)
			check("an empty battery drops a plain stack", d2[1]:get_meta():get_int("charge") == 0)
			core.set_node(p2, { name = "redalert:battery_0" })
			core.registered_nodes["redalert:battery_0"].after_place_node(p2, player, drops[1])
			check("placing the charged item restores the charge", core.get_meta(p2):get_int("charge") == 321 and core.get_node(p2).name:find("battery_[34]") ~= nil, core.get_node(p2).name)
			log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
		end)
	end)
end)
