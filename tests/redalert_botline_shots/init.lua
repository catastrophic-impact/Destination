local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local IDS = { "sentry", "forester", "harvest", "miner" }
local BOTS = { "sentry_bot", "forester_bot", "farmer_bot", "mining_bot" }
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function() player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false }); if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end end)
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -9, 24 do for z = -2, 10 do for y = 0, 8 do core.set_node(P(x, y, z), { name = "air" }) end end end
		local inv, all = player:get_inventory(), {}
		inv:set_list("main", {})
		local function cart(id, x, z)
			core.set_node(P(x, 0, z), { name = "mcl_minecarts:rail" })
			local obj = core.add_entity(P(x, 0, z), "mcl_minecarts:redalert_" .. id .. "_minecart")
			all[#all + 1] = obj
			return obj:get_luaentity()
		end
		for i, id in ipairs(IDS) do cart(id, -5 + i * 2, 5); inv:set_stack("main", i, ItemStack("redalert:" .. id .. "_cart")) end
		for i, id in ipairs(BOTS) do
			local e = cart(id, -5 + i * 2, 3)
			core.after(1, function() e.object:set_yaw(math.rad(90)); e._ra_face = vector.new(0, 0, -1) end)
			inv:set_stack("main", i + 5, ItemStack("redalert:" .. id))
		end
		player:set_pos(P(0, 1.2, -1)); player:set_look_horizontal(0); player:set_look_vertical(0.3)
		core.after(5, function()
			log("SHOT_READY botline")
			core.after(11, function()
				for _, o in ipairs(all) do o:remove() end
				local function window()
					local at = P(0, 0, 3)
					core.set_node(at, { name = "redalert:bot_station" })
					local meta = core.get_meta(at)
					meta:get_inventory():set_list("grid", { ItemStack(""), ItemStack("redalert:wire"), ItemStack(""), ItemStack("mcl_redstone:redstone"), ItemStack("mcl_core:diamond"), ItemStack("mcl_redstone:redstone"), ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_core:iron_ingot") })
					inv:set_list("main", {})
					local fs = meta:get_string("formspec"):gsub("list%[context;", "list[nodemeta:" .. at.x .. "," .. at.y .. "," .. at.z .. ";")
					core.show_formspec("tester", "redalert_shot", fs)
					core.after(3, function() log("SHOT_READY botline_station"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
				end
				-- a tree north of an east-west track: the bot rides east, stops and turns left to chop it
				for x = 8, 22 do core.set_node(P(x, 0, 4), { name = "mcl_minecarts:rail" }) end
				for y = 0, 4 do core.set_node(P(16, y, 5), { name = "mcl_trees:tree_oak" }) end
				for x = 15, 17 do for z = 5, 6 do for y = 3, 5 do if core.get_node(P(x, y, z)).name == "air" then core.set_node(P(x, y, z), { name = "mcl_trees:leaves_oak" }) end end end end
				player:set_pos(P(13, 1.2, 0)); player:set_look_horizontal(math.rad(-32)); player:set_look_vertical(0.1)
				core.after(2, function()
					local e = cart("forester_bot", 11, 4)
					e._redalert_found = true
					redalert.cart_give_battery(e, "copper", 200)
					redalert.cart_give_tool(e, "axe", "mcl_tools:axe_wood")
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					local function wait(n)
						if e._redalert_job and e._redalert_job.tree then core.after(2, function() log("SHOT_READY botline_chop"); core.after(11, window) end)
						elseif n < 40 then core.after(0.5, function() wait(n + 1) end)
						else log("SHOTS_DONE"); core.request_shutdown("no chop") end
					end
					wait(0)
				end)
			end)
		end)
	end)
end)
