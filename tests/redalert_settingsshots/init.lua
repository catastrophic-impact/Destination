local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		redalert.settings_screen.show("tester")
		core.after(4, function() log("SHOT_READY redalert_settings"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
