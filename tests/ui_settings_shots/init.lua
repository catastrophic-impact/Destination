local function log(s) core.log("action", "[UISET] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local n = "tester"
		core.set_player_privs(n, { interact = true, shout = true, server = true, settime = true, weather_manager = true, teleport = true })
		local list = {
			{ "ui_identifiable", function() core.registered_chatcommands.idconfig.func(n) end },
			{ "ui_redalert", function() core.registered_chatcommands.redalert.func(n) end },
			{ "ui_dungeoneer", function() dungeoneer.settings_screen.show(n) end },
		}
		local i = 0
		local function nxt()
			i = i + 1
			if not list[i] then log("SHOTS_DONE"); return core.request_shutdown("done") end
			list[i][2]()
			core.after(3, function() log("SHOT_READY " .. list[i][1]); core.after(11, nxt) end)
		end
		nxt()
	end)
end)
