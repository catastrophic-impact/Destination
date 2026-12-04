local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 30 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
			local N = function(p, n) core.set_node(p, { name = n }) end
			local RB, W = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f"
			local function feed(z) N(P(0, z), RB); N(P(1, z), W); N(P(2, z), W) end
			-- 1: block - wire - wire - JUNCTION - lamp, charged battery touching the junction
			feed(0); N(P(3, 0), "redalert:junction"); N(P(4, 0), "mcl_redstone_lamp:lamp_off"); N(P(3, 1), "redalert:battery_0"); redalert.set_battery(P(3, 1), 100, false)
			-- 2: the same without a battery
			feed(6); N(P(3, 6), "redalert:junction"); N(P(4, 6), "mcl_redstone_lamp:lamp_off")
			-- 3: the battery reaches the junction only through two frames
			feed(12); N(P(3, 12), "redalert:junction"); N(P(4, 12), "mcl_redstone_lamp:lamp_off")
			N(P(3, 13), "redalert:frame"); N(P(3, 14), "redalert:frame"); N(P(3, 15), "redalert:battery_0"); redalert.set_battery(P(3, 15), 100, false)
			-- 4: junction feeds an iron door beside it (the door ignores signals through blocks)
			feed(18); N(P(3, 18), "redalert:junction"); N(P(4, 18), "mcl_doors:iron_door_b_1"); N(P(4, 18, 2), "mcl_doors:iron_door_t_1")
			N(P(3, 19), "redalert:battery_0"); redalert.set_battery(P(3, 19), 100, false)
			-- 5: lamp touching a frame that touches a charged battery, signal comes from a block directly on the lamp's other side? no: via wire
			feed(24); N(P(3, 24), "redalert:frame_stonebrick"); N(P(3, 25), "redalert:battery_0"); redalert.set_battery(P(3, 25), 100, false)
			N(P(3, 23), "mcl_redstone_lamp:lamp_off"); N(P(2, 23), W); N(P(1, 23), W); N(P(0, 23), RB) -- wire signal reaches the lamp at (3,23) from the side
			core.after(5, function()
				local function on(p) return core.get_node(p).name == "mcl_redstone_lamp:lamp_on" end
				check("0 an old frame name becomes the new frame", core.get_node(P(3, 24)).name == "redalert:frame", core.get_node(P(3, 24)).name)
				check("1 junction relays a wire signal to a lamp on a powered net", on(P(4, 0)))
				check("2 without power the junction passes the signal but the lamp stays dark", not on(P(4, 6)), "lamp=" .. core.get_node(P(4, 6)).name .. " junction=" .. core.get_node(P(3, 6)).name)
				check("3 frames conduct power from the battery to the junction", on(P(4, 12)))
				local ok, open = pcall(mcl_doors.is_open, P(4, 18))
				check("4 junction opens the door beside it", ok and open, tostring(open))
				check("5 lamp beside a powered frame lights from a wire signal", on(P(3, 23)))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
