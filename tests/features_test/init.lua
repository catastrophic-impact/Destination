local function log(s) core.log("action", "[FEATURES_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(6, function()
		local F = destination_features
		check("the helper exists", F ~= nil)
		local ids = { "wavematrix", "nosleep", "peaceandquiet", "mobcrate", "identifiable", "effects", "conflictresolution", "dungeoneer" }
		local off = {}
		for _, id in ipairs(ids) do if not F.enabled(id) then off[#off + 1] = id end end
		log("NOTE switched off by the conf: " .. table.concat(off, ","))
		check("exactly one feature is off", #off == 1)
		local loaded = { nosleep = rawget(_G, "nosleep") ~= nil, identifiable = rawget(_G, "identifiable") ~= nil, wavematrix = rawget(_G, "wavematrix") ~= nil or core.registered_chatcommands["wm"] ~= nil,
			conflictresolution = core.registered_chatcommands["pvp"] ~= nil or rawget(_G, "conflictresolution") ~= nil, dungeoneer = rawget(_G, "dungeoneer") ~= nil, effects = rawget(_G, "effects") ~= nil }
		for id, is in pairs(loaded) do log("DIAG " .. id .. " loaded=" .. tostring(is) .. " enabled=" .. tostring(F.enabled(id))) end
		for id, is in pairs(loaded) do check(id .. ": loaded exactly when its feature is on", is == F.enabled(id)) end
		local crate = core.registered_items["mobcrate:crate_empty"] ~= nil
		check("mobcrate items stay registered whatever the setting", crate and core.registered_items["mobcrate:crate_full"] ~= nil)
		local recipe = core.get_all_craft_recipes("mobcrate:crate_empty")
		check("mobcrate recipe exists exactly when its feature is on", (recipe ~= nil) == F.enabled("mobcrate"))
		check("tameful (always on) still loaded", rawget(_G, "tameful") ~= nil)
		log("SCENARIO_DONE")
		core.request_shutdown()
	end)
end)
