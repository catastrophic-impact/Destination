local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false })
		if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
		local W = "redalert:wire"
		for x = -6, 6 do for z = 1, 9 do N(P(x, -1, z), "mcl_core:stone") end end
		-- dead line (left): wire, corner, step; powered line (right) with battery, a T and a step, ends in a grinder
		for x = -5, -1 do N(P(x, 0, 3), W) end
		N(P(-1, 0, 4), W); N(P(-1, 0, 5), W); N(P(-2, 0, 5), W)
		N(P(-5, 0, 6), W); N(P(-4, 0, 6), "mcl_core:stone"); N(P(-4, 1, 6), W); N(P(-3, 1, 6), W)
		N(P(1, 0, 3), "redalert:battery_0")
		for x = 2, 5 do N(P(x, 0, 3), W) end
		N(P(4, 0, 4), W); N(P(4, 0, 5), W); N(P(3, 0, 5), W); N(P(5, 0, 5), W)
		N(P(6, 0, 3), "redalert:grinder", 2)
		N(P(2, 0, 6), W); N(P(2, 0, 7), "mcl_core:stone"); N(P(2, 1, 7), W); N(P(3, 1, 7), W)
		core.after(1, function() redalert.set_battery(P(1, 0, 3), 500, false) end)
		player:set_look_horizontal(0); player:set_look_vertical(0.55); player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(4, function() log("SHOT_READY redalert_wire"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
