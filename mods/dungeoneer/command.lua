-- The /dungeon command (build, list, leave, remove dungeons, settings). luanti_fixes re-gates it on Creative mode.
local mv = multiversatile
local load_runs = dungeoneer.runs

core.register_chatcommand("dungeon", {
	params = "spawn <type> <tier 1-6> | list | leave | reset <id> | setting <name> <value> | settings", privs = { server = true },
	description = "Dungeoneer: build, list, leave or remove dungeons",
	func = function(name, param)
		local player = core.get_player_by_name(name)
		local a, b, c = param:match("^(%S*)%s*(%S*)%s*(%S*)")
		if a == "spawn" then
			local tier = tonumber(c)
			if not dungeoneer.types[b] or not tier or tier < 1 or tier > 6 or tier ~= math.floor(tier) then return false, "usage: /dungeon spawn <" .. table.concat(dungeoneer.type_order, "|") .. "> <1-6>" end
			dungeoneer.new_run(tier, b, function(run, why)
				if not run then return core.chat_send_player(name, why) end
				if player and player:is_valid() then
					mv.go(player, dungeoneer.run_start_pos(run), { yaw = 0 }, function() core.chat_send_player(name, "Dungeon " .. run.id .. " (tier " .. tier .. ") built.") end)
				end
			end)
			return true, "Building..."
		elseif a == "list" then
			local lines = {}
			for id, run in pairs(load_runs()) do lines[#lines + 1] = ("#%s %s tier %d slot %d"):format(id, run.type or "castle", run.tier, run.slot) end
			table.sort(lines)
			return true, #lines == 0 and "No dungeons." or table.concat(lines, "\n")
		elseif a == "leave" then
			if not player then return false end
			mv.back(player); return true
		elseif a == "setting" then
			if b == "" then return false, "usage: /dungeon setting reset_minutes <1-1440> | reset_on_death <true|false> | grave_grace_minutes <0-10080>" end
			local ok, why = dungeoneer.set_setting(b, c)
			return ok, ok and (b .. " = " .. c) or why
		elseif a == "settings" then
			dungeoneer.settings_screen.show(name); return true
		elseif a == "reset" then
			local id = tonumber(b)
			if not id then return false, "usage: /dungeon reset <id>" end
			local ok, why = dungeoneer.remove_run(id)
			return ok, ok and ("Dungeon " .. id .. " is being removed.") or why
		end
		return false, "usage: /dungeon spawn <" .. table.concat(dungeoneer.type_order, "|") .. "> <1-6> | list | leave | reset <id> | setting <name> <value> | settings"
	end,
})
