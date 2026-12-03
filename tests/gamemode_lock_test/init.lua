-- lt test gamemode_lock_test --no-restart --mt "game_mode = survival"   (and = hardcore). world.mt also says creative_mode = true on purpose.
local function log(s) core.log("action", "[GAMEMODE_LOCK_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(8, function()
		local gm = luanti_fixes.gamemode
		local want = core.get_worldpath() and (io.open(core.get_worldpath() .. "/world.mt"):read("*a"):match("game_mode = (%a+)"))
		check("world mode read from world.mt", gm.world_mode() == want and gm.locked(), tostring(gm.world_mode()) .. "/" .. tostring(want))
		local has = function(p) return core.check_player_privs("tester", { [p] = true }) end
		check("new player starts in survival without creative privileges", mcl_gamemode.get_gamemode(player) == "survival" and not has("fly") and not has("give") and not core.is_creative_enabled("tester"))
		check("set_gamemode creative is refused", mcl_gamemode.set_gamemode(player, "creative") == false and mcl_gamemode.get_gamemode(player) == "survival")
		local ok, msg = core.registered_chatcommands.gamemode.func("tester", "creative")
		check("/gamemode creative refused", ok == false and not core.is_creative_enabled("tester") and not has("fly"), tostring(msg))
		ok = core.registered_chatcommands.gamemode.func("tester", "c")
		check("/gamemode c refused", ok == false and not has("fly"))
		hq.set_mode(player, "creative")
		check("HQ creative refused", mcl_gamemode.get_gamemode(player) == "survival" and not has("fly"))
		player:get_meta():set_string("gamemode", "creative") -- stale player data from an older world
		check("stale creative player data does not make creative", not core.is_creative_enabled("tester") and mcl_gamemode.get_gamemode(player) == "survival")
		check("no-player calls are survival", not core.is_creative_enabled("") and not core.is_creative_enabled())
		ok = core.registered_chatcommands.gamemode.func("tester", "survival")
		check("/gamemode survival still fine", ok == true)
		log("SCENARIO_DONE"); core.request_shutdown()
	end)
end)
