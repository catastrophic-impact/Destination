-- the grinder's extra recipes, run in real powered grinders
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local CASES = {
	{ "mcl_farming:wheat_item", "redalert:flour", 1 },
	{ "mcl_core:gravel", "mcl_core:flint", 1 },
	{ "mcl_core:cobble", "mcl_core:gravel", 1 },
	{ "mcl_core:sandstone", "mcl_core:sand", 4 },
	{ "mcl_core:reeds", "mcl_core:sugar", 2 },
	{ "mcl_mobitems:bone", "mcl_bone_meal:bone_meal", 4 },
	{ "mcl_mobitems:blaze_rod", "mcl_mobitems:blaze_powder", 3 },
	{ "mcl_nether:quartz_block", "mcl_nether:quartz", 4 },
	{ "mcl_flowers:poppy", "mcl_dyes:red", 2 },
	{ "mcl_flowers:peony", "mcl_dyes:pink", 4 },
	{ "mcl_wool:blue", "mcl_mobitems:string", 3 },
	{ "mcl_core:stone_with_iron", "redalert:dust_iron", 2 },
}
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 8, 0))
		core.after(1, function()
			for x = -3, 40 do for y = 0, 3 do for z = -3, 6 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local list = {}
			for i, c in ipairs(CASES) do
				local p = vector.offset(base, i * 3, 1, 0)
				core.set_node(p, { name = "redalert:grinder" })
				core.set_node(vector.offset(p, 0, 0, 1), { name = "redalert:battery_0" })
				redalert.set_battery(vector.offset(p, 0, 0, 1), 500)
				check(c[1] .. " is a real item", core.registered_items[c[1]] ~= nil and core.registered_items[c[2]] ~= nil)
				core.get_meta(p):get_inventory():set_stack("src", 1, ItemStack(c[1]))
				list[i] = p
			end
			core.after(9, function()
				for i, c in ipairs(CASES) do
					local inv = core.get_meta(list[i]):get_inventory()
					local out, src = inv:get_stack("dst", 1), inv:get_stack("src", 1)
					check(c[1] .. " gives " .. c[3] .. " " .. c[2], src:is_empty() and out:get_name() == c[2] and out:get_count() == c[3], out:to_string() .. " / left " .. src:to_string())
				end
				local bread = core.get_craft_result({ method = "normal", width = 2, items = { ItemStack("redalert:flour"), ItemStack("redalert:flour") } })
				check("2 flour craft into bread", bread.item:get_name() == "mcl_farming:bread", bread.item:to_string())
				local carpet = core.registered_nodes["redalert:grinder"].allow_metadata_inventory_put(list[1], "src", 1, ItemStack("mcl_wool:blue_carpet"), player)
				check("carpet is not ground into string", carpet == 0, tostring(carpet))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
