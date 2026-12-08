-- Short check (~20 s): a farmer holding bone meal is told it has none (so Mineclonia's fertilize task never starts); other items count normally.
local function log(s) core.log("action", "[IMMF_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local le = core.add_entity(vector.offset(player:get_pos(), 0, 0, 4), "mobs_mc:villager"):get_luaentity()
		le._inventory = { "mcl_bone_meal:bone_meal 6", "mcl_farming:wheat_item 5", "", "", "", "", "", "" }
		check("original count sees the 6 bone meal", immersive_survival.orig_count_items(le, "mcl_bone_meal:bone_meal") == 6)
		check("our rules: farmer counts 0 bone meal", le:count_items("mcl_bone_meal:bone_meal") == 0)
		check("other items count normally (wheat 5)", le:count_items("mcl_farming:wheat_item") == 5, tostring(le:count_items("mcl_farming:wheat_item")))
		log("SCENARIO_DONE"); core.after(0.5, core.request_shutdown)
	end)
end)
