-- Red Alert networks: which nodes are conductors, how a network is walked, anchors (batteries, generators, solar). Shared state: I (init.lua).
local I = ...
local hash, get_node_or_nil = I.hash, I.get_node_or_nil
local sixdirs, hdirs, UP, DOWN = I.sixdirs, I.hdirs, I.UP, I.DOWN
local CAPACITY, MAX_NET = I.CAPACITY, I.MAX_NET

---------------------------------------------------------------- networks
-- signal parts that only pass a signal on: never charged, never blocked, and never a free source
local function is_relay(name) return name:find("^mcl_repeaters:") ~= nil or name:find("^mcl_comparators:") ~= nil or name:find("^mcl_redstone_torch:") ~= nil or name:find("^redalert:junction") ~= nil end

-- stock hoppers: a signal switches them off, which is rest: always free, they are never asked to pay
local function is_stock_hopper(name) return name:find("^mcl_hoppers:") ~= nil end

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
	elseif is_relay(name) or is_stock_hopper(name) then c = false
	elseif (def.groups.redstone_wire or 0) == 0 and def._mcl_redstone and def._mcl_redstone.update then c = "l"
	else c = false end
	class_cache[name] = c
	return c
end


local function battery_charge(pos)
	return core.get_meta(pos):get_int("charge")
end


local function is_wire(def) return def and (def.groups.redalert_wire or 0) > 0 end

local function build_net(start, map, peek)
	local get_node_or_nil = peek or get_node_or_nil -- how nodes are read (camera lines also load what is not in memory)
	local net = { gates = {}, leaves = {}, wires = {}, members = {}, batteries = {}, gens = {}, solars = {}, machines = {}, cameras = {}, consumers = {}, size = 0, charge = 0, capacity = 0 }
	local seen, queue, qi = { [hash(start)] = true }, {}, 1
	local function conductor_of(p)
		local node = get_node_or_nil(p)
		if not node or classify(node.name) ~= "m" then return nil end
		return core.registered_nodes[node.name]
	end
	-- a node with _redalert_port (the security monitor) is part of a network through that one side only
	local function open_to(q, from)
		local n = get_node_or_nil(q)
		local d = n and core.registered_nodes[n.name]
		return not (d and d._redalert_port) or vector.equals(vector.add(q, d._redalert_port(n)), from)
	end
	local function visit(q, from) -- a neighbour of a conductor: queue it when it conducts, else attach it as a consumer
		local h = hash(q)
		if seen[h] or not open_to(q, from) then return end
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
			if conductor_of(q) and open_to(q, start) then seen[hash(q)] = true; queue[#queue + 1] = q end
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
			elseif kind == "camera" then net.cameras[#net.cameras + 1] = p
			end
			if net.size < MAX_NET then
				if is_wire(def) then net.wires[#net.wires + 1] = p end
				if is_wire(def) and not def._redalert_face then
					for _, d in ipairs(hdirs) do -- wires: four sides, climbing one step; up/down only to non-wire parts
						local q = vector.add(p, d)
						visit(q, p)
						local up, down = vector.add(q, UP), vector.add(q, DOWN)
						local nu, nd = get_node_or_nil(up), get_node_or_nil(down)
						if nu and is_wire(core.registered_nodes[nu.name]) then visit(up, p) end
						if nd and is_wire(core.registered_nodes[nd.name]) then visit(down, p) end
						-- a camera one step up or down connects too
						if nu and redalert.is_camera(nu.name) and redalert.step_clear(p) then visit(up, p) end
						if nd and redalert.is_camera(nd.name) and redalert.step_clear(down) then visit(down, p) end
					end
					for _, q in ipairs({ vector.add(p, UP), vector.add(p, DOWN) }) do
						local n2 = get_node_or_nil(q)
						local d2 = n2 and core.registered_nodes[n2.name]
						if n2 and (not is_wire(d2) or d2._redalert_face) then visit(q, p) end
					end
				elseif def._redalert_port then
					local q = vector.add(p, def._redalert_port(nn))
					visit(q, p)
				else
					for _, d in ipairs(sixdirs) do visit(vector.add(p, d), p) end
					if def._redalert == "camera" then -- and the floor wires one step up or down
						for _, d in ipairs(hdirs) do
							local up, down = vector.add(vector.add(p, d), UP), vector.add(vector.add(p, d), DOWN)
							local nu, nd = get_node_or_nil(up), get_node_or_nil(down)
							if nu and redalert.is_floor_wire(nu.name) and redalert.step_clear(p) then visit(up, p) end
							if nd and redalert.is_floor_wire(nd.name) and redalert.step_clear(down) then visit(down, p) end
						end
					end
				end
			end
		end
	end
	for _, b in ipairs(net.batteries) do net.charge = net.charge + battery_charge(b) end
	net.capacity = #net.batteries * CAPACITY
	net.alive = net.charge > 0
	for h in pairs(net.members) do
		if map == I.member_map and map[h] and not net.leaves[h] then I.dirty_all = true end -- this net touches another one that was built earlier: merge on the next full rebuild
		map[h] = net
	end
	return net
end

local function net_at(pos)
	local h = hash(pos)
	return I.member_map[h] or I.lazy_map[h] or build_net(vector.round(pos), I.lazy_map)
end
redalert.net_at = net_at
-- a fresh walk from pos that is not remembered (the monitor looks along its camera lines with this)
function redalert.walk(pos, peek) return build_net(pos, {}, peek) end

---------------------------------------------------------------- anchors (batteries, generators, solar)
local anchors = {} -- hash -> pos
local function register_anchor(pos) anchors[hash(pos)] = vector.copy(pos); I.dirty_all = true end
local function unregister_anchor(pos) anchors[hash(pos)] = nil; I.dirty_all = true end
local function matters(name) return classify(name) ~= false end
core.register_on_placenode(function(pos, newnode) if matters(newnode.name) then I.dirty_all = true end end)
core.register_on_dignode(function(pos, oldnode) if matters(oldnode.name) then I.dirty_all = true end end)

I.classify, I.is_relay, I.is_stock_hopper, I.is_switch = classify, is_relay, is_stock_hopper, is_switch
I.battery_charge, I.build_net, I.net_at = battery_charge, build_net, net_at
I.anchors, I.register_anchor, I.unregister_anchor = anchors, register_anchor, unregister_anchor
