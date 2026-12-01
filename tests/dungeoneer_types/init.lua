local function log(s) core.log("action", "[DG_TYPES] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.after(2, function()
	-- key type from where a monster dies
	check("deep underground -> catacombs", dungeoneer.key_type_at(vector.new(0, -20, 0), "mobs_mc:zombie") == "catacombs")
	check("surface -> castle", dungeoneer.key_type_at(vector.new(0, 40, 0), "mobs_mc:zombie") == "castle")
	check("drowned -> sunken", dungeoneer.key_type_at(vector.new(0, 40, 0), "mobs_mc:drowned") == "sunken")
	check("spider -> overgrown", dungeoneer.key_type_at(vector.new(0, 40, 0), "mobs_mc:spider") == "overgrown")
	check("pillager -> storm", dungeoneer.key_type_at(vector.new(0, 40, 0), "mobs_mc:pillager") == "storm")
	local old = mcl_weather.state; mcl_weather.state = "thunder"
	check("thunderstorm -> storm", dungeoneer.key_type_at(vector.new(0, 40, 0), "mobs_mc:zombie") == "storm")
	mcl_weather.state = old
	-- keys remember the type
	local k = dungeoneer.make_key(2, "forge")
	check("key type round trip + name", dungeoneer.key_type(k) == "forge" and k:get_description():find("Forge") ~= nil, k:get_description())
	check("plain key = castle", dungeoneer.key_type(ItemStack("dungeoneer:key_1")) == "castle")
	-- monsters of a type (tier 2 forge: piglins, skeletons, magma cubes)
	local ks = dungeoneer.kinds_for(2, "forge")
	check("forge tier 2 kinds", #ks >= 2 and ks[1] == "mobs_mc:zombified_piglin", table.concat(ks, ","))
	-- loot bias: forge boss chests favour forge gods
	local run = { tier = 5, seed = 1, type = "forge" }
	local fav, total = 0, 0
	for i = 1, 600 do
		local inv = core.create_detached_inventory("t" .. i, {}); inv:set_size("main", 27)
		run.seed = i
		dungeoneer.award_loot(run, inv, 1)
		for _, st in ipairs(inv:get_list("main")) do
			local d = legendary.get(st)
			if d and d.theme then
				total = total + 1
				for _, g in ipairs(dungeoneer.types.forge.gods) do if d.theme == g then fav = fav + 1 end end
			end
		end
	end
	check("forge legendaries favour the forge gods (> 40%)", total > 20 and fav / total > 0.4, fav .. "/" .. total)
	-- a real run of a type, key + chest
	dungeoneer.new_run(3, "catacombs", function(run, why)
		check("run built with type", run and run.type == "catacombs", tostring(why))
		local minp, maxp = multiversatile.slot_area("dungeon", run.slot)
		local allowed = { ["mobs_mc:spider"] = true } -- the spider room type adds its own spiders
		for _, kd in ipairs(dungeoneer.types.catacombs.kinds) do allowed[kd[1]] = true end
		local bad, n = 0, 0
		for _, ent in pairs(core.luaentities) do
			if ent._dg_run == run.id and ent.name ~= "dungeoneer:boss" and not ent._dg_helper_of then n = n + 1; if not allowed[ent.name] then bad = bad + 1; log("  odd mob " .. ent.name) end end
		end
		check("catacombs run: only catacomb monsters", n > 10 and bad == 0, n .. " mobs, " .. bad .. " odd")
		local layout = dungeoneer.run_layout(run)
		dungeoneer.players_inside = function() return { "somebody" } end
		dungeoneer.award_keys(run, minp, layout)
		local c = layout.chest
		local inv = core.get_meta(vector.new(minp.x + c.x, minp.y + c.y, minp.z + c.z)):get_inventory()
		local key
		for _, st in ipairs(inv:get_list("main")) do if st:get_name() == "dungeoneer:key_4" then key = st end end
		check("boss chest key: tier 4, same type", key and dungeoneer.key_type(key) == "catacombs")
		log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
