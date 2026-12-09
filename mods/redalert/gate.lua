-- Red Alert gate: redstone signals, power lets things act (wrap of mcl_redstone.get_power), hand power, latches. Shared state: I (init.lua).
local I = ...
local hash, sixdirs = I.hash, I.sixdirs
local is_relay, is_stock_hopper, net_at = I.is_relay, I.is_stock_hopper, I.net_at

---------------------------------------------------------------- the gate
-- Redstone signals, power lets things act. Doors, pistons, dispensers and the like pay 1 when they leave rest and then hold free
-- while the signal stays; returning to rest is free. Lamps and powered/activator rails pay 1 per second while on. A hand action
-- (lever on, button press, pressure plate step) makes HAND power that travels with its signal; it is used at once or lost.
local HAND, HAND_TIME = 2, 3
local function is_continuous(name) return name:find("^mcl_redstone_lamp:") ~= nil or name:find("golden_rail") ~= nil or name:find("activator_rail") ~= nil end

-- a door is two nodes but one thing: the position that stands for it, and its other half
local function halves(pos, name)
	if name:find("door") and name:find("_t_%d") then return vector.offset(pos, 0, -1, 0), pos end
	if name:find("door") and name:find("_b_%d") then return pos, vector.offset(pos, 0, 1, 0) end
	return pos
end

-- what has paid and holds (kept across restarts; keyed by position because pistons swap their node)
local storage = core.get_mod_storage()
local latched = {}
for key in pairs(storage:to_table().fields) do
	local h = tonumber(key:match("^latch_(%d+)$"))
	if h then latched[h] = true end
end
local function set_latch(h, on)
	if (latched[h] or false) == on then return end
	latched[h] = on or nil
	storage:set_string("latch_" .. string.format("%.0f", h), on and "1" or "")
end
core.register_on_dignode(function(pos) set_latch(hash(pos), false) end)

