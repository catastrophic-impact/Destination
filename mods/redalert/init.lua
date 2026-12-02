-- Red Alert: redstone only works on a powered network.
-- A network is the conductors that touch each other (power wire, batteries, generators, solar, machines; never plain blocks
-- or redstone wire) plus the consumers (doors, lamps, hoppers ...) that touch a conductor. A signal that arrives through
-- redstone wire is "paid": it needs a live network at the consumer. A signal from a source touching the consumer directly
-- (lever, button, torch, plate ...) is free. Built around batteries, generators and solar generators. Batteries (500 power) are charged by generators; every consumer on the network costs
-- 1 power per second it was on (at least 1 s per activation). A network with an empty battery (or no battery) is dead:
-- every mcl_redstone.get_power(pos) of a member answers 0, so lamps, doors, hoppers, pistons ... switch off.
-- Wraps (listed in patches/MINECLONIA_CHANGES.md): mcl_redstone.get_power. Calls mcl_redstone.update_node.
if destination_features and not destination_features.enabled("redalert") then return end -- switched off for this world
local S = core.get_translator("redalert")
local F = core.formspec_escape
local C = core.colorize

redalert = {}
local CAPACITY = 500        -- power per battery
local GEN_RATE = 5          -- power per second from a burning generator
local SOLAR_PERIOD = 5      -- seconds per 1 power from a solar generator
local SOLAR_LIGHT = 12      -- natural light needed (Mineclonia: 14 = full day)
local MAX_NET = 3000        -- members per network
local hash = core.hash_node_position
local get_node_or_nil = core.get_node_or_nil
local sixdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local hdirs = { sixdirs[1], sixdirs[2], sixdirs[5], sixdirs[6] }
local UP, DOWN = vector.new(0, 1, 0), vector.new(0, -1, 0)

---------------------------------------------------------------- networks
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
local on_until = {}     -- hash -> period in which the consumer was on
local prev_alive = {}   -- hash -> alive state of the previous period (to refresh consumers when a network dies/revives)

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

---------------------------------------------------------------- the gate
-- strongest power from sources touching pos directly (not redstone wire, not through blocks): those are free
local function direct_power(pos, dir)
	local direct = 0
	for _, d in ipairs(sixdirs) do
		if not dir or (d.x == dir.x and d.y == dir.y and d.z == dir.z) then
			local n2 = core.get_node(vector.add(pos, d))
			local d2 = core.registered_nodes[n2.name]
			if d2 and (d2.groups.redstone_wire or 0) == 0 and d2._mcl_redstone and d2._mcl_redstone.get_power then
				local ok, p2 = pcall(d2._mcl_redstone.get_power, n2, vector.new(-d.x, -d.y, -d.z))
				if ok and p2 and p2 > direct then direct = p2 end
			end
		end
	end
	return direct
end

local orig_get_power = mcl_redstone.get_power
mcl_redstone.get_power = function(pos, dir, option)
	local p = orig_get_power(pos, dir, option)
	if p == 0 then return 0 end
	if direct_power(pos, dir) >= p then return p end -- free: a direct source gives all of it
	local net = net_at(pos)
	if not net.alive then return 0 end
	on_until[hash(pos)] = period
	return p
end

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
			_tt_help = S("Stores 500 redstone power. Charged by generators."),
			_doc_items_longdesc = S("Redstone only works on a network with a charged battery. Connect it with redstone to generators and to the things that should run."),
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

