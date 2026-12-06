local function log(s) core.log("action", "[BEES_SPAWN_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(5, function()
		local c = mcl_mobs.spawn_categories
		check("rare_animal category exists, small", c.rare_animal and c.rare_animal.min_chunk_mob_cap == 3 and c.rare_animal.is_animal)
		check("creature cap raised", c.creature.chunk_mob_cap == 12 and c.creature.min_chunk_mob_cap == 14)
		check("an existing category cannot be replaced", not pcall(spawnmanager.register_rare_category, "creature", 1, 1) and c.creature.min_chunk_mob_cap == 14)
		check("bee uses rare_animal", core.registered_entities["bees:bee"]._spawn_category == "rare_animal")
		for id, byc in pairs(mcl_mobs.registered_spawners) do if byc.rare_animal then log("DIAG rare spawners in biome id " .. tostring(id) .. ": " .. #byc.rare_animal) end end
		local pos = vector.round(player:get_pos())
		log("DIAG biome at tester: " .. tostring(core.get_biome_name(core.get_biome_data(pos).biome)))
	end)
	-- count wild (hive-less, not child) bees and animals near the player over time
	local t = 0
	local cyc = 0
	local function cycles() cyc = cyc + 1; core.registered_chatcommands['spawn_cycle'].func('tester', 'overworld'); if cyc < 60 then core.after(1, cycles) end end
	core.after(12, cycles) -- the same cycle Mineclonia runs every 10 s, repeated faster so the test is short
	local function tick()
		t = t + 20
		local bees_n, animals = 0, 0
		for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 128)) do
			local le = o:get_luaentity()
			if le and le.is_mob then if le.name == "bees:bee" then bees_n = bees_n + 1 elseif le.type == "animal" then animals = animals + 1 end end
		end
		log(("DIAG t=%ds bees=%d animals=%d active_rare=%s active_creature=%s"):format(t, bees_n, animals, tostring(mcl_mobs.active_mobs_by_category.rare_animal), tostring(mcl_mobs.active_mobs_by_category.creature)))
		if t >= 100 then
			local b = 0; for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 128)) do local le = o:get_luaentity(); if le and le.name == 'bees:bee' then b = b + 1 end end
			check('wild bees spawned, kept to the small cap (1..5)', b >= 1 and b <= 5, tostring(b))
			check('land animals stay within their cap (<= 14 + one pack)', (mcl_mobs.active_mobs_by_category.creature or 0) <= 18, tostring(mcl_mobs.active_mobs_by_category.creature)) log("SCENARIO_DONE"); core.request_shutdown("done") return end
		core.after(20, tick)
	end
	core.after(10, tick)
	core.after(30, function()
		local sp = mcl_mobs.registered_spawners.flat.rare_animal[1]
		local cow = mcl_mobs.registered_spawners.flat.creature[1]
		local base = vector.round(player:get_pos())
		for _, off in ipairs({ {30,0,0}, {0,0,30}, {-30,0,0} }) do
			local p = vector.add(base, vector.new(off[1], 0, off[3]))
			while core.get_node(p).name == "air" and p.y > base.y - 10 do p.y = p.y - 1 end
			p.y = p.y + 1
			local sdata = sp:prepare_to_spawn(2, p)
			local sp_pos = vector.new(p.x, p.y - 0.5, p.z)
			log(("DIAG at %s: bee pos=%s clear=%s | %s pos=%s clear=%s"):format(vector.to_string(p), tostring(sp:test_spawn_position(sp_pos, p, sdata, {}, nil)), tostring(sp:test_spawn_clearance(sp_pos, sdata)), cow.name, tostring(cow:test_spawn_position(sp_pos, p, cow:prepare_to_spawn(1, p), {}, nil)), tostring(cow:test_spawn_clearance(sp_pos, cow:prepare_to_spawn(1,p)))))
		end
	end)
end)

-- test world biome is "flat": same spawner as the real one, only the biome differs
mcl_mobs.register_spawner(table.merge(bees.spawner, { biomes = { "flat" } }))
