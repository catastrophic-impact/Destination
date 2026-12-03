-- Red Alert: a power system for redstone.
-- A network is the conductors that touch each other (power wire, batteries, generators, solar, machines; never plain blocks
-- or redstone wire) plus the consumers (doors, lamps, hoppers ...) that touch a conductor. Only a switch the player works
-- (lever, button, pressure plate) touching a consumer is free; every other signal needs power at the consumer. Repeaters,
-- comparators, torches and Junctions only pass the signal on. A network runs on what its generators and solar generators make,
-- plus its batteries (optional storage, 500 power). Everything that runs costs 1 power per second (at least 1 s per
-- activation). When power is short, as many as fit run: doors and pistons first, then the other redstone things, hoppers and
-- station rails in a fixed order; grinders, furnaces and charging carts share what is left, taking turns, and keep their progress.
-- Wraps (listed in patches/MINECLONIA_CHANGES.md): mcl_redstone.get_power. Calls mcl_redstone.update_node.
if destination_features and not destination_features.enabled("redalert") then return end -- switched off for this world
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize

redalert = {}
redalert.carts = {}   -- our cart entities by name (carts.lua); every place that handles carts by name must read this
local CAPACITY = 500        -- power per battery
local GEN_RATE = 5          -- most power per second from one generator
local SOLAR_RATE = 1        -- power per second from a solar generator in daylight
local SOLAR_LIGHT = 12      -- natural light needed (Mineclonia: 14 = full day)
local MAX_NET = 3000        -- members per network
local hash = core.hash_node_position
local get_node_or_nil = core.get_node_or_nil
local sixdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local hdirs = { sixdirs[1], sixdirs[2], sixdirs[5], sixdirs[6] }
local UP, DOWN = vector.new(0, 1, 0), vector.new(0, -1, 0)

---------------------------------------------------------------- networks
-- signal parts that only pass a signal on: never charged, never blocked, and never a free source
local function is_relay(name) return name:find("^mcl_repeaters:") ~= nil or name:find("^mcl_comparators:") ~= nil or name:find("^mcl_redstone_torch:") ~= nil or name:find("^redalert:junction") ~= nil end

local class_cache = {}
local function is_switch(name) local d = core.registered_nodes[name]; return name == "mcl_lever:lever_on" or name == "mcl_lever:lever_off" or (d and ((d.groups.button or 0) > 0)) end
local function classify(name) -- "m" = conductor (power wire, battery, generator, machine ...), "l" = consumer leaf (reacts to redstone, touches a conductor), false = ignored
	local c = class_cache[name]
	if c ~= nil then return c end
	local def = core.registered_nodes[name]
	if not def then c = false
	elseif name == "mcl_lever:lever_on" or (def.groups.button_on or 0) > 0 then c = "m" -- a switched-on lever / held button conducts
	elseif name == "mcl_lever:lever_off" or (def.groups.button or 0) == 1 then c = "g" -- a switch that is off: does not conduct, but is watched (turning on = hand crank)
	elseif def._redalert or (def.groups.redalert_wire or 0) > 0 then c = "m"
	elseif is_relay(name) then c = false
	elseif (def.groups.redstone_wire or 0) == 0 and def._mcl_redstone and def._mcl_redstone.update then c = "l"
	else c = false end
	class_cache[name] = c
	return c
end

local member_map = {}   -- hash -> net: nets with an anchor (battery/generator/solar). Kept between periods (rebuilt when something changes, and every ~20 s per net).
local lazy_map = {}     -- hash -> net: nets without an anchor, built on demand and thrown away every period
local cur_nets = {}     -- the anchored nets
local dirty_all = true  -- a node that matters was placed/removed: rebuild every net next period
local REBUILD_EVERY = 20
local period = 0
local owed = {}         -- hash -> switched on between two steps: pays at the next one
local prev_on = {}      -- hash -> was a consumer with a signal served in the previous step (to refresh it when that changes)

local function battery_charge(pos)
	return core.get_meta(pos):get_int("charge")
end

local function is_wire(def) return def and (def.groups.redalert_wire or 0) > 0 end

