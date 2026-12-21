-- Red Alert wood rail: cheap, joins the real rails (same raillike group), slows carts more than a plain rail (net acceleration -1.0 instead of friction -0.4).
local S = core.get_translator("redalert")
local base = core.registered_nodes["mcl_minecarts:rail"]
if base then
	local d = table.copy(base)
	d.name = nil
	d.description = S("Wood Rail")
	d._tt_help = S("Cheap track, slows minecarts down")
	d._doc_items_longdesc = S("A cheap wooden track. It joins normal rails but slows minecarts down more than iron rails.")
	d._doc_items_usagehelp = nil
	d.tiles = { "redalert_woodrail.png", "redalert_woodrail_curved.png", "redalert_woodrail_t_junction.png", "redalert_woodrail_crossing.png" }
	d.inventory_image = "redalert_woodrail.png"
	d.wield_image = "redalert_woodrail.png"
	d._rail_acceleration = -1.0
	d.sounds = mcl_sounds.node_sound_wood_defaults()
	core.register_node("redalert:wood_rail", d)
	core.register_craft({
		output = "redalert:wood_rail 6",
		recipe = {
			{ "mcl_core:stick", "", "mcl_core:stick" },
			{ "mcl_core:stick", "group:wood", "mcl_core:stick" },
			{ "mcl_core:stick", "", "mcl_core:stick" },
		},
	})
end

---------------------------------------------------------------- Station Rail
-- A powered stop: a cart that rolls onto it is held (snapped to the middle of the rail), stays at least DWELL seconds, waits until
-- every Power Hopper touching the rail has been idle for HOPPER_IDLE seconds, then is pushed on in the direction it came rolling.
-- A cart set down by hand goes the way the placer faced; the screwdriver turns a waiting cart. The heading lives on the cart
-- (field _redalert_dir) and is saved with it, so it survives restarts.
-- It is a network member (touch a power wire, battery or Power Hopper); without power it is an ordinary rail (carts pass),
-- and a cart it already holds waits until power returns.
-- Costs 1 power per second while it holds a cart.
local DWELL, HOPPER_IDLE, PUSH = 3, 1.5, 4
local SETTLE = 0.5 -- a Charging Rail starts to charge this long after the cart stands still on it
local state = {}   -- hash -> { cart = object, since, leaving }
local hash = core.hash_node_position
local nbr = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }

