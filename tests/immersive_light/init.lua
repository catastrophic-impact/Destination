-- Held light (immersive_survival/heldlight.lua): at midnight, in the open and inside a stone box full of water.
local function log(s) core.log("action", "[IMML_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. tostring(extra) .. ")") or "")) end
local store = core.get_mod_storage()
local function count(a, b)
	local names = {}
	for n in pairs(immersive_survival.held_light_nodes) do names[#names + 1] = n end
	return #core.find_nodes_in_area(a, b, names)
end
local A, B = vector.new(-12, -2, -12), vector.new(12, 20, 12)
if store:get_string("pos") ~= "" then
	core.after(3, function()
		core.emerge_area(A, B, function(_, _, left)
			if left ~= 0 then return end
			core.after(1, function()
				check("after a restart no light node is left behind", count(A, B) == 0, count(A, B))
				log("PERSIST_DONE"); core.request_shutdown()
			end)
		end)
	end)
	return
end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, fly = true })
	core.after(15, function()
		core.set_timeofday(0.0)
		local base = vector.new(0, 12, 0)
		for x = -6, 6 do for z = -6, 6 do core.set_node(vector.offset(base, x, -1, z), { name = "mcl_core:stone" }) end end
		p:set_pos(base)
		local inv = p:get_inventory()
		local function hold(main, off) p:set_wielded_item(ItemStack(main or "")); inv:set_stack("offhand", 1, ItemStack(off or "")) end
		local function head() return vector.round(vector.offset(p:get_pos(), 0, p:get_properties().eye_height, 0)) end
		local function at() return core.get_node(head()).name end
		local function light() return core.get_node_light(vector.offset(head(), 3, 0, 0), 0.0) or 0 end
		local steps, i, dark = {}, 0, 0
		local function step(wait, fn) steps[#steps + 1] = { wait, fn } end
		step(2, function() dark = light(); hold("mcl_torches:torch") end)
		step(1, function()
			check("torch in hand: light at the head", at() == "immersive_survival:light_14", at())
			check("it really lights the surroundings", light() >= 10 and dark < 5, dark .. " -> " .. light())
			hold(nil)
		end)
		step(1, function()
			check("put away: gone", count(A, B) == 0 and light() < 5, light())
			hold(nil, "mcl_torches:torch")
		end)
		step(1, function()
			check("torch in the off-hand lights too", at() == "immersive_survival:light_14", at())
			p:set_pos(vector.offset(base, 4, 0, 3))
		end)
		step(1, function()
			check("it follows: one light node, at the new head", count(A, B) == 1 and at() == "immersive_survival:light_14", count(A, B))
			hold("mcl_nether:glowstone")
		end)
		step(1, function()
			check("glowstone in hand", at() == "immersive_survival:light_14", at())
			hold("mcl_buckets:bucket_lava")
		end)
		step(1, function()
			check("lava bucket", at() == "immersive_survival:light_14", at())
			hold(nil)
		end)
		local wa, wb = vector.offset(base, -5, 0, -5), vector.offset(base, -1, 3, -1)
		step(1, function()
			for x = -6, 0 do for z = -6, 0 do for y = 0, 4 do
				local inside = x > -6 and x < 0 and z > -6 and z < 0 and y < 4
				core.set_node(vector.offset(base, x, y, z), { name = inside and "mcl_core:water_source" or "mcl_core:stone" })
			end end end
			p:set_pos(vector.offset(base, -3, 0, -3))
			hold("mcl_torches:torch")
		end)
		local function water() return #core.find_nodes_in_area(wa, wb, { "mcl_core:water_source" }) end
		step(2, function()
			check("under water the torch is out", count(A, B) == 0 and water() == 100, count(A, B) .. " lights, " .. water() .. " water")
			hold("mcl_nether:glowstone")
		end)
		step(3, function()
			check("glowstone shines under water", at() == "immersive_survival:water_light_14", at())
			check("the water around it stays water", water() == 99, water())
			check("the lit node still counts as water (drowning)", core.get_item_group(at(), "water") > 0 and core.registered_nodes[at()].drowning > 0)
			p:set_pos(vector.offset(base, -2, 0, -2))
		end)
		step(2, function()
			check("swimming: the old spot is water again", count(A, B) == 1 and water() == 99, water())
			hold(nil)
		end)
		step(2, function()
			check("put away under water: all water again", count(A, B) == 0 and water() == 100, water())
			p:set_pos(base); hold("mcl_torches:torch")
		end)
		step(1, function()
			store:set_string("pos", "1") -- shut down while the torch is lit
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
		local function run()
			i = i + 1
			local s = steps[i]
			if s then core.after(s[1], function() s[2](); run() end) end
		end
		run()
	end)
end)
