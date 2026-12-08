core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(14, function()
		local pos = vector.offset(vector.round(p:get_pos()), 0, 3, 0)
		core.load_area(pos, pos)
		for _, tod in ipairs({ 0.0, 0.1, 0.2, 0.25, 0.5, 0.8, 0.9 }) do
			core.log("action", ("[LIGHT_PROBE] timeofday %.2f open-air light %s (natural, node_light at spawn+3: %s)"):format(tod, tostring(core.get_node_light(pos, tod)), tostring(core.get_node_light(pos, 0.5))))
		end
		core.log("action", "[LIGHT_PROBE] SCENARIO_DONE"); core.request_shutdown()
	end)
end)
