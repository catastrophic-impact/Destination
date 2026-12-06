-- Red Alert step: the 1 second power step (supply, demand, sharing, paying), network rebuilds, what a network tells the player, hand-crank
-- switch scan. Shared state: I (init.lua).
local I = ...
local S = I.S
local hash, get_node_or_nil = I.hash, I.get_node_or_nil
local CAPACITY, SOLAR_RATE, REBUILD_EVERY = I.CAPACITY, I.SOLAR_RATE, I.REBUILD_EVERY
local classify, battery_charge, build_net, net_at = I.classify, I.battery_charge, I.build_net, I.net_at
local battery_set, gen_available, gen_draw, sunlit, precipitation = I.battery_set, I.gen_available, I.gen_draw, I.sunlit, I.precipitation
local orig_get_power = I.orig_get_power

---------------------------------------------------------------- what a network tells the player
local function status_lines(net)
	local st = net.stats
	if not st then return { { text = S("No power"), color = 0xFF5555 } } end
	local lines = {
		{ text = S("Generation: +@1 per second", st.supply) },
		{ text = S("Demand: @1 per second", st.demand) },
		{ text = st.capacity > 0 and S("Stored: @1 / @2", st.charge, st.capacity) or S("No batteries") },
	}
	local status, color
	if st.supply == 0 and st.charge == 0 and st.running == 0 then status, color = S("No power"), 0xFF5555
	elseif st.demand > st.running then status, color = S("SHORT by @1: @2 of @3 running", st.demand - st.running, st.running, st.demand), 0xFFD23C
	elseif st.delta > 0 then status, color = S("Charging"), 0x55FF55
	elseif st.delta < 0 then status, color = S("Running on battery (about @1 min left)", math.ceil(st.charge / -st.delta / 60)), 0xFF8C0A
	else status, color = S("Powered"), 0x55FF55 end
	lines[#lines + 1] = { text = status, color = color }
	return lines
end

-- lines about the power network at pos (nil when pos has nothing to do with power)
function redalert.describe(pos)
	pos = vector.round(pos)
	local node = core.get_node(pos)
	local def = core.registered_nodes[node.name]
	if not def then return nil end
	local h = hash(pos)
	if not def._redalert and not I.member_map[h] then return nil end
	local net = net_at(pos)
	local lines = { { text = S("Power network"), color = 0xFF8C0A } }
	for _, l in ipairs(status_lines(net)) do lines[#lines + 1] = l end
	local own
	if def._redalert and def._redalert ~= "wire" and def._redalert ~= "frame" then own = core.get_meta(pos):get_string("redalert_state")
	elseif I.prev_on[h] == false then own = S("Waiting for power") end
	if own and own ~= "" then lines[#lines + 1] = { text = own } end
	return lines
end

-- state of one part; without Identifiable the pointing text also carries the network summary
local function set_state(net, pos, title, state)
	local meta = core.get_meta(pos)
	meta:set_string("redalert_state", state)
	local text = title .. "\n" .. state
	if not identifiable then
		for _, l in ipairs(status_lines(net)) do text = text .. "\n" .. l.text end
	end
	meta:set_string("infotext", text)
end

core.register_on_mods_loaded(function()
	if identifiable and identifiable.register_describer then identifiable.register_describer(function(pos) return redalert.describe(pos) end) end
end)

---------------------------------------------------------------- the 1 second power step
local function paint_wires(wires, idx) -- palette: 0 dead, 1 powered, 2 short of power
	for _, p in ipairs(wires) do
		local n = get_node_or_nil(p)
		if n and n.param2 ~= idx and ((core.registered_nodes[n.name] or { groups = {} }).groups.redalert_wire) then core.swap_node(p, { name = n.name, param2 = idx }) end
	end
end

local function read_batteries(net)
	local live = {}
	net.charge = 0
	for _, b in ipairs(net.batteries) do
		local n = get_node_or_nil(b)
		local d = n and core.registered_nodes[n.name]
		if d and d._redalert == "battery" then live[#live + 1] = b; net.charge = net.charge + battery_charge(b) end
	end
	net.batteries = live
	net.capacity = #live * CAPACITY
end

-- the batteries of a network hold equal shares
local function share_charge(net, total, lit)
	local count = #net.batteries
	for i, b in ipairs(net.batteries) do
		local c = math.floor(total / count) + (i <= total % count and 1 or 0)
		battery_set(b, c, lit)
		set_state(net, b, S("Redstone Battery") .. "\n" .. S("Charge: @1 / @2", c, CAPACITY), lit and S("Charging") or "")
	end
end

local function rank(name) -- doors and pistons are served first: losing power there traps people or moves blocks
	if name:find("door") or name:find("gate") or name:find("piston") then return 0 end
	return 1
end

local function by_rank(a, b)
	if a.rank ~= b.rank then return a.rank < b.rank end
	return a.h < b.h
end

local function run_net(net, new_on)
	read_batteries(net)
	local start = net.charge
	-- supply
	local solars, sun = {}, 0
	for _, p in ipairs(net.solars) do
		local n = get_node_or_nil(p)
		if n and n.name == "redalert:solar" then
			local lit = sunlit(p)
			solars[#solars + 1] = { pos = p, lit = lit }
			if lit then sun = sun + SOLAR_RATE end
		end
	end
	local gens, fire = {}, 0
	for _, p in ipairs(net.gens) do
		local n = get_node_or_nil(p)
		if n and (core.registered_nodes[n.name] or {})._redalert == "generator" then
			local a = gen_available(p)
			gens[#gens + 1] = { pos = p, can = a }
			fire = fire + a
		end
	end
	-- demand: redstone consumers with a paid signal, hoppers and station rails with work, then machines with work
	local first, machines, devices = {}, {}, {}
	local listed, thing = {}, {} -- doors count once; hash -> what to latch when it is served
	for _, c in ipairs(net.consumers) do
		local h = hash(c.pos)
		local n = get_node_or_nil(c.pos)
		if n and classify(n.name) == "l" then
			local ok, p = pcall(orig_get_power, c.pos)
			local signal = ok and p ~= 0
			local main = redalert.latch.halves(c.pos, n.name)
			local m, holds = hash(main), not redalert.latch.continuous(n.name)
			if signal and holds and redalert.latch.is(m) then signal = false end -- paid when it left rest
			if (signal or I.owed[h]) and not listed[m] then
				listed[m] = true
				if holds then thing[h] = m end
				first[#first + 1] = { h = h, pos = c.pos, rank = rank(n.name), signal = signal }
			end
		end
	end
	for _, p in ipairs(net.machines) do
		local n = get_node_or_nil(p)
		local def = n and core.registered_nodes[n.name]
		if def and def._redalert == "machine" then
			local h = hash(p)
			local d = { h = h, pos = p, def = def, rank = 1, wants = def._redalert_wants(p) }
			devices[#devices + 1] = d
			if def._redalert_priority then
				if d.wants or I.owed[h] then first[#first + 1] = d end
			elseif d.wants then machines[#machines + 1] = d end
		end
	end
	table.sort(first, by_rank)
	table.sort(machines, by_rank)
	-- share out
	local budget = sun + fire + start
	local left, served, running = budget, {}, 0
	for _, d in ipairs(first) do
		if left >= 1 then left = left - 1; served[d.h] = true; running = running + 1 end
	end
	-- machines and charging carts (held on a Station Rail) share the rest, 1 unit at a time in turns: a machine takes up to 1,
	-- a cart up to what it can charge in a second
	local sharers = {}
	local extra = 0 -- machines take 1 unit, unless they ask for more (_redalert_units: the monitor with a camera showing)
	for _, d in ipairs(machines) do
		local units = d.def._redalert_units and d.def._redalert_units(d.pos) or 1
		extra = extra + units - 1
		sharers[#sharers + 1] = { d = d, room = units, got = 0 }
	end
	for _, d in ipairs(devices) do
		if d.def._redalert_charge and served[d.h] then
			local room = d.def._redalert_charge(d.pos)
			if room > 0 then sharers[#sharers + 1] = { d = d, room = room, got = 0, charges = true } end
		end
	end
	local gave = true
	while gave and left >= 1 do
		gave = false
		for i = 0, #sharers - 1 do
			local c = sharers[(I.period + i) % #sharers + 1]
			if left >= 1 and c.got < c.room then c.got = c.got + 1; left = left - 1; gave = true end
		end
	end
	for _, c in ipairs(sharers) do
		if c.got > 0 then
			if c.charges then c.d.def._redalert_charged(c.d.pos, c.got) else served[c.d.h] = true; c.d.got = c.got; running = running + c.got end
		end
	end
	local used = budget - left
	-- pay: sun first, then the generators, then the batteries; what is spare charges the batteries
	local from_sun = math.min(sun, used)
	local from_fire = math.min(fire, used - from_sun)
	local from_battery = used - from_sun - from_fire
	local room = net.capacity - (start - from_battery)
	local store_sun = math.min(room, sun - from_sun)
	local store_fire = math.min(room - store_sun, fire - from_fire)
	local total = start - from_battery + store_sun + store_fire
	net.charge, net.served = total, served
	net.spare = total + (sun - from_sun - store_sun) + (fire - from_fire - store_fire)
	net.made, net.cost = from_sun + from_fire + store_sun + store_fire, used
	net.alive = budget > 0
	local demand = #first + #machines + extra
	net.stats = { supply = sun + fire, demand = demand, running = running, charge = total, capacity = net.capacity, delta = total - start }
	local colour = (not net.alive and 0) or (demand > running and 2) or 1
	if net.wire_colour ~= colour then net.wire_colour = colour; paint_wires(net.wires, colour) end
	-- apply
	local draw = from_fire + store_fire
	for _, g in ipairs(gens) do
		local take = math.min(g.can, draw); draw = draw - take
		gen_draw(g.pos, take)
		set_state(net, g.pos, S("Redstone Generator"), (take > 0 and S("Burning: @1 power this second", take)) or (g.can > 0 and S("Standing by: nothing needs power")) or S("Out of fuel"))
	end
	for _, p in ipairs(solars) do
		set_state(net, p.pos, S("Solar Generator"), p.lit and S("In daylight: +@1 per second", SOLAR_RATE) or (precipitation(p.pos) and S("No power in rain or snow")) or S("Needs daylight"))
	end
	share_charge(net, total, total > start)
	for _, d in ipairs(devices) do d.def._redalert_step(d.pos, served[d.h] == true, d.wants, function(title, state) set_state(net, d.pos, title, state) end, d.got or 0) end
	for _, d in ipairs(first) do
		if served[d.h] and thing[d.h] then redalert.latch.set(thing[d.h], true) end
		if d.signal then new_on[d.h] = served[d.h] == true end
	end
end

local function build_anchored()
	for h, pos in pairs(I.anchors) do
		local node = get_node_or_nil(pos)
		if node and core.registered_nodes[node.name] and core.registered_nodes[node.name]._redalert then
			if not I.member_map[h] then
				local net = build_net(pos, I.member_map)
				net.expires = I.period + REBUILD_EVERY + (h % REBUILD_EVERY) -- spread the rebuilds over time
				I.cur_nets[#I.cur_nets + 1] = net
			end
		elseif node then
			I.anchors[h] = nil -- the node is gone
		end
	end
end

local function rebuild()
	local dropped = {}
	if I.dirty_all then
		I.dirty_all = false
		dropped = I.cur_nets
		I.member_map, I.cur_nets = {}, {}
		build_anchored()
	else
		local keep = {}
		for _, net in ipairs(I.cur_nets) do
			if net.expires <= I.period then
				dropped[#dropped + 1] = net
				for h in pairs(net.members) do I.member_map[h] = nil end
			else
				keep[#keep + 1] = net
			end
		end
		if #dropped > 0 then I.cur_nets = keep; build_anchored() end
	end
	for _, net in ipairs(dropped) do -- wires that no longer belong to any powered network go dim
		local orphans = {}
		for _, p in ipairs(net.wires) do if not I.member_map[hash(p)] then orphans[#orphans + 1] = p end end
		paint_wires(orphans, 0)
	end
end

local function step()
	I.period = I.period + 1
	I.lazy_map = {}
	rebuild()
	local new_on = {}
	for _, net in ipairs(I.cur_nets) do run_net(net, new_on) end
	I.owed = {}
	local before = I.prev_on
	I.prev_on = new_on
	for h, on in pairs(new_on) do
		if before[h] ~= on then
			local p = core.get_position_from_hash(h)
			local n = get_node_or_nil(p)
			if n and classify(n.name) == "l" then mcl_redstone.update_node(p) end
		end
	end
	for h, on in pairs(before) do -- served before and now in no network (wire cut, switch opened): check it again
		if on and new_on[h] == nil and not I.member_map[h] then
			local p = core.get_position_from_hash(h)
			local n = get_node_or_nil(p)
			if n and classify(n.name) == "l" then mcl_redstone.update_node(p) end
		end
	end
end

---------------------------------------------------------------- switches: hand crank and gates
-- A lever turned on / a button pushed that touches a network gives it +1 power (the player is the generator). A lever that is
-- on or a button that is held conducts (a gate in a power line); off it does not. We watch the switches of every network 4x per
-- second (no Mineclonia wrap needed): a changed switch rebuilds the networks, an off -> on change adds the crank power.
local function add_power(net, amount)
	for _, b in ipairs(net.batteries) do
		local n = get_node_or_nil(b)
		local d = n and core.registered_nodes[n.name]
		if d and d._redalert == "battery" then
			local c = battery_charge(b)
			if c < CAPACITY then
				local add = math.min(amount, CAPACITY - c)
				battery_set(b, c + add, true)
				net.charge = net.charge + add
				amount = amount - add
				if amount <= 0 then return end
			end
		end
	end
end

local function scan_switches()
	for _, net in ipairs(I.cur_nets) do
		for _, g in ipairs(net.gates) do
			local n = get_node_or_nil(g.pos)
			if n and n.name ~= g.name then
				local was_on, now_on = classify(g.name) == "m", classify(n.name) == "m"
				g.name = n.name
				I.dirty_all = true
				if now_on and not was_on then add_power(net, 1) end
			end
		end
	end
end
local scan_acc, acc = 0, 0
core.register_globalstep(function(dt)
	scan_acc = scan_acc + dt
	if scan_acc >= 0.25 then scan_acc = 0; scan_switches() end
	acc = acc + dt
	if acc < 1 then return end
	acc = acc - 1
	step()
end)

I.step = step
