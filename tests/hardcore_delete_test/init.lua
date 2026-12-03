-- lt single hardcore_delete_test --conf "enable_damage = true"   --mt "game_mode = hardcore"
local function log(s) core.log("action", "[HARDCORE_DELETE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function fire(player, formname, fields) for _, f in ipairs(core.registered_on_player_receive_fields) do f(player, formname, fields) end end
core.register_on_joinplayer(function(player)
	core.after(10, function()
		check("singleplayer hardcore world", core.is_singleplayer() and luanti_fixes.hardcore.enabled(), tostring(luanti_fixes.gamemode.world_mode()))
		check("no marker yet", not luanti_fixes.hardcore.marked())
		fire(player, "__builtin:death", { btn_delete = "x" })   -- alive: ignored
		check("alive player cannot trigger the deletion", not luanti_fixes.hardcore.marked())
		fire(player, "luanti_fixes:hardcore_delete", { btn_confirm = "x" })
		check("alive player cannot confirm", not luanti_fixes.hardcore.marked())
		player:set_hp(0, { type = "set_hp", from = "mod" })
		core.after(1, function()
			fire(player, "luanti_fixes:hardcore_delete", { btn_confirm = "x" })
			check("a dead player's confirm writes the marker", luanti_fixes.hardcore.marked())
			local refused
			for _, f in ipairs(core.registered_on_prejoinplayers) do refused = refused or f("someone", "127.0.0.1") end
			check("the world refuses joins once marked", type(refused) == "string" and refused:find("Hardcore"), tostring(refused))
			log("SCENARIO_DONE")
		end)
	end)
end)
