local function log(s) core.log("action", "[NET_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 4, 2, 8))
		core.after(1, function()
			for x = -6, 14 do for y = 0, 6 do for z = -6, 14 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			core.set_timeofday(0.5)
			local function N(x, z, n) core.set_node(vector.offset(base, x, 1, z), { name = n }) end
			for _, x in ipairs({ 2, 4, 6 }) do N(x, 2, "mcl_redstone_lamp:lamp_off"); N(x, 1, "mcl_redstone:wire_0f"); N(x, 0, "mcl_redstone_torch:redstoneblock") end
			for x = 1, 7 do N(x, 3, "redalert:wire") end
			N(8, 3, "redalert:solar")
			core.after(3, function()
				player:set_pos(vector.offset(base, 4, 0.6, 5.2))
				player:set_look_horizontal(math.pi); player:set_look_vertical(0.62)
				core.after(3, function() log("SHOT_READY net") end)
			end)
		end)
	end)
end)
