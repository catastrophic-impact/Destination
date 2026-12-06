local function log(s) core.log("action", "[BEES_BREED_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function bees_near(p, kids) local n = 0; for _, o in ipairs(core.get_objects_inside_radius(p, 20)) do local le = o:get_luaentity(); if le and le.name == "bees:bee" and (not kids or le.child) then n = n + 1 end end; return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 20, 0)
		for x = -8, 8 do for y = 0, 6 do for z = -8, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
		local hp = vector.offset(base, 0, 1, 4); core.set_node(hp, { name = "mcl_beehives:beehive" })
		local a = core.add_entity(vector.offset(base, -1, 2, 0), "bees:bee"):get_luaentity()
		local b = core.add_entity(vector.offset(base, 1, 2, 0), "bees:bee"):get_luaentity()
		tameful.cfg.set("immersive_taming", false) -- with Immersive taming (default) a flower opens Tameful's breed-or-tame question instead
		local function hold(name) player:set_wielded_item(ItemStack(name)) end
		hold("mcl_core:stone")
		a:on_rightclick(player)
		check("stone does not start love mode", not a:is_breeding())
		hold("mcl_flowers:dandelion")
		check("a flower counts as bee food", a:follow_holding(player))
		a:on_rightclick(player)
		check("flower: first bee in love mode", a:is_breeding())
		check("flower: second bee not yet", not b:is_breeding())
		hold("mcl_flowers:dandelion 2"); b:on_rightclick(player)
		check("flower: second bee in love mode", b:is_breeding())
		local t = 0
		local function wait()
			t = t + 1
			if bees_near(base, true) == 0 and t < 60 then return core.after(1, wait) end
			local kids = bees_near(base, true)
			check("one baby appeared", kids == 1, kids .. " after " .. t .. " s")
			check("parents out of love mode", not a:is_breeding() and not b:is_breeding())
			check("parents on breeding cooldown", not a:breeding_possible() and not b:breeding_possible())
			local kid
			for _, o in ipairs(core.get_objects_inside_radius(base, 20)) do local le = o:get_luaentity(); if le and le.name == "bees:bee" and le.child then kid = o end end
			if kid then
				local le = kid:get_luaentity()
				check("baby is wild (not tamed)", not le.tamed)
				bees.hive_add(hp)
				local c = bees.hive_count(hp)
				check("baby enters a hive", bees.enter_hive(kid, hp) == true and bees.hive_count(hp) == c + 1)
			end
			log("SCENARIO_DONE"); core.request_shutdown("done")
		end
		core.after(1, wait)
	end)
end)
core.register_on_mods_loaded(function() end)
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(3, function()
		local d = mcl_mobs.describe_spawning("bees:bee")
		log("DIAG spawning: " .. tostring(d and (type(d) == "table" and table.concat(d, " | ") or d)):sub(1, 600))
		check("bee has a spawner in flowery biomes", type(d) == "string" and d:find("FlowerForest", 1, true) and d:find("Meadow", 1, true) and not d:find("does not spawn", 1, true))
	end)
end)
