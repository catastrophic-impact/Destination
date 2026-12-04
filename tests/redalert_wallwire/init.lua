local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, chat = false })
		if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		for x = -6, 6 do for z = 1, 10 do N(P(x, -1, z), "mcl_core:stone"); for y = 0, 7 do N(P(x, y, z), "air") end end end
		for x = -4, 4 do for y = 0, 4 do N(P(x, y, 6), "mcl_core:stonebrick") end; for z = 3, 5 do N(P(x, 4, z), "mcl_core:stonebrick") end end
		local function click(under, above)
			local left = core.registered_nodes["redalert:wire"].on_place(ItemStack("redalert:wire 5"), player, { type = "node", under = under, above = above })
			return core.get_node(above).name
		end
		core.after(1, function()
			-- battery on the floor, floor wire to the wall, up the wall, along the ceiling to a lamp fed by a redstone block
			N(P(-3, 0, 5), "redalert:battery_0"); redalert.set_battery(P(-3, 0, 5), 200, false)
			click(P(-2, -1, 5), P(-2, 0, 5))
			local floor = core.get_node(P(-2, 0, 5)).name
			local w
			for y = 1, 3 do w = click(P(-2, y, 6), P(-2, y, 5)) end
			for x = -1, 2 do click(P(x, 3, 6), P(x, 3, 5)) end
			local c = click(P(2, 4, 4), P(2, 3, 4))
			N(P(3, 3, 5), "mcl_redstone_lamp:lamp_off"); N(P(4, 3, 5), "mcl_redstone_torch:redstoneblock")
			check("clicking a floor places the floor wire", floor:find("^redalert:wire") ~= nil and not floor:find("face"), floor)
			check("clicking a wall places a wall wire", w == "redalert:wire_face_zp", w)
			check("clicking a ceiling places a ceiling wire", c == "redalert:wire_face_up", c)
			core.after(5, function()
				check("power climbs the wall to a lamp", core.get_node(P(3, 3, 5)).name == "mcl_redstone_lamp:lamp_on", core.get_node(P(3, 3, 5)).name)
				check("wall and ceiling wire light up", core.get_node(P(0, 3, 5)).param2 == 1 and core.get_node(P(2, 3, 4)).param2 == 1, core.get_node(P(0, 3, 5)).param2 .. " " .. core.get_node(P(2, 3, 4)).param2)
				player:set_pos(P(0, 1, 0)); player:set_look_horizontal(0); player:set_look_vertical(-0.2)
				core.after(3, function()
					log("SHOT_READY redalert_wallwire")
					core.after(11, function()
						core.dig_node(P(2, 3, 6))
						check("a wire falls off when its block is dug", core.get_node(P(2, 3, 5)).name == "air", core.get_node(P(2, 3, 5)).name)
						log("SHOTS_DONE"); log("SCENARIO_DONE"); core.request_shutdown("done")
					end)
				end)
			end)
		end)
	end)
end)
