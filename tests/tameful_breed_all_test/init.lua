local function log(s) core.log("action", "[BREEDALL_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function ground_at(x, z, y0)
	for y = y0 + 60, y0 - 30, -1 do
		local n = core.get_node_or_nil({ x = x, y = y, z = z })
		if not n then return nil end
		local def = core.registered_nodes[n.name]
		if n.name ~= "air" and def and def.walkable then
			local a1, a2 = core.get_node_or_nil({ x = x, y = y + 1, z = z }), core.get_node_or_nil({ x = x, y = y + 2, z = z })
			if a1 and a2 and a1.name == "air" and a2.name == "air" then return { x = x, y = y + 1.5, z = z } end
			return nil
		end
	end
end
local KINDS = {
	{ "mobs_mc:parrot", "mcl_farming:wheat_seeds" }, { "mobs_mc:bat", "mcl_mobitems:spider_eye" }, { "mobs_mc:polar_bear", "mcl_fishing:fish_raw" },
	{ "mobs_mc:llama", "mcl_farming:hay_block" }, { "mobs_mc:horse", "mcl_core:apple" },
}
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		local b = vector.round(player:get_pos())
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		core.load_area(vector.offset(b, -20, -10, -20), vector.offset(b, 20, 20, 20))
		local pairs_ = {}
		for i, k in ipairs(KINDS) do
			local g = ground_at(b.x + 4 + (i - 1) * 7, b.z + 6, b.y) or ground_at(b.x + 4 + (i - 1) * 7, b.z - 6, b.y)
			if not g then log("DIAG no ground for " .. k[1]) else
				local e = {}
				for j = 1, 2 do
					local o = core.add_entity(vector.offset(g, j * 0.8, 0.5, 0), k[1])
					e[j] = o and o:get_luaentity()
				end
				pairs_[#pairs_ + 1] = { name = k[1], food = k[2], e = e, g = g }
			end
		end
		core.after(2, function()
			for _, p in ipairs(pairs_) do
				player:set_pos(vector.offset(p.g, 0, 1, 2)) -- the popup answer only counts within 8 blocks
				for j = 1, 2 do
					local ent = p.e[j]
					if ent and ent.object:is_valid() and p.name == "mobs_mc:bat" then
						ent:feed_tame(player, 4, true, false) -- bats fly off fast: no popup, feed directly
					elseif ent and ent.object:is_valid() then
						player:set_wielded_item(ItemStack(p.food .. " 4"))
						tameful.food_click(ent, player)
						-- full health wild adult: the popup is pending, answer Breed
						tameful.food_answer(player, { breed = true })
					end
				end
				log("DIAG " .. p.name .. " breeding: " .. tostring(p.e[1] and p.e[1]:is_breeding()) .. "/" .. tostring(p.e[2] and p.e[2]:is_breeding()))
			end
			local t = 0
			local function poll()
				local done = true
				for _, p in ipairs(pairs_) do
					if p.name == "mobs_mc:bat" and t % 4 == 0 and p.e[1] and p.e[2] and p.e[1].object:is_valid() and p.e[2].object:is_valid() then
						log("DIAG t=" .. t .. " bats dist " .. string.format("%.1f", vector.distance(p.e[1].object:get_pos(), p.e[2].object:get_pos()))
							.. " breeding " .. tostring(p.e[1]:is_breeding()) .. "/" .. tostring(p.e[2]:is_breeding())
							.. " mate " .. tostring(p.e[1].mate ~= nil) .. "/" .. tostring(p.e[2].mate ~= nil) .. " resting " .. tostring(p.e[1]._resting))
					end
				end
				for _, p in ipairs(pairs_) do
					if not p.baby then
						for _, o in ipairs(core.get_objects_inside_radius(p.g, 30)) do
							local e = o:get_luaentity()
							if e and e.name == p.name and e.child then p.baby = e; p.at = t end
						end
						if not p.baby then done = false end
					end
				end
				if done or t >= 50 then
					for _, p in ipairs(pairs_) do
						check(p.name .. " bred a baby", p.baby ~= nil, p.baby and ("after " .. p.at .. " s, baby tamed=" .. tostring(p.baby.tamed)) or "none in 50 s")
						if p.baby then check(p.name .. " baby stays wild (tameable later)", not p.baby.tamed) end
					end
					log("SCENARIO_DONE"); core.request_shutdown()
					return
				end
				t = t + 1; core.after(1, poll)
			end
			poll()
		end)
	end)
end)
