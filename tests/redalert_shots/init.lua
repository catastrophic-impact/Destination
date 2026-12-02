local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		-- scene 1: the blocks
		local names = { "redalert:battery_2", "redalert:battery_4_c", "redalert:generator", "redalert:generator_on", "redalert:grinder", "redalert:grinder_on", "redalert:rsfurnace", "redalert:rsfurnace_on", "redalert:solar" }
		for i, n in ipairs(names) do
			local p = vector.add(base, vector.new(i - 5, 0, 4))
			core.set_node(p, { name = n, param2 = 2 })
			core.set_node(vector.add(p, vector.new(0, -1, 0)), { name = "mcl_core:stone" })
			if n:find("battery") then redalert.set_battery(p, ({ 250, 500 })[i], false) end
		end
		-- generator screen next to it, with coal inside
		local gp = vector.add(base, vector.new(0, 0, -4))
		core.set_node(gp, { name = "redalert:rsfurnace" })
		
		player:get_inventory():add_item("main", ItemStack("mcl_core:stone_with_iron 10")); player:set_look_horizontal(0); player:set_look_vertical(0.35)
		core.after(3, function()
			for i, n in ipairs(names) do local p = vector.add(base, vector.new(i - 5, 0, 4)); log("DIAG " .. i .. " " .. core.get_node(p).name .. " charge " .. core.get_meta(p):get_int("charge")) end
			local c, alive, made, cost = redalert.charge_at(vector.add(base, vector.new(-4, 0, 4)))
			log("DIAG net charge " .. c .. " alive " .. tostring(alive) .. " made " .. tostring(made) .. " cost " .. tostring(cost))
			log("SHOT_READY redalert_blocks")
			core.after(11, function()
				player:set_look_horizontal(math.pi)
				local mfs = core.get_meta(gp):get_string("formspec"); log("fuel slot: " .. core.get_meta(gp):get_inventory():get_stack("fuel", 1):to_string())
				core.show_formspec("tester", "nodemeta:" .. gp.x .. "," .. gp.y .. "," .. gp.z, mfs)
				core.after(3, function() log("SHOT_READY redalert_generator_ui"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
			end)
		end)
	end)
end)
