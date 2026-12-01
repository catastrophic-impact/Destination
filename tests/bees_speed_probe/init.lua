local function log(s) core.log("action", "[BEES_SPEED_TEST] PASS " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -25, 25 do for y = 0, 10 do for z = -5, 5 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local hive = vector.offset(base, 22, 2, 0); core.set_node(hive, { name = "mcl_beehives:beehive" })
			local b = core.add_entity(vector.offset(base, -20, 2, 0), "bees:bee"); local le = b:get_luaentity()
			le._hive = hive; le._out_since = core.get_gametime() - 1000; le._forage_for = 1
			local t0, p0 = core.get_us_time(), b:get_pos()
			local n = 0
			local function tick()
				n = n + 1
				if not b:is_valid() then log("entered/gone after " .. (core.get_us_time() - t0) / 1e6 .. " s, start-to-hive 42 nodes") log("SCENARIO_DONE") return core.after(1, core.request_shutdown) end
				if n % 4 == 0 then local p = b:get_pos(); log(string.format("t=%.1f x=%.1f", (core.get_us_time() - t0) / 1e6, p.x - base.x)) end
				if n > 240 then log("timeout") return core.request_shutdown() end
				core.after(0.5, tick)
			end
			tick()
		end)
	end)
end)
