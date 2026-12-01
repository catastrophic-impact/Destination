local function log(s) core.log("action", "[GAMEMODE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local PRESET = luanti_fixes.gamemode.preset
local function has(p_) return core.check_player_privs("tester", { [p_] = true }) end
local function preset_all(on)
	for _, p in ipairs(PRESET) do if has(p) ~= on then return false, p end end
	return true
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(8, function()
		local c = core.is_creative_enabled
		local meta = player:get_meta()
		-- first join in a creative world
		local ok, bad = preset_all(true)
		check("new player in creative world: mode creative", meta:get_string("gamemode") == "creative" and c("tester"), meta:get_string("gamemode"))
		check("new player in creative world: preset privileges", ok, tostring(bad))
		check("new player: label creative", luanti_fixes.gamemode.label(player) == "creative")
		-- admin privileges are never touched: give two, switch modes, they stay
		core.set_player_privs("tester", (function() local p = core.get_player_privs("tester"); p.server = true; p.ban = true; return p end)())
		mcl_gamemode.set_gamemode(player, "survival")
		ok, bad = preset_all(false)
		check("survival removes the preset privileges", ok, tostring(bad))
		check("survival keeps always-on privileges", has("interact") and has("shout"))
		check("survival keeps admin privileges (server, ban)", has("server") and has("ban"))
		check("survival: is_creative false, no-player call keeps world default", c("tester") == false and c("") == true)
		mcl_gamemode.set_gamemode(player, "creative")
		ok, bad = preset_all(true)
		check("creative grants the preset privileges", ok, tostring(bad))
		check("creative keeps admin privileges", has("server") and has("ban"))
		-- custom label
		core.set_player_privs("tester", (function() local p = core.get_player_privs("tester"); p.fly = nil; return p end)())
		local label, mode = luanti_fixes.gamemode.label(player)
		check("revoked fly: label custom, mode still creative", label == "custom" and mode == "creative", label .. "/" .. mode)
		mcl_gamemode.set_gamemode(player, "creative")
		label = luanti_fixes.gamemode.label(player)
		check("choosing creative again resets privileges, custom gone", label == "creative" and has("fly"), label)
		-- gameplay commands need creative, not server
		mcl_gamemode.set_gamemode(player, "survival")
		local cmds = core.registered_chatcommands
		local ok1, msg1 = cmds.xp.func("tester", "")
		check("survival: /xp refused with creative message", ok1 == false and tostring(msg1):find("Creative"), tostring(msg1))
		check("gameplay commands need no server privilege", next(cmds.xp.privs or {}) == nil and next(cmds.gamemode.privs or {}) == nil and next(cmds.effect.privs or {}) == nil)
		check("maintenance commands keep server", cmds.shutdown.privs.server and cmds.set.privs.server and cmds.clearobjects.privs.server and cmds.remove_player.privs.server)
		mcl_gamemode.set_gamemode(player, "creative")
		local ok2, msg2 = cmds.xp.func("tester", "")
		check("creative: /xp not blocked by the creative rule", not tostring(msg2):find("needs Creative"), tostring(msg2))
		-- /gamemode works from survival and without server
		local p = core.get_player_privs("tester"); p.server = nil; core.set_player_privs("tester", p)
		mcl_gamemode.set_gamemode(player, "survival")
		local gok, gmsg = cmds.gamemode.func("tester", "creative")
		check("/gamemode creative from survival, without server", gok == true and c("tester") == true and has("fly"), tostring(gmsg))
		gok, gmsg = cmds.gamemode.func("tester", "survival")
		check("/gamemode survival works and removes the preset", gok == true and c("tester") == false and not has("fly"), tostring(gmsg))
		gok, gmsg = cmds.gamemode.func("tester", "creative nobody")
		check("/gamemode for another player needs server", gok == false and tostring(gmsg):find("server"), tostring(gmsg))
		-- /grant and /revoke cannot touch the mode privileges
		core.set_player_privs("tester", (function() local p = core.get_player_privs("tester"); p.basic_privs = true; p.privs = true; return p end)())
		mcl_gamemode.set_gamemode(player, "survival")
		local r1, m1 = cmds.grantme.func("tester", "fly")
		check("grantme fly refused", r1 == false and not has("fly") and tostring(m1):find("game mode"), tostring(m1))
		local r2 = cmds.grantme.func("tester", "fly,ban")
		check("mixed list refused as a whole", r2 == false and not has("fly"))
		local r3 = cmds.grant.func("tester", "tester teleport")
		check("grant <name> teleport refused", r3 == false and not has("teleport"))
		local r4 = cmds.grantme.func("tester", "kick")
		check("an admin privilege can still be granted", r4 == true and has("kick"))
		cmds.grantme.func("tester", "all")
		ok = preset_all(false)
		check("grantme all skips the mode privileges", ok and has("kick") and has("ban"))
		mcl_gamemode.set_gamemode(player, "creative")
		local r5 = cmds.revokeme.func("tester", "fly")
		check("revokeme fly refused in creative", r5 == false and has("fly"))
		cmds.revokeme.func("tester", "all")
		ok = preset_all(true)
		check("revokeme all leaves the mode privileges", ok and not has("kick"))
		cmds.grantme.func("tester", "kick")
		-- /op and /deop
		check("op and deop need the privs privilege", cmds.op.privs.privs and cmds.deop.privs.privs)
		local pr = core.get_player_privs("tester"); for _, k in ipairs({ "server", "kick", "ban", "password", "rollback" }) do pr[k] = nil end; core.set_player_privs("tester", pr)
		local o1, om = cmds.op.func("tester", "tester")
		check("/op grants the five moderator privileges", o1 == true and has("server") and has("kick") and has("ban") and has("password") and has("rollback"), tostring(om))
		check("/op does not touch the mode privileges", (function() local k = preset_all(c("tester")); return k end)())
		local o2 = cmds.deop.func("tester", "tester")
		check("/deop removes them", o2 == true and not has("server") and not has("kick") and not has("ban") and not has("password") and not has("rollback"))
		local o3, om3 = cmds.op.func("tester", "nobody_here")
		check("/op unknown player refused", o3 == false, tostring(om3))
		-- persistence: leave tester in survival
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
