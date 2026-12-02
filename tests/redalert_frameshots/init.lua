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
		for x = -6, 6 do for z = 1, 9 do N(P(x, -1, z), "mcl_core:stone") end end
		N(P(-4, 0, 3), "redalert:frame_cobble"); N(P(-3, 0, 3), "redalert:frame_stonebrick"); N(P(-2, 0, 3), "redalert:frame_planks")
		N(P(0, 0, 3), "redalert:junction"); N(P(2, 0, 3), "redalert:junction_on"); N(P(4, 0, 3), "mcl_core:stonebrick")
		player:set_look_horizontal(0); player:set_look_vertical(0.35); player:set_pos(vector.offset(base, 0, 1, -2))
		core.after(4, function() log("SHOT_READY redalert_frame"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
