-- Creative inventory screenshots (needs creative_mode = true: lt shots ... --conf "creative_mode = true"). 2 scenes: first tab, search tab.
local function log(s) core.log("action", "[UICREA_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		log("creative enabled: " .. tostring(core.is_creative_enabled("tester")))
		mcl_inventory.set_creative_formspec(player)
		core.show_formspec("tester", "", player:get_inventory_formspec())
		core.after(3, function() log("SHOT_READY crea_1")
		core.after(11, function()
			mcl_inventory.set_creative_formspec(player, 1, 1, false, "stone")
			core.show_formspec("tester", "", player:get_inventory_formspec())
			core.after(3, function() log("SHOT_READY crea_2")
			core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end) end)
	end)
end)