-- hand power: a packet remembers every place the switch's signal can reach
local packets, hand_until = {}, {}
local function now_s() return core.get_us_time() / 1e6 end
local function carries(name) return core.get_item_group(name, "redstone_wire") > 0 or is_relay(name) end
local function reach_of(start)
	local reach, queue, qi, n = { [hash(start)] = true }, { { pos = start, spread = true } }, 1, 0
	while qi <= #queue and n < 600 do
		local at = queue[qi]; qi = qi + 1
		local wire = core.get_item_group(core.get_node(at.pos).name, "redstone_wire") > 0
		for _, d in ipairs(sixdirs) do
			local list = { vector.add(at.pos, d) }
			if wire and d.y == 0 then list[2], list[3] = vector.offset(list[1], 0, 1, 0), vector.offset(list[1], 0, -1, 0) end
			for i, q in ipairs(list) do
				local h, name = hash(q), core.get_node(q).name
				if i == 1 then reach[h] = true end
				if carries(name) then
					if not queue[h] then queue[h] = true; reach[h] = true; n = n + 1; queue[#queue + 1] = { pos = q, spread = true } end
				elseif i == 1 and at.spread and not queue[h] and core.get_item_group(name, "opaque") == 1 and core.get_item_group(name, "solid") == 1 then
					queue[h] = true; n = n + 1; queue[#queue + 1] = { pos = q, spread = false } -- a block passes it to its neighbours only
				end
			end
		end
	end
	return reach
end

function redalert.hand_action(pos)
	packets[#packets + 1] = { reach = reach_of(pos), left = HAND, expires = now_s() + HAND_TIME }
end

local function take_hand(pos, other)
	local t = now_s()
	for i = #packets, 1, -1 do
		local k = packets[i]
		if k.expires < t or k.left < 1 then table.remove(packets, i)
		elseif k.reach[hash(pos)] or (other and k.reach[hash(other)]) then
			k.left = k.left - 1
			return true
		end
	end
	return false
end

-- ask for one unit between two steps (a consumer switching on, a station rail catching a cart): granted from what is spare
function redalert.request(pos)
	local net, h = net_at(pos), hash(pos)
	if net.served and net.served[h] then return true end
	if (net.spare or 0) < 1 then return false end
	net.spare = net.spare - 1
	net.served[h] = true
	I.owed[h] = true
	return true
end

local orig_get_power = mcl_redstone.get_power
I.orig_get_power = orig_get_power
local function signal_at(pos, other)
	return orig_get_power(pos) ~= 0 or (other ~= nil and orig_get_power(other) ~= 0)
end
redalert.signal_at = signal_at -- a signal without paying for it (parts that are switched OFF by one)
mcl_redstone.get_power = function(pos, dir, option)
	local p = orig_get_power(pos, dir, option)
	local name = core.get_node(pos).name
	if is_relay(name) or is_stock_hopper(name) then return p end
	local main, second = halves(pos, name)
	local other = second and (vector.equals(main, pos) and second or main)
	local h = hash(main)
	if p == 0 then
		if latched[h] and not signal_at(pos, other) then set_latch(h, false) end
		return 0
	end
	if is_continuous(name) then
		if hand_until[h] then return p end
		if take_hand(pos) then
			hand_until[h] = true
			-- the timer itself ends the unit (a lag spike can fire it early by the clock); then ask again: another unit, or dark
			core.after(1, function() hand_until[h] = nil; mcl_redstone.update_node(pos) end)
			return p
		end
		if redalert.request(pos) then return p end
		return 0
	end
	if latched[h] then return p end
	if take_hand(pos, other) or redalert.request(pos) or (other and redalert.request(other)) then
		set_latch(h, true)
		return p
	end
	return 0
end
-- a lamp lit by hand power when the server stopped would never be asked again
core.register_lbm({ label = "Red Alert: recheck lit lamps", name = "redalert:recheck_lamps", nodenames = { "mcl_redstone_lamp:lamp_on" }, run_at_every_load = true,
	action = function(pos) core.after(2, function() mcl_redstone.update_node(pos) end) end })
redalert.latch = { halves = halves, set = set_latch, is = function(h) return latched[h] == true end, continuous = is_continuous }

-- hand switches: Mineclonia places the "on" node with core.set_node, so its on_construct sees every action. A plate that is
-- stood on is set again and again: that is one step, until we see the plate empty.
local held = {} -- hash -> pressed plate with something still on it
local function occupied(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	if not def or (def.groups.pressure_plate or 0) == 0 then return false end
	local by = def._mcl_pressureplate_activated_by or { any = true }
	for obj in core.objects_inside_radius(pos, 1) do
		local e, p, props = obj:get_luaentity(), obj:get_pos(), obj:get_properties()
		if p and props and not obj:get_attach() and (by.any or (by.mob and e and e.is_mob) or (by.player and obj:is_player())) then
			local box = props.collisionbox
			if (obj:is_player() or props.physical or (e and e.name == "__builtin:item")) and p.y + box[2] <= pos.y - 7 / 16
				and p.x + box[1] < pos.x + 7 / 16 and p.x + box[4] > pos.x - 7 / 16
				and p.z + box[3] < pos.z + 7 / 16 and p.z + box[6] > pos.z - 7 / 16 then return true end
		end
	end
	return false
end
local held_acc = 0
core.register_globalstep(function(dt)
	held_acc = held_acc + dt
	if held_acc < 0.1 then return end
	held_acc = 0
	for h, pos in pairs(held) do
		if not occupied(pos) then held[h] = nil end
	end
end)
core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_nodes) do
		local plate = def.groups.pressure_plate == 2
		if name == "mcl_lever:lever_on" or (def.groups.button_on or 0) > 0 or plate then
			local construct = def.on_construct
			def.on_construct = function(pos, ...)
				local fresh = true
				if plate then
					local h = hash(pos)
					fresh = not held[h]
					held[h] = vector.new(pos)
				end
				if fresh then redalert.hand_action(pos) end
				if construct then return construct(pos, ...) end
			end
		end
	end
end)
