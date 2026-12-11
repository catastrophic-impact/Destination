-- Charger scan and status line (charging rework step 1): reads only. Each scenario is a flat strip of rail.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 40, 8, -8))
		core.after(1, function()
			for x = -3, 100 do for z = -8, 60 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			local function line(x1, x2, z) for x = x1, x2 do core.set_node(P(x, z), { name = "mcl_minecarts:rail" }) end end
			local function station(x, z, powered)
				core.set_node(P(x, z), { name = "redalert:station_rail" })
				if powered then core.set_node(P(x, z + 1), { name = "redalert:battery_0" }); redalert.set_battery(P(x, z + 1), 500, false) end
			end
			local function bot(x, z, charge)
				local e = core.add_entity(P(x, z), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				if charge ~= false then redalert.cart_give_battery(e, "diamond") end
				return e
			end
			-- A: a line of 10, powered station at the west end, bot in the middle
			line(0, 9, 0); station(0, 0, true)
			-- B: a line of 10, powered station at x=3, bot riding east towards the dead end at x=9 (the path turns back)
			line(0, 9, 6); station(3, 6, true)
			-- C: a line of 81, station at x=0; bots at 64 and 65
			line(0, 80, 12); station(0, 12, true)
			-- D: station without power
			line(0, 9, 18); station(0, 18, false)
			-- E: a loop 10 x 10 with a station on it, bot riding
			for i = 0, 9 do core.set_node(P(20 + i, 24), { name = "mcl_minecarts:rail" }); core.set_node(P(20 + i, 33), { name = "mcl_minecarts:rail" }); core.set_node(P(20, 24 + i), { name = "mcl_minecarts:rail" }); core.set_node(P(29, 24 + i), { name = "mcl_minecarts:rail" }) end
			core.set_node(P(29, 33), { name = "mcl_minecarts:rail" }); station(24, 24, true)
			-- F: bot with no battery on a powered line
			line(0, 9, 40); station(0, 40, true)
			core.after(2, function()
				local a = bot(5, 0)
				local s = B.scan(a)
				check("A: standing bot finds the station 5 blocks west", s and s.dist == 5 and vector.equals(s.pos, P(0, 0)), s and tostring(s.dist))
				log("A status: " .. B.status(a))
				check("A: status names the distance", B.status(a):find("5") ~= nil)
				local b = bot(8, 6)
				b.object:set_velocity(vector.new(1, 0, 0))
				local sb = B.scan(b)
				check("B: riding east, the path turns back at the dead end: 8 to 9, back to 8, then 5 more to x=3 = 7 blocks", sb and sb.dist == 7, sb and tostring(sb.dist))
				b.object:set_velocity(vector.new(-1, 0, 0))
				local sb2 = B.scan(b)
				check("B: riding west it is 5 blocks to x=3", sb2 and sb2.dist == 5, sb2 and tostring(sb2.dist))
				local c1, c2 = bot(64, 12), bot(65, 12)
				local s1, s2 = B.scan(c1), B.scan(c2)
				check("C: 64 blocks away is found", s1 and s1.dist == 64, s1 and tostring(s1.dist))
				check("C: 65 blocks away is not", s2 == nil)
				log("C status far: " .. B.status(c2))
				check("C: far status says none found", B.status(c2):find("No charging") ~= nil)
				local d = bot(5, 18)
				check("D: an unpowered station is no charger", B.scan(d) == nil)
				local e = bot(21, 33)
				e.object:set_velocity(vector.new(1, 0, 0))
				local se = B.scan(e)
				check("E: on a loop the station is found along the way", se and se.dist > 0 and se.dist <= 40, se and tostring(se.dist))
				log("E dist " .. tostring(se and se.dist))
				local f = bot(5, 40, false)
				check("F: no battery = Out of power", B.status(f) == core.get_translated_string("", "Out of power") or B.status(f):find("Out of power") ~= nil or B.status(f):find("No battery") ~= nil, B.status(f))
				-- the window and Identifiable lines build without error
				local ok = pcall(function() redalert.carts[a.name].window(a, player) end)
				check("the bot window opens with the status", ok)
				local lines = a.object:get_luaentity()
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
		end)
	end)
end)
