-- Every bot move is a whole move: no snap when it stops at work, a Charging Rail or a Station Rail, and a pause to turn before and after the work.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
local watch = {} -- name -> { o, last, v, maxjump, stopped_at }
local t = 0
core.register_globalstep(function(dt)
	t = t + dt
	for name, w in pairs(watch) do
		local p, v = w.o:get_pos(), w.o:get_velocity()
		if p and w.last then
			local jump = vector.length(vector.new(p.x - w.last.x - w.v.x * dt, 0, p.z - w.last.z - w.v.z * dt))
			if jump > w.maxjump and not w.stopped then w.maxjump = jump; w.at = t end -- the arrival only (the Station Rail pushes a bot off when it leaves)
			local speed = math.sqrt(v.x * v.x + v.z * v.z)
			if speed > 0.5 then w.moved = true end
			if speed < 0.05 and w.moved and not w.stopped then w.stopped = t end
		end
		w.last, w.v = p, v or vector.zero()
	end
end)
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 8, 8, 14))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -4, 30 do for z = -4, 40 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 12 do N(P(x, y, z), "air") end end end
			for _, z in ipairs({ 0, 14, 28 }) do for x = 0, 24 do N(P(x, 1, z), "mcl_minecarts:rail") end end
			-- farm track: ripe nether wart on soul sand beside the rail
			N(P(8, 0, 1), "mcl_nether:soul_sand"); N(P(8, 1, 1), "mcl_nether:nether_wart", 3)
			N(P(9, 0, 1), "mcl_nether:soul_sand"); N(P(9, 1, 1), "mcl_nether:nether_wart", 3)
			-- forest track: a real oak
			local oak = P(8, 1, 15)
			for _ = 1, 20 do N(oak, "mcl_trees:sapling_oak"); mcl_trees.grow_tree(oak, core.get_node(oak)); if core.get_node(oak).name == "mcl_trees:tree_oak" then break end end
			-- charge rail track
			N(P(8, 1, 28), "redalert:charge_rail"); N(P(8, 1, 29), "redalert:battery_0"); redalert.set_battery(P(8, 1, 29), 500, false)
			-- station track
			for x = 0, 24 do N(P(x, 1, 36), "mcl_minecarts:rail") end
			N(P(12, 1, 36), "redalert:station_rail"); N(P(12, 1, 37), "redalert:battery_0"); redalert.set_battery(P(12, 1, 37), 500, false)
			core.after(2, function()
				local function bot(name, x, z, tool, charge)
					local o = core.add_entity(P(x, 1, z), ENT); local e = o:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_found = true; e._redalert_opts = { owner = "tester" }
					redalert.cart_give_battery(e, "copper", 200)
					if charge then redalert.cart_set_charge(e, charge) end
					if tool then redalert.cart_give_tool(e, "tool", tool) end
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					watch[name] = { o = o, e = e, maxjump = 0 }
					return e
				end
				local farm = bot("farm", 1, 0, "mcl_farming:hoe_netherite")
				local tree = bot("forest", 1, 14, "mcl_tools:axe_netherite")
				local pad = bot("pad", 1, 28, nil, 100)
				local stat = bot("station", 1, 36, nil, 100)
				-- first removal of the work: the pause between standing still and the first cut
				local first = {}
				local function note(name, cond) if cond and not first[name] then first[name] = t end end
				local function tick()
					note("wart", core.get_node(P(8, 1, 1)).name ~= "mcl_nether:nether_wart" and core.get_node(P(9, 1, 1)).name ~= "mcl_nether:nether_wart")
					note("log", #core.find_nodes_in_area(P(3, 1, 8), P(13, 12, 22), { "mcl_trees:tree_oak" }) == 0)
					note("dock", redalert.station_holds(watch.pad.e))
					core.after(0.05, tick)
				end
				tick()
				-- the wart: two crops in two cells, so the standstill-to-cut pause shows at the first one
				core.after(20, function()
					for name, w in pairs(watch) do log(string.format("DIAG %s maxjump %.2f at t=%.1f stopped %s", name, w.maxjump, w.at or -1, tostring(w.stopped))) end
					local sp = watch.station.o:get_pos(); log(string.format("DIAG station bot x=%.2f z=%.2f held=%s in_network=%s node=%s charge=%s", sp.x - base.x, sp.z - base.z, tostring(redalert.station_holds(watch.station.e)), tostring(redalert.in_network(P(12, 1, 36))), core.get_node(P(12, 1, 36)).name, tostring(watch.station.e._redalert_charge)))
					log(string.format("DIAG first events: wart %s log %s dock %s", tostring(first.wart), tostring(first.log), tostring(first.dock)))
					check("farm bot: no snap or jump (<= 0.25)", watch.farm.maxjump <= 0.25, string.format("%.2f", watch.farm.maxjump))
					check("forest bot: no snap or jump (<= 0.25)", watch.forest.maxjump <= 0.25, string.format("%.2f", watch.forest.maxjump))
					check("charge rail bot: no snap or jump (<= 0.25)", watch.pad.maxjump <= 0.25, string.format("%.2f", watch.pad.maxjump))
					check("station bot: no snap or jump (<= 0.25)", watch.station.maxjump <= 0.25, string.format("%.2f", watch.station.maxjump))
					check("farm bot waits >= 0.4 s after it stops before the first harvest", first.wart and watch.farm.stopped and first.wart - watch.farm.stopped >= 0.4, string.format("%s", tostring(first.wart and watch.farm.stopped and first.wart - watch.farm.stopped)))
					check("forest bot waits >= 0.4 s after it stops before the first log", first.log and watch.forest.stopped and first.log - watch.forest.stopped >= 0.4 or (first.log == nil and false), string.format("%s", tostring(first.log and watch.forest.stopped and first.log - watch.forest.stopped)))
					check("charge rail bot docked", first.dock ~= nil)
					check("station bot was held and charged", watch.station.e._redalert_charge > 100, tostring(watch.station.e._redalert_charge))
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