local function carts_in_cell(pos)
	local list = {}
	for obj in core.objects_inside_radius(pos, 1.2) do
		local e = obj:get_luaentity()
		if e and e.name and e.name:find("^mcl_minecarts:") and e.name:find("minecart") then
			local p = obj:get_pos()
			if math.floor(p.x + 0.5) == pos.x and math.floor(p.z + 0.5) == pos.z and math.abs(p.y - pos.y) < 1 then list[#list + 1] = obj end
		end
	end
	return list
end

local function hoppers_idle(pos)
	for _, d in ipairs(nbr) do
		local n = core.get_node(vector.add(pos, d)).name
		if n:find("^redalert:power_hopper") and redalert.hopper_busy(vector.add(pos, d), HOPPER_IDLE) then return false end
	end
	return true
end

-- is there track leading away in this direction (level, or one up or down)?
local function track(pos, dir)
	for dy = -1, 1 do
		if core.get_item_group(core.get_node(vector.offset(pos, dir.x, dy, dir.z)).name, "rail") > 0 then return true end
	end
	return false
end

-- away from the block or redstone/power part sitting where one end of the rail would continue: first an activator (lever, button,
-- redstone, power part), else a solid block; nil when neither end has one
local function away(pos)
	local block
	for _, d in ipairs({ nbr[1], nbr[2], nbr[5], nbr[6] }) do
		local name = core.get_node(vector.add(pos, d)).name
		local def = core.registered_nodes[name]
		local back = vector.multiply(d, -1)
		if def and core.get_item_group(name, "rail") == 0 and track(pos, back) then
			if def._redalert or def._mcl_redstone then return back end
			if core.get_item_group(name, "solid") == 1 and core.get_item_group(name, "opaque") == 1 then block = block or back end
		end
	end
	return block
end

-- where to send the held cart: on its heading (the way it came, was placed or was turned). One without a heading, or rolled to the
-- end of the line, goes away from the block or activator. Without either it stays.
local function heading(pos, want)
	if want and track(pos, want) then return want end
	return away(pos)
end

-- the ways out of a station, in the order the screwdriver steps through them; the first one wins when a placer faces exactly across
local ways = {
	{ dir = nbr[1], name = S("east") }, { dir = nbr[5], name = S("north") },
	{ dir = nbr[2], name = S("west") }, { dir = nbr[6], name = S("south") },
}

-- the way out closest to where the placer faces
local function faced(pos, yaw)
	local look, best, score = core.yaw_to_dir(yaw), nil, -2
	for _, w in ipairs(ways) do
		local dot = look.x * w.dir.x + look.z * w.dir.z
		if track(pos, w.dir) and dot > score + 1e-4 then best, score = w.dir, dot end
	end
	return best
end

redalert.station_faced = faced

-- screwdriver on a station with a waiting cart: step to the next way out
local function turn(pos, cart, user)
	local e = cart:get_luaentity()
	if not e then return false end
	local now, at = heading(pos, e._redalert_dir), 0
	for i, w in ipairs(ways) do if now and vector.equals(w.dir, now) then at = i end end
	for step = 1, #ways do
		local w = ways[(at + step - 1) % #ways + 1]
		if track(pos, w.dir) then
			e._redalert_dir = w.dir
			if user and user:is_player() then core.chat_send_player(user:get_player_name(), S("Station Rail: the cart will leave @1", w.name)) end
			return true
		end
	end
	return false
end

-- has the cart stood still on its stop for SETTLE seconds (the Charging Rail charges only then)
function redalert.station_settled(e)
	local p = e.object:get_pos()
	if not p then return false end
	p = vector.round(p)
	for _, dy in ipairs({ 0, -1, 1 }) do
		local s = state[hash(vector.offset(p, 0, dy, 0))]
		if s and s.cart == e.object then return core.get_us_time() / 1e6 - s.since >= SETTLE end
	end
	return false
end

-- is this cart the one a Station Rail holds right now
function redalert.station_holds(e)
	local p = e.object:get_pos()
	if not p then return false end
	p = vector.round(p)
	for _, dy in ipairs({ 0, -1, 1 }) do
		local s = state[hash(vector.offset(p, 0, dy, 0))]
		if s and s.cart == e.object then return true end
	end
	return false
end

-- the two stops: the Station Rail holds every cart (hoppers, unloading); the Charging Rail holds only a red cart that is missing at least
-- MISSING of its battery, charges it at twice the speed and lets it go when it is full (or when the rail loses power)
local KINDS = { ["redalert:station_rail"] = {}, ["redalert:charge_rail"] = { only_charge = true, rate = 2 } }
local MISSING = 0.05
function redalert.is_stop(name) return KINDS[name] ~= nil end

-- would the stop at pos hold this cart (a bot looks ahead with it, so it can slow down before the rail sees it)
function redalert.stop_wants(pos, e)
	local kind = KINDS[core.get_node(pos).name]
	if not kind then return false end
	local s = state[hash(pos)]
	if s and ((s.cart and s.cart ~= e.object) or (s.leaving and s.leaving ~= e.object)) then return false end -- taken: a bot rolls on, a cart does not wait
	if not kind.only_charge then return true end
	local cap = e._redalert_cap or 0
	return redalert.carts[e.name] ~= nil and cap > 0 and (redalert.cart_missing(e) >= cap * MISSING or not e._redalert_found)
end

-- push the held cart on its way
local function release(h, s, e, pos)
	local dir = e and heading(pos, e._redalert_dir)
	if not dir then return end
	e._redalert_dir = nil
	local bots = redalert.bots
	mcl_minecarts:set_velocity(e, dir, bots and e.name == bots.ENTITY and 3 or PUSH) -- a bot leaves at its cruise speed
	state[h] = { leaving = s.cart }
end

local function station_tick(pos)
	local h, now = hash(pos), core.get_us_time() / 1e6
	local kind = KINDS[core.get_node(pos).name]
	local s = state[h]
	local carts = carts_in_cell(pos)
	if s and s.leaving then
		local still = false
		for _, o in ipairs(carts) do if o == s.leaving then still = true end end
		if not still then state[h] = nil; s = nil end
	end
	if s and s.leaving then return end
	if s and s.cart then
		local still = false
		for _, o in ipairs(carts) do if o == s.cart then still = true end end
		if not still then state[h] = nil; return end
		local e = s.cart:get_luaentity()
		local full = not (e and redalert.carts[e.name]) or redalert.cart_missing(e) == 0
		local powered = redalert.request(pos)
		local spec = e and redalert.carts[e.name]
		if kind.only_charge then
			if full or not powered then release(h, s, e, pos) end -- nothing to wait for: a dead rail lets it go
			return
		end
		if powered and spec and spec.at_station then spec.at_station(pos, e) end
		if powered and now - s.since >= DWELL and full and hoppers_idle(pos) then release(h, s, e, pos) end
		return
	end
	if #carts == 0 or not redalert.request(pos) then return end
	for _, o in ipairs(carts) do
		local e = o:get_luaentity()
		if redalert.stop_wants(pos, e) then
			local v = o:get_velocity()
			local dir
			if v and math.sqrt(v.x * v.x + v.z * v.z) > 0.3 then
				local l = math.sqrt(v.x * v.x + v.z * v.z)
				dir = vector.new(v.x / l, 0, v.z / l)
				if math.abs(dir.x) >= math.abs(dir.z) then dir = vector.new(dir.x > 0 and 1 or -1, 0, 0) else dir = vector.new(0, 0, dir.z > 0 and 1 or -1) end
				e._redalert_dir = dir -- a standing cart keeps the heading it already has
				local bots = redalert.bots
				if bots and e.name == bots.ENTITY then -- a bot rolls to the middle of the cell first, no snap
					if not bots.arrived(e, pos, dir) then bots.roll(e, dir); return end
				end
			end
			e._velocity = vector.zero(); e._old_pos = nil
			o:set_velocity(vector.zero()); o:set_acceleration(vector.zero())
			local p = o:get_pos(); o:set_pos(vector.new(pos.x, p.y, pos.z))
			state[h] = { cart = o, since = now }
			if e then redalert.cart_at_station(e) end
			return
		end
	end
end

if base then
	local d = table.copy(base)
	d.name = nil
	d.description = S("Station Rail")
	d._tt_help = S("Powered stop: holds a cart until the Power Hoppers beside it are done, then sends it on")
	d._doc_items_longdesc = S("A powered rail that stops a minecart rolling onto it, waits at least three seconds and until every Power Hopper touching it has finished moving items, then pushes the cart on the way it came (a cart set down on it by hand leaves the way you were facing; a screwdriver turns a waiting cart). It needs power: touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail. A red cart is also charged here (up to 20 power per second) and stays until it is full. Costs 1 power per second while it holds a cart.")
	d._doc_items_usagehelp = nil
	d.tiles = { "redalert_woodrail.png^redalert_plug.png", "redalert_woodrail_curved.png", "redalert_woodrail_t_junction.png", "redalert_woodrail_crossing.png" }
	d.inventory_image = "redalert_woodrail.png^redalert_plug.png"
	d.wield_image = d.inventory_image
	d.sounds = mcl_sounds.node_sound_metal_defaults()
	d._redalert = "machine"
	d._redalert_priority = true
	d._redalert_wants = function(pos) local s = state[hash(pos)]; return s ~= nil and s.cart ~= nil end
	local function held(pos) -- the red cart held here, if any
		local s = state[hash(pos)]
		local e = s and s.cart and s.cart:get_luaentity()
		return e and redalert.carts[e.name] and e or nil
	end
	d._redalert_charge = function(pos) local e = held(pos); return e and math.min(redalert.CART_CHARGE_RATE, redalert.cart_missing(e)) or 0 end
	d._redalert_charged = function(pos, n) local e = held(pos); if e then redalert.cart_set_charge(e, e._redalert_charge + n); redalert.cart_at_station(e) end end
	d._redalert_step = function(pos, powered, wants, show)
		local e = held(pos)
		local holding = e and redalert.cart_missing(e) > 0 and S("Charging a cart: @1 / @2", e._redalert_charge, (e._redalert_cap or 0)) or S("Holding a cart")
		show(S("Station Rail"), (not wants and S("Waiting for a cart")) or (powered and holding) or S("Waiting for power"))
	end
	d.on_rotate = function(pos, _, user)
		local s = state[hash(pos)]
		return s ~= nil and s.cart ~= nil and turn(pos, s.cart, user)
	end
	d.on_construct = function(pos) core.get_node_timer(pos):start(0.1) end
	d.on_timer = function(pos) station_tick(pos); core.get_node_timer(pos):start(0.1); return false end
	d.after_destruct = function(pos) local h = hash(pos); state[h] = nil end
	core.register_node("redalert:station_rail", d)
	local c = table.copy(d) -- the Charging Rail: the same stop, only charges (see KINDS)
	c.description = S("Charging Rail")
	c._tt_help = S("Charges a red cart or bot that needs it, twice as fast as a Station Rail")
	c._doc_items_longdesc = S("A powered rail that stops a bot or red cart that is missing at least 5% of its battery, charges it at up to 40 power per second and lets it roll on when it is full. Full ones and plain minecarts roll over it. It needs power: touch it to a power wire or a battery. Without power it is an ordinary rail, and a cart waiting on it is let go. It does not unload and does not wait for hoppers. Costs power only while it charges.")
	c.tiles = { "redalert_woodrail.png^redalert_chargebolt.png", "redalert_woodrail_curved.png", "redalert_woodrail_t_junction.png", "redalert_woodrail_crossing.png" }
	c.inventory_image = "redalert_woodrail.png^redalert_chargebolt.png"
	c.wield_image = c.inventory_image
	c._redalert_wants = function(pos) local e = held(pos); return e ~= nil and redalert.station_settled(e) end -- no power drawn and no green light until it stands still
	c._redalert_charge = function(pos) local e = held(pos); return e and redalert.station_settled(e) and math.min(redalert.CART_CHARGE_RATE * KINDS["redalert:charge_rail"].rate, redalert.cart_missing(e)) or 0 end
	c._redalert_step = function(pos, powered, wants, show)
		local e = held(pos)
		local state_line = e and (redalert.station_settled(e) and S("Charging: @1 / @2", e._redalert_charge, e._redalert_cap or 0) or S("Stopping")) or S("Waiting for a cart")
		show(S("Charging Rail"), (not wants and (e and S("Stopping") or S("Waiting for a cart"))) or (powered and state_line) or S("Waiting for power"))
	end
	core.register_node("redalert:charge_rail", c)
	core.register_lbm({ label = "Restart Station Rail timers", name = "redalert:station_rail_timers", nodenames = { "redalert:station_rail", "redalert:charge_rail" }, run_at_every_load = true, action = function(pos) core.get_node_timer(pos):start(0.1) end })
	-- remember where the placer of a cart on a Station Rail was facing
	local place = mcl_minecarts.place_minecart
	function mcl_minecarts.place_minecart(itemstack, pointed_thing, placer)
		local pos
		if placer and placer:is_player() and pointed_thing.type == "node" then
			if redalert.is_stop(core.get_node(pointed_thing.under).name) then pos = pointed_thing.under
			elseif not mcl_minecarts:is_rail(pointed_thing.under) and redalert.is_stop(core.get_node(pointed_thing.above).name) then pos = pointed_thing.above end
		end
		if not pos then return place(itemstack, pointed_thing, placer) end
		local before = {}
		for _, o in ipairs(carts_in_cell(pos)) do before[o] = true end
		local dir = faced(pos, placer:get_look_horizontal())
		local result = place(itemstack, pointed_thing, placer)
		for _, o in ipairs(carts_in_cell(pos)) do
			if not before[o] then o:get_luaentity()._redalert_dir = dir end
		end
		return result
	end
	core.register_on_mods_loaded(function()
		-- save the heading with every kind of cart
		for name, def in pairs(core.registered_entities) do
			if name:find("^mcl_minecarts:") and name:find("minecart") then
				local activate, save = def.on_activate, def.get_staticdata
				def.on_activate = function(self, staticdata, ...)
					if activate then activate(self, staticdata, ...) end
					local data = core.deserialize(staticdata or "")
					local d = type(data) == "table" and data._redalert_dir
					if d then self._redalert_dir = vector.new(d.x, d.y, d.z) end
				end
				def.get_staticdata = function(self)
					local old = save and save(self)
					local data = old and core.deserialize(old) or {}
					local d = self._redalert_dir
					data._redalert_dir = d and { x = d.x, y = d.y, z = d.z } or nil
					return core.serialize(data)
				end
			end
		end
		-- the screwdriver usually hits the held cart, not the rail under it
		if rawget(_G, "screwdriver") then
			local handler = screwdriver.handler
			function screwdriver.handler(itemstack, user, pointed_thing, mode, uses)
				if pointed_thing.type == "object" and user then
					for h, s in pairs(state) do
						if s.cart == pointed_thing.ref then
							local pos, name = core.get_position_from_hash(h), user:get_player_name()
							if core.is_protected(pos, name) then
								core.record_protection_violation(pos, name)
							elseif turn(pos, s.cart, user) and not core.is_creative_enabled(name) then
								itemstack:add_wear_by_uses(mcl_util.calculate_durability(itemstack))
							end
							return itemstack
						end
					end
				end
				return handler(itemstack, user, pointed_thing, mode, uses)
			end
		end
	end)
	core.register_craft({ output = "redalert:charge_rail", recipe = { { "redalert:wire" }, { "mcl_minecarts:rail" }, { "mcl_core:gold_ingot" } } })
	core.register_craft({ output = "redalert:station_rail", recipe = { { "redalert:wire" }, { "mcl_minecarts:rail" }, { "mcl_redstone:redstone" } } })
end
