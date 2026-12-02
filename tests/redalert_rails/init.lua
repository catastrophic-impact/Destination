local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 60 do for y = 0, 8 do for z = -3, 20 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			check("wood rail registered with its acceleration", core.registered_nodes["redalert:wood_rail"] and core.registered_nodes["redalert:wood_rail"]._rail_acceleration == -1.0)
			-- strip z=2: plain 0..50; z=6: wood 0..50; z=10: plain 0..4, wood 5..9, plain 10..50 (a cart leaving wood rail must go on)
			for x = 0, 50 do
				core.set_node(P(x, 1, 2), { name = "mcl_minecarts:rail" })
				core.set_node(P(x, 1, 6), { name = "redalert:wood_rail" })
				core.set_node(P(x, 1, 10), { name = (x >= 5 and x <= 9) and "redalert:wood_rail" or "mcl_minecarts:rail" })
			end
			local c = {}
			for i, z in ipairs({ 2, 6, 10 }) do c[i] = core.add_entity(P(0, 1.2, z), "mcl_minecarts:minecart") end
			core.after(1, function() for i = 1, 3 do mcl_minecarts:set_velocity(c[i]:get_luaentity(), vector.new(1, 0, 0), 6) end end)
			core.after(1.5, function() for i = 1, 3 do log("DIAG t=1.5 cart" .. i .. " x=" .. string.format("%.1f", c[i]:get_pos().x - base.x)) end end)
			core.after(10, function()
				local x = {}
				for i = 1, 3 do x[i] = c[i]:get_pos().x - base.x end
				log(string.format("DIAG stopped: plain x=%.1f, wood x=%.1f, plain-wood-plain x=%.1f", x[1], x[2], x[3]))
				check("wood rail stops a cart earlier than plain", x[2] < x[1] - 2)
				check("a cart rides from plain onto wood", x[3] > 5)
				check("a cart leaves wood rail onto plain (passes x=10)", x[3] > 10)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
