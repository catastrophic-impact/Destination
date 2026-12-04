local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		player:hud_set_flags({ healthbar = false, breathbar = false, minimap = false, chat = false })
		if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end
		local inv = player:get_inventory()
		for i, item in ipairs({ "redalert:wire 4", "mcl_redstone:redstone 4", "redalert:frame 2", "redalert:junction", "redalert:wood_rail 6" }) do inv:set_stack("main", i, ItemStack(item)) end
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		for x = -6, 6 do for z = 1, 9 do N(P(x, -1, z), "mcl_core:stone") end end
		N(P(-3, 0, 3), "redalert:frame"); N(P(-1, 0, 3), "redalert:junction"); N(P(1, 0, 3), "redalert:junction_on"); N(P(3, 0, 3), "mcl_redstone_torch:redstoneblock")
		player:set_look_horizontal(0); player:set_look_vertical(0.35); player:set_pos(vector.offset(base, 0, 1, -2))
		core.after(4, function()
			log("SHOT_READY redalert_blocks")
			core.after(11, function()
				mcl_craftguide.show("tester")
				core.after(1, function()
					for _, f in ipairs(core.registered_on_player_receive_fields) do
						if f(player, "mcl_craftguide", { filter = "rail", search = "Search" }) then break end
					end
					core.after(3, function() log("SHOT_READY redalert_craftguide"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
				end)
			end)
		end)
	end)
end)
