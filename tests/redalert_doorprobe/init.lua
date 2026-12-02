local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, -6))
		core.after(1, function()
			for x = -3, 90 do for y = -4, 8 do for z = -3, 8 do core.set_node(vector.offset(base, x, y, z), { name = y <= -1 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
			local rs = "mcl_redstone_torch:redstoneblock"
			local wall = core.dir_to_wallmounted(vector.new(0, 0, 1)) -- attached to the block behind (z+)
			local cases = {}
			local function door(i, desc, setup)
				local xc = i * 10
				for x = xc - 2, xc + 2 do for y = 0, 3 do N(P(x, y, 4), "mcl_core:stonebrick") end end
				N(P(xc, 1, 4), "mcl_doors:iron_door_b_1"); N(P(xc, 2, 4), "mcl_doors:iron_door_t_1")
				setup(xc)
				cases[#cases + 1] = { desc = desc, xc = xc, i = i }
			end
			door(0, "control: redstone block directly in front of the door cell", function(xc) N(P(xc, 1, 3), rs) end)
			door(1, "redstone block against a side post (post between)", function(xc) N(P(xc - 2, 1, 4), rs) end)
			door(2, "wire on the floor in front of the door, fed by a block", function(xc) N(P(xc, 1, 3), "mcl_redstone:redstone"); N(P(xc, 1, 2), rs) end)
			door(3, "wire BELOW the threshold block, fed by a block", function(xc) N(P(xc, -1, 4), "mcl_redstone:redstone"); N(P(xc + 1, -1, 4), rs) end)
			door(4, "button pressed on the side post's front face", function(xc) N(P(xc - 1, 1, 3), "mcl_buttons:button_stone_off", wall) end)
			door(5, "lever switched on the side post's front face", function(xc) N(P(xc - 1, 1, 3), "mcl_lever:lever_off", wall) end)
			door(6, "redstone block on top of the lintel", function(xc) N(P(xc, 4, 4), rs) end)
			door(7, "redstone block below the threshold", function(xc) N(P(xc, -1, 4), rs); end)
			door(8, "wire on the floor beside the door pointing at the side post", function(xc) N(P(xc - 2, 1, 3), "mcl_redstone:redstone"); N(P(xc - 3, 1, 3), rs); N(P(xc - 1, 1, 3), "mcl_redstone:redstone") end)
			core.after(1, function()
				for _, c in ipairs(cases) do
					local p = P(c.xc - 1, 1, 3)
					if c.i == 4 or c.i == 5 then local n = core.get_node(p); local d = core.registered_nodes[n.name]; d.on_rightclick(p, n, player) end
				end
				core.after(4, function()
					for _, c in ipairs(cases) do
						local ok, open = pcall(mcl_doors.is_open, P(c.xc, 1, 4))
						log(string.format("DIAG case %d: %s -> door %s", c.i, c.desc, ok and (open and "OPEN" or "closed") or ("error " .. tostring(open))))
					end
					for _, i in ipairs({ 4, 5 }) do
						local xc = i * 10
						log(string.format("DIAG case %d state: switch=%s, power at post=%s, power at door=%s", i, core.get_node(P(xc - 1, 1, 3)).name, tostring(mcl_redstone.get_power(P(xc - 1, 1, 4))), tostring(mcl_redstone.get_power(P(xc, 1, 4)))))
					end
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
