local function log(s) core.log("action", "[IMM_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function craft(items)
	local out = core.get_craft_result({ method = "normal", width = 3, items = items })
	return out.item:to_string()
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		check("wool -> 3 string", craft({ "mcl_wool:red" }) == "mcl_mobitems:string 3", craft({ "mcl_wool:red" }))
		check("3 string -> white wool", craft({ "mcl_mobitems:string", "mcl_mobitems:string", "mcl_mobitems:string" }) == "mcl_wool:white", craft({ "mcl_mobitems:string", "mcl_mobitems:string", "mcl_mobitems:string" }))
		check("rotten flesh -> leather", craft({ "mcl_mobitems:rotten_flesh" }) == "mcl_mobitems:leather", craft({ "mcl_mobitems:rotten_flesh" }))
		local a = craft({ "mcl_core:cobble", "", "", "mcl_core:stick", "", "", "mcl_core:paper", "", "" })
		check("cobble/stick/paper -> 4 arrows", a == "mcl_bows:arrow 4", a)
		check("flint arrow still works", craft({ "mcl_core:flint", "", "", "mcl_core:stick", "", "", "mcl_mobitems:feather", "", "" }) == "mcl_bows:arrow 4")
		check("sand + bone meal -> quartz", craft({ "mcl_core:sand", "mcl_bone_meal:bone_meal" }) == "mcl_nether:quartz", craft({ "mcl_core:sand", "mcl_bone_meal:bone_meal" }))
		check("red sand + bone meal -> quartz", craft({ "mcl_core:redsand", "mcl_bone_meal:bone_meal" }) == "mcl_nether:quartz", craft({ "mcl_core:redsand", "mcl_bone_meal:bone_meal" }))
		check("gravel + bone meal -> nothing", craft({ "mcl_core:gravel", "mcl_bone_meal:bone_meal" }) == "")
		check("bone meal still white dye (alias)", core.registered_aliases["mcl_dye:white"] == "mcl_bone_meal:bone_meal" or core.registered_items["mcl_dyes:white"] ~= nil)
		-- wheat does not grow
		local pos = vector.round(player:get_pos()); pos.y = pos.y - 1; pos.x = pos.x + 3
		core.set_node(pos, { name = "mcl_farming:soil_wet" })
		local above = vector.offset(pos, 0, 1, 0)
		core.set_node(above, { name = "mcl_farming:wheat_1" })
		local st = ItemStack("mcl_bone_meal:bone_meal 5")
		core.registered_items["mcl_bone_meal:bone_meal"].on_place(st, player, { type = "node", under = above, above = vector.offset(above, 0, 1, 0) })
		check("wheat stays stage 1 after bone meal", core.get_node(above).name == "mcl_farming:wheat_1", core.get_node(above).name)
		check("bone meal not used up", st:get_count() == 5, tostring(st:get_count()))
		local grass = vector.offset(pos, 0, -3, 0)
		-- chicken feathers: fast-forward the timer
		local ch = core.add_entity(vector.offset(pos, 0, 3, 0), "mobs_mc:chicken")
		core.after(1, function()
			local le = ch:get_luaentity()
			check("chicken exists", le ~= nil)
			if le then
				le.egg_timer = 100000; le._feather_timer = 0.1
				core.after(1.5, function()
					local found = 0
					for _, o in ipairs(core.get_objects_inside_radius(ch:get_pos(), 6)) do
						local e = o:get_luaentity()
						if e and e.name == "__builtin:item" and e.itemstring:find("feather") then found = found + 1 end
					end
					check("chicken dropped a feather", found == 1, tostring(found))
					log("SCENARIO_DONE")
					core.after(1, core.request_shutdown)
				end)
			end
		end)
	end)
end)
