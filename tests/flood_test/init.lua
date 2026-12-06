-- lt test flood_test --no-restart : the flood fix (luanti_fixes/flood.lua): water flooding a plant drops nothing in a young mapblock or with nobody
-- near, but drops normally in an old block with a player near; old entries of the young table are pruned.
local function log(s) core.log("action", "[FLOOD_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local WATER = { name = "mcl_core:water_source" }
local function items_near(p)
	local n = 0
	for _, o in ipairs(core.get_objects_inside_radius(p, 3)) do local e = o:get_luaentity(); if e and e.name == "__builtin:item" then n = n + 1 end end
	return n
end
local function flood_at(pos) -- a dandelion at pos gets flooded; returns the dropped item count
	core.set_node(pos, { name = "mcl_flowers:dandelion" })
	local def = core.registered_nodes["mcl_flowers:dandelion"]
	def.on_flood(pos, core.get_node(pos), WATER)
	return items_near(pos), core.get_node(pos).name
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local young = luanti_fixes.flood_young
		local base = vector.offset(vector.round(player:get_pos()), 6, 0, 0)
		check("on_flood of a plant is our wrapper", core.registered_nodes["mcl_flowers:dandelion"].on_flood == mcl_core.basic_flood and mcl_core.basic_flood ~= luanti_fixes.orig_flood)
		local n, node = flood_at(base)
		check("young block, player near: no drop, plant removed", n == 0 and node == "air", n .. " " .. node)
		for k in pairs(young) do young[k] = nil end -- every block is old now
		n, node = flood_at(vector.offset(base, 2, 0, 0))
		check("old block, player near: the plant drops as before", n >= 1, tostring(n))
		-- nobody near: a spot 70 nodes away
		local far = vector.offset(base, 70, 0, 0)
		core.emerge_area(vector.offset(far, -8, -8, -8), vector.offset(far, 8, 8, 8), function(_, _, left)
			if left > 0 then return end
			for k in pairs(young) do young[k] = nil end
			n, node = flood_at(far)
			check("old block, nobody within 48: no drop", n == 0 and node == "air", n .. " " .. node)
			-- pruning: an entry older than 120 s disappears within a minute or so
			young[12345] = core.get_gametime() - 500
			young[12346] = core.get_gametime()
			core.after(65, function()
				check("old entry pruned, fresh one kept", young[12345] == nil and young[12346] ~= nil)
				log("SCENARIO_DONE"); core.request_shutdown("done")
			end)
		end)
	end)
end)
