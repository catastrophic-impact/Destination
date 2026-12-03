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
		output = "redalert:wood_rail 8",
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
-- It is a network member (touch a power wire, battery or Power Hopper); without power it is an ordinary rail (carts pass),
-- and a cart it already holds waits until power returns.
-- Costs 1 power per second while it holds a cart.
local DWELL, HOPPER_IDLE, PUSH = 3, 1.5, 4
local state = {}   -- hash -> { cart = object, since, dir, leaving }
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

-- where to send the held cart: on the way it came; one that was set down standing, or rolled to the end of the line, goes away
-- from the block or activator. Without either it stays.
local function heading(pos, rolled)
	if rolled and track(pos, rolled) then return rolled end
	return away(pos)
end

local function station_tick(pos)
	local h, now = hash(pos), core.get_us_time() / 1e6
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
		if redalert.request(pos) and now - s.since >= DWELL and hoppers_idle(pos) then
			local dir, e = heading(pos, s.dir), s.cart:get_luaentity()
			if e and dir then
				mcl_minecarts:set_velocity(e, dir, PUSH)
				state[h] = { leaving = s.cart }
			end
		end
		return
	end
	if #carts == 0 or not redalert.request(pos) then return end
	for _, o in ipairs(carts) do
		local e = o:get_luaentity()
		local v = o:get_velocity()
		local dir
		if v and math.sqrt(v.x * v.x + v.z * v.z) > 0.3 then
			local l = math.sqrt(v.x * v.x + v.z * v.z)
			dir = vector.new(v.x / l, 0, v.z / l)
			if math.abs(dir.x) >= math.abs(dir.z) then dir = vector.new(dir.x > 0 and 1 or -1, 0, 0) else dir = vector.new(0, 0, dir.z > 0 and 1 or -1) end
		end
		e._velocity = vector.zero(); e._old_pos = nil
		o:set_velocity(vector.zero()); o:set_acceleration(vector.zero())
		local p = o:get_pos(); o:set_pos(vector.new(pos.x, p.y, pos.z))
		state[h] = { cart = o, since = now, dir = dir }
		return
	end
end

if base then
	local d = table.copy(base)
	d.name = nil
	d.description = S("Station Rail")
	d._tt_help = S("Powered stop: holds a cart until the Power Hoppers beside it are done, then sends it on")
	d._doc_items_longdesc = S("A powered rail that stops a minecart rolling onto it, waits at least three seconds and until every Power Hopper touching it has finished moving items, then pushes the cart on the way it came (a cart set down on it is pushed away from a block, lever, button or power part at one end of the rail; with neither it stays). It needs power: touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail. Costs 1 power per second while it holds a cart.")
	d._doc_items_usagehelp = nil
	d.tiles = { "redalert_woodrail.png^redalert_plug.png", "redalert_woodrail_curved.png", "redalert_woodrail_t_junction.png", "redalert_woodrail_crossing.png" }
	d.inventory_image = "redalert_woodrail.png^redalert_plug.png"
	d.wield_image = d.inventory_image
	d.sounds = mcl_sounds.node_sound_metal_defaults()
	d._redalert = "machine"
	d._redalert_priority = true
	d._redalert_wants = function(pos) local s = state[hash(pos)]; return s ~= nil and s.cart ~= nil end
	d._redalert_step = function(pos, powered, wants, show)
		show(S("Station Rail"), (not wants and S("Waiting for a cart")) or (powered and S("Holding a cart")) or S("Waiting for power"))
	end
	d.on_construct = function(pos) core.get_node_timer(pos):start(0.1) end
	d.on_timer = function(pos) station_tick(pos); core.get_node_timer(pos):start(0.1); return false end
	d.after_destruct = function(pos) local h = hash(pos); state[h] = nil end
	core.register_node("redalert:station_rail", d)
	core.register_lbm({ label = "Restart Station Rail timers", name = "redalert:station_rail_timers", nodenames = { "redalert:station_rail" }, run_at_every_load = true, action = function(pos) core.get_node_timer(pos):start(0.1) end })
	core.register_craft({ type = "shapeless", output = "redalert:station_rail", recipe = { "mcl_minecarts:rail", "redalert:wire", "mcl_redstone:redstone" } })
end
