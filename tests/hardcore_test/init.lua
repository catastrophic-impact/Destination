-- lt test hardcore_test --mt "game_mode = hardcore" --conf "enable_damage = true"   (with restart: phase 2 checks the spectator after a restart)
local function log(s) core.log("action", "[HARDCORE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local deadfile = core.get_worldpath() .. "/hardcore_dead.json"
local function read_dead() local f = io.open(deadfile); if not f then return nil end local d = core.parse_json(f:read("*a")); f:close(); return d and d.dead end
local function has(p) return core.check_player_privs("tester", { [p] = true }) end
local function spectator_state(player)
	local props = player:get_properties()
	return props.visual_size.x == 0 and props.pointable == false and has("fly") and has("noclip") and not has("interact") and player:get_armor_groups().immortal == 1
end
-- phase 2 (after the restart, no client joins): the death was read back from the file
if read_dead() and read_dead().tester then
	core.after(3, function()
		check("after a restart the dead player is still known", luanti_fixes.hardcore.is_dead("tester") and not luanti_fixes.hardcore.is_dead("someone_else"))
		log("PERSIST_DONE"); core.request_shutdown()
	end)
	return
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function()
		check("hardcore world", luanti_fixes.hardcore.enabled())
		check("alive player is a normal survival player", not spectator_state(player) and has("interact") and player:get_properties().visual_size.x ~= 0)
		local pos = player:get_pos()
		player:set_hp(0, { type = "set_hp", from = "mod" })
		core.after(1, function()
			local d = read_dead()
			check("death is on disk at once", d and d.tester and math.abs(d.tester.x - pos.x) < 1, core.write_json(d or {}))
			check("hp 0 until the player chooses", player:get_hp() == 0)
			player:respawn()
			core.after(4, function()
				local pr = player:get_properties()
				check("spectator after the respawn", spectator_state(player) and player:get_hp() > 0, "size=" .. pr.visual_size.x .. " pointable=" .. tostring(pr.pointable) .. " fly=" .. tostring(has("fly")) .. " noclip=" .. tostring(has("noclip")) .. " interact=" .. tostring(has("interact")) .. " immortal=" .. tostring(player:get_armor_groups().immortal) .. " hp=" .. player:get_hp())
				local here = player:get_pos()
				check("respawns where the player died", vector.distance(here, pos) < 3, core.pos_to_string(here) .. " vs " .. core.pos_to_string(pos))
				check("no damage", mcl_damage.run_modifiers(player, 7, mcl_damage.from_mt({ type = "fall" })) == 0)
				local zombie = core.add_entity(vector.offset(here, 3, 0, 0), "mobs_mc:zombie")
				local mob = zombie and zombie:get_luaentity()
				check("mobs never target a spectator", mob and mob:is_valid_target(player) == false and mob:is_valid_target(zombie) == false)
				local drop = core.add_item(here, "mcl_core:cobble 3"); drop:set_velocity(vector.zero())
				local inv = player:get_inventory()
				drop:get_luaentity()._magnet_timer = 0.1
				drop:get_luaentity():pickup(player)
				check("a spectator picks nothing up", inv:is_empty("main") and drop:get_pos() ~= nil)
				local xp = mcl_experience.get_xp(player)
				mcl_experience.add_xp(player, 10)
				check("a spectator gains no experience", mcl_experience.get_xp(player) == xp)
				log("SCENARIO_DONE")
			end)
		end)
	end)
end)
