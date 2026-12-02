local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 10 do for y = 0, 12 do for z = -3, 10 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			core.set_timeofday(0.5)
			-- A: one battery, solar on top. B: row of 3 batteries, a solar on each. C: two stacked batteries, solar on top.
			core.place_node(P(0, 1, 0), { name = "redalert:battery_0" })
			core.place_node(P(0, 2, 0), { name = "redalert:solar" })
			for x = 4, 6 do core.place_node(P(x, 1, 0), { name = "redalert:battery_0" }) end
			for x = 4, 6 do core.place_node(P(x, 2, 0), { name = "redalert:solar" }) end
			core.place_node(P(0, 1, 5), { name = "redalert:battery_0" })
			core.place_node(P(0, 2, 5), { name = "redalert:battery_0" })
			core.place_node(P(0, 3, 5), { name = "redalert:solar" })
			local t = 0
			local function tick()
				t = t + 5
				local out = {}
				for _, c in ipairs({ { "A", P(0, 1, 0), P(0, 3, 0) }, { "B", P(4, 1, 0), P(4, 3, 0) }, { "C", P(0, 1, 5), P(0, 4, 5) } }) do
					local q = redalert.charge_at(c[2])
					out[#out + 1] = string.format("%s charge=%d light=%s node=%s", c[1], q, tostring(core.get_natural_light(c[3])), core.get_node(c[2]).name)
				end
				log("DIAG t=" .. t .. " " .. table.concat(out, " | "))
				if t < 30 then core.after(5, tick) return end
				check("A solar on one battery charges", redalert.charge_at(P(0, 1, 0)) >= 4)
				check("B three solars on three batteries charge", redalert.charge_at(P(4, 1, 0)) >= 12)
				check("C solar on stacked batteries charges", redalert.charge_at(P(0, 1, 5)) >= 4)
				log("DIAG infotext: " .. core.strip_escapes(core.get_meta(P(0, 1, 0)):get_string("infotext")):gsub("\n", " / "))
				local shares = {}
				for x = 4, 6 do shares[#shares + 1] = core.get_meta(P(x, 1, 0)):get_int("charge") end
				log("DIAG row shares " .. table.concat(shares, " "))
				check("row batteries share evenly", math.max(unpack(shares)) - math.min(unpack(shares)) <= 1)
				check("battery stays lit while the sun charges", core.get_node(P(0, 1, 0)).name:find("_c$") ~= nil)
				log("DIAG solar infotext: " .. core.strip_escapes(core.get_meta(P(0, 2, 0)):get_string("infotext")):gsub("\n", " / "))
				core.set_node(P(8, 1, 0), { name = "redalert:rsfurnace" })
				player:set_pos(P(8, 1, -2))
				log("DIAG furnace screen has hint: " .. tostring(core.get_meta(P(8, 1, 0)):get_string("formspec"):find("Redstone Generator") ~= nil))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end
			core.after(5, tick)
		end)
	end)
end)
