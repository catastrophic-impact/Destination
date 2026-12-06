local function log(s) core.log("action", "[CR_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function deliver(player, form, fields)
	for _, f in ipairs(core.registered_on_player_receive_fields) do if f(player, form, fields) then return end end
end
-- damage dealt the way Mineclonia does it; returns the damage that got through
local function hit(target, dmg, src, direct, typ)
	local reason = { type = typ or "player", source = src, direct = direct or src }
	mcl_damage.finish_reason(reason)
	return mcl_util.deal_damage(target, dmg, reason)
end
local function mods(victim, dmg, src, direct, typ) -- what the modifier chain lets through for a victim
	local reason = { type = typ or "player", source = src, direct = direct or src }
	mcl_damage.finish_reason(reason)
	return mcl_damage.run_modifiers(victim, dmg, reason)
end
local function hp(o) local e = o:get_luaentity(); return e and e.health or o:get_hp() end
-- whole attacks through Mineclonia's own paths: a forbidden one must leave no trace, the same one on a wild animal is the control
local function attacks(player, at)
	local cr = conflictresolution
	cr.set("pvp", false); cr.set("protect_pets", true)
	mcl_damage.heal_player(player, 20)
	local steps, i = {}, 0
	local function step(wait, fn) steps[#steps + 1] = { wait, fn } end
	local function run() i = i + 1; local s = steps[i]; if s then core.after(s[1], function() s[2](); run() end) end end
	local function cow(dx, dz, owner)
		local o = core.add_entity(vector.offset(at, dx, 0, dz), "mobs_mc:cow")
		local e = o:get_luaentity()
		if owner then e.tamed, e.owner, e._tameful_wrapped = true, owner, false end -- or Tameful adopts it and stables it
		return o, e
	end
	local function ready(o, e) o:set_properties({ hp_max = 100 }); e.health = 100; mcl_burning.extinguish(o) end
	local function fire_sword()
		local s = ItemStack("mcl_tools:sword_iron"); mcl_enchanting.enchant(s, "fire_aspect", 2); player:set_wielded_item(s)
		return s:get_tool_capabilities()
	end
	-- a pair: alice's pet at x = -3, a wild cow at x = 3; `fn` attacks one of them. `report` reads both after `wait` seconds
	local function pair(dz, wait, fn, report)
		local po, pe, wo, we
		step(0.5, function() po, pe = cow(-4, dz, "alice"); wo, we = cow(4, dz) end)
		step(0.6, function() ready(po, pe); ready(wo, we); fn(po, pe); fn(wo, we) end)
		step(wait, function() report(po, pe, wo, we); if po:is_valid() then po:remove() end; if wo:is_valid() then wo:remove() end end)
	end
	local seen = {}
	pair(0, 0.1, function(o, e)
		local caps = fire_sword()
		o:punch(player, 1, caps, vector.new(0, 0, 1))
		seen[e] = { burning = mcl_burning.is_burning(o), speed = math.floor(math.abs(o:get_velocity().z) * 10) / 10, attacker = e._recent_attacker == player }
	end, function(_, pe, _, we)
		local p, w = seen[pe], seen[we]
		check("punch on another's pet: no fire, knockback or anger", not p.burning and p.speed < 3 and not p.attacker and pe.health == 100, dump(p):gsub("%s+", " "))
		check("control: the same punch affects a wild cow", w.burning and w.speed > 3 and w.attacker, dump(w):gsub("%s+", " "))
	end)
	local function arrow(o)
		local a = core.add_entity(vector.offset(o:get_pos(), 0, 1, -2), "mcl_bows:arrow_entity")
		local ae = a:get_luaentity(); ae._shooter, ae._source_object, ae._damage = player, player, 6
		a:set_velocity(vector.new(0, 0, 20)); mcl_burning.set_on_fire(a, 100)
		return a, ae
	end
	pair(3, 0.1, function(o, e)
		local a, ae = arrow(o)
		seen[e] = { hit = ae:on_hit_object(o, e) == true, burning = mcl_burning.is_burning(o) }
		a:remove()
	end, function(_, pe, _, we)
		check("flaming arrow flies through another's pet", not seen[pe].hit and not seen[pe].burning)
		check("control: it hits and ignites a wild cow", seen[we].hit and seen[we].burning)
	end)
	for _, kind in ipairs({ "splash", "lingering" }) do
		pair(kind == "splash" and 6 or 14, 3.5, function(o)
			local above = vector.offset(o:get_pos(), 0, 2.5, 0)
			local name = "mcl_potions:poison_" .. kind
			if kind == "splash" then mcl_potions.throw_splash(name, vector.new(0, -1, 0), above, player, 0, 0)
			else
				local f = core.add_entity(above, name .. "_flying")
				local fe = f:get_luaentity(); fe._thrower, fe._potency, fe._plus = "tester", 0, 0
				fe._effect_list = core.registered_items[name]._effect_list
				f:set_velocity(vector.new(0, -8, 0))
			end
		end, function(po, _, wo)
			local p, w = mcl_potions.has_effect(po, "poison"), mcl_potions.has_effect(wo, "poison")
			check(kind .. " poison: another's pet is spared, a wild cow is poisoned", not p and w, "pet=" .. tostring(p) .. " wild=" .. tostring(w))
		end)
	end
	step(32, function() end) -- the poison clouds are over
	pair(22, 3.5, function(o)
		local f = core.add_entity(vector.offset(o:get_pos(), 0, 2.5, 0), "mcl_potions:harming_lingering_flying")
		local fe = f:get_luaentity(); fe._thrower, fe._potency, fe._plus = "tester", 0, 0
		f:set_velocity(vector.new(0, -8, 0))
	end, function(_, pe, _, we)
		check("lingering harming cloud: another's pet is spared, a wild cow is hurt", pe.health == 100 and we.health < 100, "pet=" .. pe.health .. " wild=" .. we.health)
	end)
	pair(30, 1, function(o)
		local t = core.add_entity(vector.offset(o:get_pos(), 0, 1, -4), "mcl_tridents:trident")
		local te = t:get_luaentity(); te._shooter, te._itemstack = "tester", ItemStack("mcl_tridents:trident")
		te._prev_pos = t:get_pos()
		t:set_velocity(vector.new(0, -2, 20))
	end, function(_, pe, _, we)
		check("trident: passes another's pet, hits a wild cow", pe.health == 100 and we.health < 100, "pet=" .. pe.health .. " wild=" .. we.health)
	end)
	step(0.5, function()
		local pos = vector.offset(at, 8, 0, 0)
		core.set_node(pos, { name = "mcl_tnt:tnt" })
		local a, ae = arrow(player); ae._stuckin = pos
		core.registered_nodes["mcl_tnt:tnt"]._on_arrow_hit(pos, ae)
		a:remove()
		local found
		for _, o in ipairs(core.get_objects_inside_radius(pos, 2)) do
			local en = o:get_luaentity(); if en and en.name == "mcl_tnt:tnt" then found = en; o:remove() end
		end
		check("TNT lit by a flaming arrow remembers the shooter", found and found._cr_igniter == "tester", found and tostring(found._cr_igniter) or "no TNT")
	end)
	-- a player as the victim, punched by alice's pet
	local po, pe
	local calls, knockback = 0, mcl_player.player_knockback
	step(0.5, function() po, pe = cow(0, 2, "alice") end)
	step(0.6, function()
		mcl_player.player_knockback = function(...) calls = calls + 1; return knockback(...) end
		local caps = { full_punch_interval = 1, damage_groups = { fleshy = 4 } }
		local hp = player:get_hp()
		player:punch(po, 1, caps, vector.new(0, 0, -1))
		check("pvp off: a pet's punch on a player does nothing", calls == 0 and player:get_hp() == hp, calls .. " hp " .. hp .. " -> " .. player:get_hp())
		check("pvp off: Tameful pets do not target the player", tameful._valid_target(pe, player) == false)
		cr.set("pvp", true)
		player:punch(po, 1, caps, vector.new(0, 0, -1))
		check("control, pvp on: the punch hurts and knocks back", calls == 1 and player:get_hp() < hp, calls .. " hp " .. hp .. " -> " .. player:get_hp())
		cr.set("pvp", false)
		po:remove()
		mcl_damage.heal_player(player, 20)
	end)
	-- alice's sentry bot is told to attack cows: it may shoot the wild one only
	local bot, pet, pete, wild, wilde
	step(0.5, function()
		local B = redalert.bots
		bot = B.deploy(ItemStack(B.ITEM), vector.offset(at, 0, 0, -12), "alice"):get_luaentity()
		bot._ra_targets["mobs_mc:cow"] = true
		pet, pete = cow(-3, -12, "alice2")
		wild, wilde = cow(5, -12)
	end)
	step(0.6, function()
		ready(pet, pete); ready(wild, wilde)
		redalert.bots.set_battery(bot, redalert.cell_set(ItemStack("redalert:cell_iron"), 300))
		local r = { type = "mob", source = bot.object, direct = bot.object }
		check("a sentry bot's hit counts as its owner's", cr.attacker_name(r) == "alice")
	end)
	step(6, function()
		check("sentry bot leaves another's pet alone and shoots the wild cow", pete.health == 100 and wilde.health < 100, "pet=" .. pete.health .. " wild=" .. wilde.health)
	end)
	step(0.2, function() log("SCENARIO_DONE"); core.request_shutdown("done") end)
	run()
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(18, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		local cr = conflictresolution
		log("DIAG armor groups before: " .. dump(player:get_armor_groups()):gsub("%s+", " "))
		player:set_armor_groups({ fleshy = 100 }) -- dev.conf has enable_damage=false (player is immortal)
		local base = vector.offset(vector.round(player:get_pos()), 0, 1, 0)
		check("defaults: pvp off, pets protected, own pets protected", cr.get("pvp") == false and cr.get("protect_pets") == true and cr.get("protect_own") == true)
		-- a pet owned by someone else, and one owned by the tester
		local function tamed_cow(dx, owner)
			local o = core.add_entity(vector.offset(base, dx, 0, 3), "mobs_mc:cow")
			local e = o:get_luaentity(); e.tamed = true; e.owner = owner; e._tameful_wrapped = false -- (no adoption)
			core.after(0.6, function() o:set_properties({ hp_max = 100 }); e.health = 100 end)
			return o, e
		end
		local alice_cow, mine = tamed_cow(0, "alice"), nil
		local my_cow = select(1, tamed_cow(3, "tester"))
		local wild = core.add_entity(vector.offset(base, -3, 0, 3), "mobs_mc:cow")
		core.after(0.6, function() wild:set_properties({ hp_max = 100 }); wild:get_luaentity().health = 100 end)
		local alice_pet2
		local function fresh_pig() -- (Tameful may remove a stale pig: spawn a new one right before it is used)
			if alice_pet2 and alice_pet2:is_valid() then alice_pet2:remove() end
			alice_pet2 = core.add_entity(vector.offset(base, 6, 0, 3), "mobs_mc:pig")
			alice_pet2:get_luaentity().tamed = true; alice_pet2:get_luaentity().owner = "alice"
			return alice_pet2
		end
		fresh_pig()
		core.after(1.5, function()
			local function st(o) local e = o:is_valid() and o:get_luaentity(); if not e then return "GONE" end return e.name .. " tamed=" .. tostring(e.tamed) .. " owner=" .. tostring(e.owner) .. " hp=" .. tostring(e.health) end
			log("DIAG alice_cow " .. st(alice_cow) .. " | my_cow " .. st(my_cow) .. " | pig " .. st(alice_pet2) .. " | wild " .. st(wild))
			-- pets (protect_own defaults to ON since 2026-11-20: check that, then switch it off for the checks that need the old behaviour)
			check("protect_own defaults to ON", cr.get("protect_own") == true)
			cr.set("protect_own", false)
			local before = hp(alice_cow)
			check("player cannot hurt another player's pet", hit(alice_cow, 4, player) == 0 and hp(alice_cow) == before, tostring(hp(alice_cow)))
			check("a pet of the same owner is the owner: allowed while own pets unprotected", hit(alice_cow, 4, fresh_pig(), alice_pet2, "mob") > 0)
			check("another player's pet cannot hurt it (attacker owner = tester)", (function() fresh_pig(); local ent = alice_pet2:get_luaentity(); ent.owner = "tester"; local d = hit(alice_cow, 4, alice_pet2, alice_pet2, "mob"); ent.owner = "alice"; return d == 0 end)())
			check("own pet can be hurt while protect_own is off", hit(my_cow, 4, player) > 0)
			check("wild mob can be hurt", hit(wild, 4, player) > 0)
			check("damage with no source is not blocked", hit(alice_cow, 3, nil, nil, "lava") > 0)
			check("wild mob can hurt another's pet", (function() return hit(alice_cow, 2, wild, wild, "mob") > 0 end)())
			-- projectile: source is the player, direct is some arrow entity
			check("arrow shot by the player is blocked (source = player)", hit(alice_cow, 5, player, fresh_pig(), "arrow") == 0)
			-- settings
			cr.set("protect_own", true)
			local own_hit = hit(my_cow, 4, player)
			check("protect own pets: owner cannot hurt own pet", own_hit == 0 and math.abs(hp(my_cow) - 96) < 1, "hit=" .. tostring(own_hit) .. " hp=" .. tostring(hp(my_cow)))
			check("protect own pets: wild mobs still can", hit(my_cow, 1, wild, wild, "mob") > 0)
			cr.set("protect_own", false)
			cr.set("protect_pets", false)
			check("protect pets off: another's pet can be hurt", hit(alice_cow, 4, player) > 0)
			cr.set("protect_pets", true)
			-- players: tester as victim, attacker a pet owned by alice (stands in for alice's own hit)
			local mob = fresh_pig()
			check("pvp off: alice's pet cannot hurt tester", mods(player, 4, mob, mob, "mob") == 0)
			check("pvp off: damage with no attacker passes", mods(player, 2, nil, nil, "lava") > 0)
			check("pvp off: a wild mob still hurts the player", mods(player, 2, wild, wild, "mob") > 0)
			check("pvp off: self damage allowed", mods(player, 2, player, player, "generic") > 0)
			check("pvp off: arrow shot by alice's pet owner blocked", mods(player, 2, mob, mob, "arrow") == 0)
			cr.set("pvp", true)
			check("pvp on: alice's pet can hurt tester", mods(player, 2, mob, mob, "mob") > 0)
			cr.set("pvp", false)
			-- TNT lit by a player carries the player
			local e = mcl_tnt.ignite(vector.offset(base, 0, 0, -4))
			check("TNT ignited without a player has no igniter", e and e:get_luaentity()._cr_igniter == nil)
			e:remove()
			core.set_node(vector.offset(base, 0, 0, -4), { name = "mcl_tnt:tnt" })
			local def = core.registered_nodes["mcl_tnt:tnt"]
			def._on_ignite(player, { under = vector.offset(base, 0, 0, -4) })
			local found
			for _, o in ipairs(core.get_objects_inside_radius(vector.offset(base, 0, 0, -4), 2)) do
				local en = o:get_luaentity(); if en and en.name == "mcl_tnt:tnt" then found = en; o:remove() end
			end
			check("TNT lit by the tester remembers them", found and found._cr_igniter == "tester")
			check("TNT of alice's (tagged) blocked on alice's pet? (own igniter alice vs bob's)", cr.attacker_name({ direct = { is_player = function() return false end, get_luaentity = function() return { _cr_igniter = "alice" } end } }) == "alice")
			-- commands
			local cmd = core.registered_chatcommands["pvp"]
			local ok, msg = cmd.func("tester", "")
			check("/pvp shows settings", ok and msg:find("PvP", 1, true) ~= nil, tostring(msg))
			cmd.func("tester", "on"); check("/pvp on", cr.get("pvp") == true)
			cmd.func("tester", "off"); check("/pvp off", cr.get("pvp") == false)
			cmd.func("tester", "pets off"); check("/pvp pets off", cr.get("protect_pets") == false)
			cmd.func("tester", "pets on"); check("/pvp pets on", cr.get("protect_pets") == true)
			cmd.func("tester", "ownpets on"); check("/pvp ownpets on", cr.get("protect_own") == true)
			cmd.func("tester", "ownpets off")
			local ok2 = cmd.func("tester", "banana"); check("bad argument refused", ok2 == false)
			core.set_player_privs("tester", { interact = true, shout = true })
			local ok3 = cmd.func("tester", "on"); check("no server priv: cannot change", ok3 == false and cr.get("pvp") == false)
			deliver(player, "conflictresolution:main", { pvp = "true" }); check("screen also refuses without the priv", cr.get("pvp") == false)
			core.set_player_privs("tester", { interact = true, shout = true, server = true })
			deliver(player, "conflictresolution:main", { pvp = "true" }); check("screen toggles PvP", cr.get("pvp") == true)
			deliver(player, "conflictresolution:main", { pvp = "false" })
			check("screen builds", core.registered_chatcommands["cr"].func("tester", "") == true)
			attacks(player, vector.offset(base, 0, 0, 8))
		end)
	end)
end)
