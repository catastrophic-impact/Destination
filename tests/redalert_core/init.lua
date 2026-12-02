local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			-- row 0: block - wire - wire - lamp ; battery touches the second wire from z=1 side
			core.set_node(P(1, 0), { name = "mcl_redstone:wire_0f" }); core.set_node(P(2, 0), { name = "mcl_redstone:wire_0f" })
			core.set_node(P(3, 0), { name = "mcl_redstone_lamp:lamp_off" })
			core.set_node(P(0, 0), { name = "mcl_redstone_torch:redstoneblock" })
			core.set_node(P(2, 1), { name = "redalert:battery_0" }); core.set_node(P(3, 1), { name = "redalert:wire", param2 = 1 }) -- power wire from the battery to the lamp
			-- generator touching the battery
			core.set_node(P(2, 2), { name = "redalert:generator" })
			core.after(3, function()
				local ch, alive = redalert.charge_at(P(3, 0))
				check("lamp is on a network with an empty battery: dead", core.get_node(P(3, 0)).name == "mcl_redstone_lamp:lamp_off" and not alive, "charge " .. ch)
				-- fuel the generator
				core.get_meta(P(2, 2)):get_inventory():set_stack("src", 1, ItemStack("mcl_core:coal_lump 2"))
				core.after(6, function()
					local ch2, alive2 = redalert.charge_at(P(3, 0))
					log("DIAG after 6 s: charge " .. ch2 .. " alive " .. tostring(alive2) .. " lamp " .. core.get_node(P(3, 0)).name .. " battery " .. core.get_node(P(2, 1)).name .. " gen " .. core.get_node(P(2, 2)).name .. " coal left " .. core.get_meta(P(2, 2)):get_inventory():get_stack("src", 1):get_count())
					check("generator charged the battery (~5/s)", ch2 >= 15 and ch2 <= 45, "charge " .. ch2)
					check("battery node shows charging/level", core.get_node(P(2, 1)).name:find("battery_[1-4]") ~= nil)
					check("lamp lights once the battery has charge", core.get_node(P(3, 0)).name == "mcl_redstone_lamp:lamp_on")
					check("generator is in its burning form", core.get_node(P(2, 2)).name == "redalert:generator_on")
					-- drain: take the generator away, watch the charge fall by ~1 per consumer per second (lamp + block source)
					core.remove_node(P(2, 2))
					core.after(1.5, function()
						local a = redalert.charge_at(P(3, 0))
						core.after(5, function()
							local b, alive3, _, cost = redalert.charge_at(P(3, 0))
							log("DIAG drain: charge " .. a .. " -> " .. b .. " over 5 s, last cost/s " .. tostring(cost))
							check("circuit drains power while on", b < a and a - b <= 5 * 3 + 3)
							-- empty the battery: everything must switch off by itself
							local bp = P(2, 1)
							core.get_meta(bp):set_int("charge", 1)
							core.after(4, function()
								local c, alive4 = redalert.charge_at(P(3, 0))
								log("DIAG empty: charge " .. c .. " alive " .. tostring(alive4) .. " lamp " .. core.get_node(P(3, 0)).name)
								check("an empty battery kills the network and the lamp goes off", c == 0 and core.get_node(P(3, 0)).name == "mcl_redstone_lamp:lamp_off")
								log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
