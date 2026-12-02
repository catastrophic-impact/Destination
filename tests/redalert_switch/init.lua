local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 20 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			local N = function(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
			local function use(p) local n = core.get_node(p); core.registered_nodes[n.name].on_rightclick(p, n) end
			local W, PW = "mcl_redstone:wire_0f", "redalert:wire"
			-- crank: empty battery, a lever and a button touching it
			N(P(0, 0), "redalert:battery_0"); redalert.set_battery(P(0, 0), 0, false)
			N(P(1, 0), "mcl_lever:lever_off"); N(P(0, 1), "mcl_buttons:button_stone_off")
			-- gate: battery(charged) - power wire - lever - power wire - lamp; the lamp's signal comes over redstone wire
			N(P(0, 6), "redalert:battery_0"); redalert.set_battery(P(0, 6), 100, false)
			N(P(1, 6), PW); N(P(2, 6), "mcl_lever:lever_off"); N(P(3, 6), PW); N(P(4, 6), "mcl_redstone_lamp:lamp_off")
			N(P(4, 8), "mcl_redstone_torch:redstoneblock"); N(P(4, 7), W)
			core.after(3, function()
				local function ch() return core.get_meta(P(0, 0)):get_int("charge") end
				check("crank: starts empty", ch() == 0)
				use(P(1, 0))
				core.after(1.5, function()
					check("crank: lever turned on gives +1", ch() == 1, "charge " .. ch())
					use(P(0, 1))
					core.after(1.5, function()
						check("crank: button push gives +1 more", ch() == 2, "charge " .. ch())
						local function lamp() return core.get_node(P(4, 6)).name == "mcl_redstone_lamp:lamp_on" end
						check("gate: lever off = line cut, lamp dead", not lamp())
						use(P(2, 6))
						core.after(3, function()
							check("gate: lever on = line closed, lamp lit", lamp())
							use(P(2, 6))
							core.after(3, function()
								check("gate: lever off again = lamp dead", not lamp())
								log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
