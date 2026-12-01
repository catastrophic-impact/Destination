-- Run in real singleplayer (lt single), same world each time:
--   1) lt single gamemode_join_test --conf "creative_mode = true\ngamemode_test_store = survival"
--   2) lt single gamemode_join_test --keep --conf "creative_mode = true\ngamemode_test_store = creative"
--   3) lt single gamemode_join_test --keep --conf "creative_mode = false\ngamemode_test_store = survival"
-- Each run checks the mode right after joining (set by luanti_fixes from the setting), then stores another mode for the next run.
local function log(s) core.log("action", "[GAMEMODE_JOIN_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	core.after(4, function()
		local world = core.settings:get_bool("creative_mode")
		local want = world and "creative" or "survival"
		local stored = player:get_meta():get_string("gamemode")
		local has = function(p) return core.check_player_privs(player:get_player_name(), { [p] = true }) end
		log("DIAG singleplayer=" .. tostring(core.is_singleplayer()) .. " world creative=" .. tostring(world) .. " mode after join=" .. mcl_gamemode.get_gamemode(player) .. " stored now=" .. stored .. " stored at join (left by the last session)=" .. tostring(luanti_fixes.gamemode.stored_at_join))
		check("singleplayer session", core.is_singleplayer())
		check("mode after join follows the world setting (" .. want .. ")", mcl_gamemode.get_gamemode(player) == want)
		check("privileges follow", has("fly") == (want == "creative") and has("teleport") == (want == "creative"))
		local store = core.settings:get("gamemode_test_store")
		if store then mcl_gamemode.set_gamemode(player, store) end  -- what the player left the last session with
		log("DIAG stored for the next run: " .. tostring(store))
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
