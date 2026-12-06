-- Screenshot scene for the wiki: the /uikit settings window with the default settings (the HQ screen belongs to the hq shots).
local function log(s) core.log("action", "[UIKIT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(12, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, settime = true, weather_manager = true, teleport = true })
		core.after(1, function()
			for _, o in ipairs(uikit.options) do uikit.set(player, o.key, o.default) end
			uikit.show_settings(player)
			core.after(2, function() log("SHOT_READY uikit_settings")
			core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end)
	end)
end)