local function build_net(start, map)
	local net = { gates = {}, leaves = {}, wires = {}, members = {}, batteries = {}, gens = {}, solars = {}, machines = {}, consumers = {}, size = 0, charge = 0, capacity = 0 }
	local seen, queue, qi = { [hash(start)] = true }, {}, 1
	local function conductor_of(p)
		local node = get_node_or_nil(p)
		if not node or classify(node.name) ~= "m" then return nil end
		return core.registered_nodes[node.name]
	end
	local function visit(q) -- a neighbour of a conductor: queue it when it conducts, else attach it as a consumer
		local h = hash(q)
		if seen[h] then return end
		local node = get_node_or_nil(q)
		if not node then return end
		local c = classify(node.name)
		if c == "m" then
			seen[h] = true
			queue[#queue + 1] = q
		elseif c == "g" then
			seen[h] = true
			net.gates[#net.gates + 1] = { pos = q, name = node.name }
		elseif c == "l" then
			seen[h] = true
			net.members[h] = net; net.leaves[h] = true
			net.size = net.size + 1
			net.consumers[#net.consumers + 1] = { pos = q, def = core.registered_nodes[node.name] }
		end
	end
	-- the start node may be a consumer asking about itself: it joins the conductors it touches
	local sdef = conductor_of(start)
	if sdef then queue[1] = start
	else
		net.members[hash(start)] = net; net.leaves[hash(start)] = true
		local node = get_node_or_nil(start)
		local d = node and core.registered_nodes[node.name]
		if d and d._mcl_redstone and d._mcl_redstone.update then net.consumers[1] = { pos = start, def = d } end
		for _, dir in ipairs(sixdirs) do
			local q = vector.add(start, dir)
			if conductor_of(q) then seen[hash(q)] = true; queue[#queue + 1] = q end
		end
	end
	while qi <= #queue do
		local p = queue[qi]; qi = qi + 1
		local def = conductor_of(p)
		if def then
			net.members[hash(p)] = net
			net.size = net.size + 1
			local nn = get_node_or_nil(p)
			if nn and is_switch(nn.name) then net.gates[#net.gates + 1] = { pos = p, name = nn.name } end
			local kind = def._redalert
			if kind == "battery" then net.batteries[#net.batteries + 1] = p
			elseif kind == "generator" then net.gens[#net.gens + 1] = p
			elseif kind == "solar" then net.solars[#net.solars + 1] = p
			elseif kind == "machine" then net.machines[#net.machines + 1] = p
			end
			if net.size < MAX_NET then
				if is_wire(def) then
					net.wires[#net.wires + 1] = p
					for _, d in ipairs(hdirs) do -- wires: four sides, climbing one step; up/down only to non-wire parts
						local q = vector.add(p, d)
						visit(q)
						local up, down = vector.add(q, UP), vector.add(q, DOWN)
						local nu, nd = get_node_or_nil(up), get_node_or_nil(down)
						if nu and is_wire(core.registered_nodes[nu.name]) then visit(up) end
						if nd and is_wire(core.registered_nodes[nd.name]) then visit(down) end
					end
					for _, q in ipairs({ vector.add(p, UP), vector.add(p, DOWN) }) do
						local n2 = get_node_or_nil(q)
						if n2 and not is_wire(core.registered_nodes[n2.name]) then visit(q) end
					end
				else
					for _, d in ipairs(sixdirs) do visit(vector.add(p, d)) end
				end
			end
		end
	end
	for _, b in ipairs(net.batteries) do net.charge = net.charge + battery_charge(b) end
	net.capacity = #net.batteries * CAPACITY
	net.alive = net.charge > 0
	for h in pairs(net.members) do
		if map == member_map and map[h] and not net.leaves[h] then dirty_all = true end -- this net touches another one that was built earlier: merge on the next full rebuild
		map[h] = net
	end
	return net
end

local function net_at(pos)
	local h = hash(pos)
	return member_map[h] or lazy_map[h] or build_net(vector.round(pos), lazy_map)
end
redalert.net_at = net_at

---------------------------------------------------------------- anchors (batteries, generators, solar)
local anchors = {} -- hash -> pos
local function register_anchor(pos) anchors[hash(pos)] = vector.copy(pos); dirty_all = true end
local function unregister_anchor(pos) anchors[hash(pos)] = nil; dirty_all = true end
local function matters(name) return classify(name) ~= false end
core.register_on_placenode(function(pos, newnode) if matters(newnode.name) then dirty_all = true end end)
core.register_on_dignode(function(pos, oldnode) if matters(oldnode.name) then dirty_all = true end end)

---------------------------------------------------------------- battery
local function battery_level(charge) if charge <= 0 then return 0 end return math.min(4, math.ceil(charge / (CAPACITY / 4))) end
local battery_names = {}
local function battery_name(level, lit) return "redalert:battery_" .. level .. (lit and "_c" or "") end

local function battery_set(pos, charge, lit)
	local meta = core.get_meta(pos)
	meta:set_int("charge", charge)
	meta:set_string("infotext", S("Redstone Battery") .. "\n" .. S("Charge: @1 / @2", charge, CAPACITY))
	local want = battery_name(battery_level(charge), lit)
	if core.get_node(pos).name ~= want then core.swap_node(pos, { name = want }) end
end

redalert.set_battery = battery_set
for level = 0, 4 do
	for _, lit in ipairs({ false, true }) do
		local suffix = (lit and "_c" or "")
		local name = battery_name(level, lit)
		battery_names[#battery_names + 1] = name
		core.register_node(name, {
			description = S("Redstone Battery"),
			_tt_help = S("Stores 500 power. Optional: keeps spare power for the night and for bursts."),
			_doc_items_longdesc = S("Optional storage for a power network: spare power from generators and solar generators charges it, and the network draws on it when they do not make enough."),
			tiles = { "redalert_battery_top" .. suffix .. ".png", "redalert_battery_top" .. suffix .. ".png", "redalert_battery_side_" .. level .. suffix .. ".png" },
			light_source = lit and 8 or 0,
			groups = { handy = 1, pickaxey = 1, not_in_creative_inventory = (level == 0 and not lit) and 0 or 1 },
			is_ground_content = false,
			sounds = mcl_sounds.node_sound_metal_defaults(),
			_mcl_hardness = 1,
			drop = "redalert:battery_0",
			_redalert = "battery",
			_mcl_redstone = { connects_to = function() return true end },
			on_construct = function(pos) register_anchor(pos); battery_set(pos, 0, false) end,
			after_destruct = function(pos) unregister_anchor(pos) end,
			-- the charge travels with the item (item meta) and returns when it is placed again
			preserve_metadata = function(pos, oldnode, oldmeta, drops)
				local charge = tonumber(oldmeta and oldmeta.charge) or 0
				if charge > 0 and drops[1] then
					local m = drops[1]:get_meta()
					m:set_int("charge", charge)
					m:set_string("description", S("Redstone Battery") .. "\n" .. C("#bbb", S("Charge: @1 / @2", charge, CAPACITY)))
				end
			end,
			after_place_node = function(pos, placer, itemstack)
				local charge = itemstack and itemstack:get_meta():get_int("charge") or 0
				if charge > 0 then battery_set(pos, math.min(CAPACITY, charge), false) end
			end,
		})
	end
end
core.register_craft({
	output = "redalert:battery_0",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
		{ "mcl_redstone:redstone", "mcl_redstone_lamp:lamp_off", "mcl_redstone:redstone" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
	},
})

---------------------------------------------------------------- generator formspec
local function gen_formspec(left, total)
	local pct = (total > 0 and left > 0) and math.floor(left / total * 100) or 0
	return table.concat({
		"formspec_version[4]", "size[11.75,8.6]",
		"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, S("Redstone Generator"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(3.5, 1.3, 1, 1),
		"list[context;src;3.5,1.3;1,1;]",
		"image[3.5,0.1;1,1;default_furnace_fire_bg.png^[lowpart:" .. pct .. ":default_furnace_fire_fg.png]",
		"label[5.2,1.8;" .. F(C(mcl_formspec.label_color, S("Up to @1 power per second, as needed", GEN_RATE))) .. "]",
		"label[0.375,2.9;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 3.3, 9, 3),
		"list[current_player;main;0.375,3.3;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.25, 9, 1),
		"list[current_player;main;0.375,7.25;9,1;]",
		"listring[context;src]", "listring[current_player;main]",
	})
end
---------------------------------------------------------------- the gate
-- a switch the player works: lever, button, pressure plate that is on
local function is_player_source(name)
	local def = core.registered_nodes[name]
	return def ~= nil and (name == "mcl_lever:lever_on" or (def.groups.button_on or 0) > 0 or def.groups.pressure_plate == 2)
end
-- strongest power from player switches touching pos directly (not through wire or blocks): that is free
local function free_power(pos, dir)
	local free = 0
	for _, d in ipairs(sixdirs) do
		if not dir or (d.x == dir.x and d.y == dir.y and d.z == dir.z) then
			local n2 = core.get_node(vector.add(pos, d))
			if is_player_source(n2.name) then
				local ok, p2 = pcall(core.registered_nodes[n2.name]._mcl_redstone.get_power, n2, vector.new(-d.x, -d.y, -d.z))
				if ok and p2 and p2 > free then free = p2 end
			end
		end
	end
	return free
end

-- ask for one unit between two steps (a consumer switching on, a station rail catching a cart): granted from what is spare
function redalert.request(pos)
	local net, h = net_at(pos), hash(pos)
	if net.served and net.served[h] then return true end
	if (net.spare or 0) < 1 then return false end
	net.spare = net.spare - 1
	net.served[h] = true
	owed[h] = true
	return true
end

local orig_get_power = mcl_redstone.get_power
mcl_redstone.get_power = function(pos, dir, option)
	local p = orig_get_power(pos, dir, option)
	if p == 0 or is_relay(core.get_node(pos).name) then return p end
	if free_power(pos, dir) >= p then return p end
	if redalert.request(pos) then return p end
	return 0
end

---------------------------------------------------------------- generator and solar supply
local function fuel_time(stack)
	local res = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
	return res.time
end
-- power left in the fire (older worlds stored seconds of burning)
local function fire_power(meta)
	local old = meta:get_int("burn_left")
	if old > 0 then
		meta:set_int("fuel_power", meta:get_int("fuel_power") + old * GEN_RATE); meta:set_int("fuel_total", old * GEN_RATE); meta:set_int("burn_left", 0)
	end
	return meta:get_int("fuel_power")
end
local function gen_available(pos)
	local meta = core.get_meta(pos)
	local have = fire_power(meta)
	if have < GEN_RATE then
		local stack = meta:get_inventory():get_stack("src", 1)
		if not stack:is_empty() then have = have + math.ceil(fuel_time(stack)) * GEN_RATE end
	end
	return math.min(GEN_RATE, have)
end
local function gen_set_active(pos, active)
	local node = core.get_node(pos)
	local want = active and "redalert:generator_on" or "redalert:generator"
	if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
end
-- take amount power out of a generator, lighting new fuel only when the fire does not hold enough
local function gen_draw(pos, amount)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local have, total = fire_power(meta), meta:get_int("fuel_total")
	while have < amount do
		local stack = inv:get_stack("src", 1)
		if stack:is_empty() then break end
		local res, after = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
		if res.time <= 0 then break end
		inv:set_stack("src", 1, after.items[1])
		total = math.ceil(res.time) * GEN_RATE; have = have + total
	end
	have = have - math.min(have, amount)
	meta:set_int("fuel_power", have); meta:set_int("fuel_total", total)
	meta:set_string("formspec", gen_formspec(have, total))
	gen_set_active(pos, amount > 0)
end
-- rain or snow falling on the panel (not in dry biomes, where Mineclonia shows none)
local function precipitation(pos)
	local state = mcl_weather and mcl_weather.get_weather()
	local above = vector.add(pos, UP)
	if state == "rain" or state == "thunder" then return mcl_weather.has_rain(above) or mcl_weather.has_snow(above) end
	return state == "snow" and mcl_weather.has_snow(above)
end
local function sunlit(pos) return (core.get_natural_light(vector.add(pos, UP)) or 0) >= SOLAR_LIGHT and not precipitation(pos) end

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
	if not def._redalert and not member_map[h] then return nil end
	local net = net_at(pos)
	local lines = { { text = S("Power network"), color = 0xFF8C0A } }
	for _, l in ipairs(status_lines(net)) do lines[#lines + 1] = l end
	local own
	if def._redalert and def._redalert ~= "wire" and def._redalert ~= "frame" then own = core.get_meta(pos):get_string("redalert_state")
	elseif prev_on[h] == false then own = S("Waiting for power") end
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
	for _, c in ipairs(net.consumers) do
		local h = hash(c.pos)
		local n = get_node_or_nil(c.pos)
		if n and classify(n.name) == "l" then
			local ok, p = pcall(orig_get_power, c.pos)
			local signal = ok and p ~= 0 and free_power(c.pos) < p
			if signal or owed[h] then first[#first + 1] = { h = h, pos = c.pos, rank = rank(n.name), signal = signal } end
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
				if d.wants or owed[h] then first[#first + 1] = d end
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
	for _, d in ipairs(machines) do sharers[#sharers + 1] = { d = d, room = 1, got = 0 } end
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
			local c = sharers[(period + i) % #sharers + 1]
			if left >= 1 and c.got < c.room then c.got = c.got + 1; left = left - 1; gave = true end
		end
	end
	for _, c in ipairs(sharers) do
		if c.got > 0 then
			if c.charges then c.d.def._redalert_charged(c.d.pos, c.got) else served[c.d.h] = true; running = running + 1 end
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
	local demand = #first + #machines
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
	for _, d in ipairs(devices) do d.def._redalert_step(d.pos, served[d.h] == true, d.wants, function(title, state) set_state(net, d.pos, title, state) end) end
	for _, d in ipairs(first) do
		if d.signal then new_on[d.h] = served[d.h] == true end
	end
end

local function build_anchored()
	for h, pos in pairs(anchors) do
		local node = get_node_or_nil(pos)
		if node and core.registered_nodes[node.name] and core.registered_nodes[node.name]._redalert then
			if not member_map[h] then
				local net = build_net(pos, member_map)
				net.expires = period + REBUILD_EVERY + (h % REBUILD_EVERY) -- spread the rebuilds over time
				cur_nets[#cur_nets + 1] = net
			end
		elseif node then
			anchors[h] = nil -- the node is gone
		end
	end
end

local function rebuild()
	local dropped = {}
	if dirty_all then
		dirty_all = false
		dropped = cur_nets
		member_map, cur_nets = {}, {}
		build_anchored()
	else
		local keep = {}
		for _, net in ipairs(cur_nets) do
			if net.expires <= period then
				dropped[#dropped + 1] = net
				for h in pairs(net.members) do member_map[h] = nil end
			else
				keep[#keep + 1] = net
			end
		end
		if #dropped > 0 then cur_nets = keep; build_anchored() end
	end
	for _, net in ipairs(dropped) do -- wires that no longer belong to any powered network go dim
		local orphans = {}
		for _, p in ipairs(net.wires) do if not member_map[hash(p)] then orphans[#orphans + 1] = p end end
		paint_wires(orphans, 0)
	end
end

local function step()
	period = period + 1
	lazy_map = {}
	rebuild()
	local new_on = {}
	for _, net in ipairs(cur_nets) do run_net(net, new_on) end
	owed = {}
	local before = prev_on
	prev_on = new_on
	for h, on in pairs(new_on) do
		if before[h] ~= on then
			local p = core.get_position_from_hash(h)
			local n = get_node_or_nil(p)
			if n and classify(n.name) == "l" then mcl_redstone.update_node(p) end
		end
	end
	for h, on in pairs(before) do -- served before and now in no network (wire cut, switch opened): check it again
		if on and new_on[h] == nil and not member_map[h] then
			local p = core.get_position_from_hash(h)
			local n = get_node_or_nil(p)
			if n and classify(n.name) == "l" then mcl_redstone.update_node(p) end
		end
	end
end

---------------------------------------------------------------- generator and solar generator nodes
local gen_def = {
	description = S("Redstone Generator"),
	_tt_help = S("Burns fuel for the network (up to 5 power per second, only as much as is needed)"),
	_doc_items_longdesc = S("Burns coal, wood or other fuel for the power network it touches. It burns only as fast as something needs power or a battery has room."),
	paramtype2 = "facedir",
	groups = { pickaxey = 1, container = 4, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 3,
	_redalert = "generator",
	_mcl_redstone = { connects_to = function() return true end },
	drop = "redalert:generator",
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:get_inventory():set_size("src", 1)
		meta:set_string("formspec", gen_formspec(0, 0))
		register_anchor(pos)
	end,
	after_destruct = function(pos) unregister_anchor(pos) end,
	after_dig_node = mcl_util.drop_items_from_meta_container({ "src" }),
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		if listname == "src" and fuel_time(stack) > 0 then return stack:get_count() end
		return 0
	end,
	allow_metadata_inventory_take = function(pos, listname, index, stack, player)
		if core.is_protected(pos, player:get_player_name()) then return 0 end
		return stack:get_count()
	end,
	allow_metadata_inventory_move = function() return 0 end,
}
core.register_node("redalert:generator", table.merge(gen_def, {
	tiles = { "redalert_generator_top.png", "redalert_generator_top.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_front_off.png" },
}))
core.register_node("redalert:generator_on", table.merge(gen_def, {
	tiles = { "redalert_generator_top.png", "redalert_generator_top.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_side.png", "redalert_generator_front_on.png" },
	light_source = 9,
	groups = table.merge(gen_def.groups, { not_in_creative_inventory = 1 }),
}))
core.register_craft({
	output = "redalert:generator",
	recipe = {
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_furnaces:furnace", "mcl_core:iron_ingot" },
		{ "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:iron_ingot" },
	},
})

core.register_node("redalert:solar", {
	description = S("Solar Generator"),
	_tt_help = S("Makes 1 power per second in daylight"),
	_doc_items_longdesc = S("A red solar panel. In daylight it powers the network it touches; what is not used charges batteries."),
	drawtype = "nodebox",
	paramtype = "light",
	node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.125, 0.5 } },
	selection_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.125, 0.5 } },
	tiles = { "redalert_solar_top.png", "redalert_solar_side.png", "redalert_solar_side.png" },
	groups = { handy = 1, pickaxey = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_glass_defaults(),
	_mcl_hardness = 0.5,
	_redalert = "solar",
	_mcl_redstone = { connects_to = function() return true end },
	on_construct = function(pos) register_anchor(pos) end,
	after_destruct = function(pos) unregister_anchor(pos) end,
})
core.register_craft({
	output = "redalert:solar",
	recipe = {
		{ "mcl_core:glass", "mcl_core:glass", "mcl_core:glass" },
		{ "mcl_redstone:redstone", "mcl_redstone:redstone", "mcl_redstone:redstone" },
		{ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" },
	},
})

core.register_lbm({
	label = "Red Alert: register batteries and generators",
	name = "redalert:register_anchors",
	nodenames = (function() local t = table.copy(battery_names); table.insert(t, "redalert:generator"); table.insert(t, "redalert:generator_on"); table.insert(t, "redalert:solar"); return t end)(),
	run_at_every_load = true,
	action = function(pos) register_anchor(pos) end,
})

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
	for _, net in ipairs(cur_nets) do
		for _, g in ipairs(net.gates) do
			local n = get_node_or_nil(g.pos)
			if n and n.name ~= g.name then
				local was_on, now_on = classify(g.name) == "m", classify(n.name) == "m"
				g.name = n.name
				dirty_all = true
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

dofile(core.get_modpath("redalert") .. "/wire.lua")
dofile(core.get_modpath("redalert") .. "/machines.lua")
dofile(core.get_modpath("redalert") .. "/rails.lua")
dofile(core.get_modpath("redalert") .. "/carts.lua")
dofile(core.get_modpath("redalert") .. "/powerhopper.lua")
dofile(core.get_modpath("redalert") .. "/frame.lua")

-- for tests
redalert.step = step
function redalert.charge_at(pos) local n = net_at(pos); return n.charge, n.alive, n.made, n.cost end
function redalert.stats_at(pos) return net_at(pos).stats end