---------------------------------------------------------------- generator (one fuel slot)
local function gen_formspec(left, total)
	local pct = (total > 0 and left > 0) and math.floor(left / total * 100) or 0
	return table.concat({
		"formspec_version[4]", "size[11.75,8.6]",
		"label[0.375,0.375;" .. F(C(mcl_formspec.label_color, S("Redstone Generator"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(3.5, 1.3, 1, 1),
		"list[context;src;3.5,1.3;1,1;]",
		"image[3.5,0.1;1,1;default_furnace_fire_bg.png^[lowpart:" .. pct .. ":default_furnace_fire_fg.png]",
		"label[5.2,1.8;" .. F(C(mcl_formspec.label_color, S("@1 power per second while burning", GEN_RATE))) .. "]",
		"label[0.375,2.9;" .. F(C(mcl_formspec.label_color, S("Inventory"))) .. "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 3.3, 9, 3),
		"list[current_player;main;0.375,3.3;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.25, 9, 1),
		"list[current_player;main;0.375,7.25;9,1;]",
		"listring[context;src]", "listring[current_player;main]",
	})
end
local function fuel_time(stack)
	local res = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
	return res.time
end
local function gen_set_active(pos, active)
	local node = core.get_node(pos)
	local want = active and "redalert:generator_on" or "redalert:generator"
	if node.name ~= want then core.swap_node(pos, { name = want, param2 = node.param2 }) end
end
-- one period (1 s) of a generator; returns the power it made
local function gen_step(pos, room)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local left, total = meta:get_int("burn_left"), meta:get_int("burn_total")
	if left <= 0 and room then
		local stack = inv:get_stack("src", 1)
		if not stack:is_empty() then
			local res, after = core.get_craft_result({ method = "fuel", width = 1, items = { stack } })
			if res.time > 0 then
				inv:set_stack("src", 1, after.items[1])
				left = math.ceil(res.time); total = left
			end
		end
	end
	local made = 0
	if left > 0 and room then made = GEN_RATE; left = left - 1 end
	meta:set_int("burn_left", left); meta:set_int("burn_total", total)
	meta:set_string("formspec", gen_formspec(left, total))
	meta:set_string("infotext", made > 0 and S("Redstone Generator (burning)") or S("Redstone Generator"))
	gen_set_active(pos, made > 0)
	return made
end
local gen_def = {
	description = S("Redstone Generator"),
	_tt_help = S("Burns fuel and charges connected batteries (5 power per second)"),
	_doc_items_longdesc = S("Burns coal, wood or other fuel and charges a battery connected to it with redstone. It only burns while there is room in a battery."),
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

---------------------------------------------------------------- solar generator
local solar_acc = {}
local function solar_step(pos)
	local light = core.get_natural_light(vector.add(pos, UP)) or 0
	if light < SOLAR_LIGHT then return 0 end
	local h = hash(pos)
	solar_acc[h] = (solar_acc[h] or 0) + 1
	if solar_acc[h] >= SOLAR_PERIOD then solar_acc[h] = 0; return 1 end
	return 0
end
core.register_node("redalert:solar", {
	description = S("Solar Generator"),
	_tt_help = S("Charges connected batteries in daylight (1 power per 5 seconds)"),
	_doc_items_longdesc = S("A red solar panel. In daylight it charges a battery connected to it with redstone, slowly."),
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

---------------------------------------------------------------- the 1 second power step
local function consumer_active(c)
	local r, pos = c.def._mcl_redstone, c.pos
	if r.update then
		local ok, p = pcall(orig_get_power, pos)
		return ok and p ~= 0 and direct_power(pos) < p -- only paid power costs
	end
	local node = core.get_node(pos)
	for _, d in ipairs(sixdirs) do
		local ok, p = pcall(r.get_power, node, d)
		if ok and p and p ~= 0 then return true end
	end
	return false
end

local function refresh_net(net)
	local live = {}
	net.charge = 0
	for _, b in ipairs(net.batteries) do
		local n = get_node_or_nil(b)
		local d = n and core.registered_nodes[n.name]
		if d and d._redalert == "battery" then live[#live + 1] = b; net.charge = net.charge + battery_charge(b) end
	end
	net.batteries = live
	net.capacity = #live * CAPACITY
	net.alive = net.charge > 0
	if net.wire_alive ~= net.alive then -- paint the power wires: palette index 1 = alive, 0 = dead
		net.wire_alive = net.alive
		local idx = net.alive and 1 or 0
		for _, p in ipairs(net.wires) do
			local n = get_node_or_nil(p)
			if n and n.param2 ~= idx and (core.registered_nodes[n.name] or {groups = {}}).groups.redalert_wire then core.swap_node(p, { name = n.name, param2 = idx }) end
		end
	end
end

local function finish_period()
	for _, net in ipairs(cur_nets) do
		refresh_net(net) -- batteries may have changed since the period began: read them fresh
		-- generation first (generators only burn while a battery has room), then the drain of the consumers that were on
		local room = net.charge < net.capacity
		local made = 0
		for _, p in ipairs(net.gens) do
			local n = get_node_or_nil(p)
			if n and core.registered_nodes[n.name] and core.registered_nodes[n.name]._redalert == "generator" then made = made + gen_step(p, room) end
		end
		for _, p in ipairs(net.solars) do
			local n = get_node_or_nil(p)
			if room and n and n.name == "redalert:solar" then made = made + solar_step(p) end
		end
		local cost = 0
		for _, p in ipairs(net.machines) do
			local n = get_node_or_nil(p)
			local def = n and core.registered_nodes[n.name]
			if def and def._redalert == "machine" and def._redalert_step(p, net.alive) then cost = cost + 1 end
		end
		if net.alive then
			for _, c in ipairs(net.consumers) do
				if on_until[hash(c.pos)] == period or consumer_active(c) then cost = cost + 1 end
			end
		end
		net.made, net.cost = made, cost
		local total = math.max(0, math.min(net.capacity, net.charge + made - cost))
		local left = total
		for _, b in ipairs(net.batteries) do
			local n = get_node_or_nil(b)
			if n and core.registered_nodes[n.name] and core.registered_nodes[n.name]._redalert == "battery" then
				local c = math.min(CAPACITY, left); left = left - c
				battery_set(b, c, total > net.charge)
			end
		end
		net.charge = total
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

local function begin_period()
	period = period + 1
	lazy_map, on_until = {}, {}
	if dirty_all then
		dirty_all = false
		member_map, cur_nets = {}, {}
		build_anchored()
	else
		local keep, expired = {}, false
		for _, net in ipairs(cur_nets) do
			if net.expires <= period then
				expired = true
				for h in pairs(net.members) do member_map[h] = nil end
			else
				keep[#keep + 1] = net
			end
		end
		if expired then cur_nets = keep; build_anchored() end
	end
	local new_prev = {}
	for _, net in ipairs(cur_nets) do refresh_net(net) end
	for _, net in ipairs(cur_nets) do
		for _, c in ipairs(net.consumers) do
			local h = hash(c.pos)
			new_prev[h] = { alive = net.alive }
			if c.def._mcl_redstone.update and (prev_alive[h] == nil or prev_alive[h].alive ~= net.alive) then mcl_redstone.update_node(c.pos) end
		end
	end
	for h, was in pairs(prev_alive) do -- a consumer that dropped out of every network (a gate opened, a wire was cut): re-check it
		if new_prev[h] == nil and was.alive then
			local p = core.get_position_from_hash(h)
			local n = get_node_or_nil(p)
			if n and classify(n.name) == "l" then mcl_redstone.update_node(p) end
		end
	end
	prev_alive = new_prev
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
local scan_acc = 0

local acc = 0
core.register_globalstep(function(dt)
	scan_acc = scan_acc + dt
	if scan_acc >= 0.25 then scan_acc = 0; scan_switches() end
	acc = acc + dt
	if acc < 1 then return end
	acc = acc - 1
	finish_period()
	begin_period()
end)

dofile(core.get_modpath("redalert") .. "/wire.lua")
dofile(core.get_modpath("redalert") .. "/machines.lua")
dofile(core.get_modpath("redalert") .. "/rails.lua")
dofile(core.get_modpath("redalert") .. "/powerhopper.lua")
dofile(core.get_modpath("redalert") .. "/frame.lua")

-- for tests
function redalert.step() finish_period(); begin_period() end
function redalert.charge_at(pos) local n = net_at(pos); return n.charge, n.alive, n.made, n.cost end
