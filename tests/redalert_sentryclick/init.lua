local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local pos = vector.offset(vector.round(player:get_pos()), 0, 0, 3)
		local e = B.deploy(ItemStack(B.ITEM), pos, "tester"):get_luaentity()
		local inv = player:get_inventory()
		inv:set_list("main", {})
		inv:set_stack("main", 5, redalert.cell_set(ItemStack("redalert:cell_diamond"), 600))
		core.after(2, function() B.show_window(e, player); log("SHOT_READY sentry_click") end)
	end)
end)
