local function log(s) core.log("action", "[HQ_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, settime = true, weather_manager = true, teleport = true })
		mcl_gamemode.set_gamemode(player, "creative")
		core.after(1, function()
			hq.show("tester")
			core.after(2, function() log("SHOT_READY hq_main")
			core.after(11, function()
				for _, f in ipairs(core.registered_on_player_receive_fields) do f(player, "hq:main", { hqtab_2 = "x" }) end
				core.after(2, function() log("SHOT_READY hq_own")
				core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
			end) end)
		end)
	end)
end)
