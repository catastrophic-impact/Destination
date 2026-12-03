-- recent chat position: lt shots chat_shots (LT_ENGINE=<engine with the chat patch>)
local function log(s) core.log("action", "[CHAT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(14, function()
		local lines = { "<Alex> hello there", "<Sam> found diamonds at the old mine, follow me down the long staircase and bring torches because it gets very dark in there",
			"<Alex> on my way", "* Sam picked up a stone pickaxe", "<Sam> careful with the lava", "<Alex> ok" }
		for _, l in ipairs(lines) do core.chat_send_all(l) end
		core.after(3, function() log("SHOT_READY chat_bottom_left"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
