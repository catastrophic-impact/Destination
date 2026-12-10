-- Red carts: our own cart types with a battery slot (a cart battery item, cartbattery.lua), tool slots and a motor. Without charge a cart
-- behaves like a standard cart and can be punched along. With charge the motor keeps a rolling cart at CRUISE speed (1 power per BLOCKS
-- blocks); a powered Station Rail charges the battery in the slot. The charge lives in the battery item.
-- A new cart type is one redalert.register_cart call; hoppers, stations and saving follow from the registry redalert.carts.
-- The entity names carry the mcl_minecarts: prefix because rails, stations and golden rails recognise carts by it.
local S = core.get_translator("redalert")
local RATE, BLOCKS, CRUISE = 20, 5, 3
redalert.CART_CHARGE_RATE = RATE

local function body(light) return "(mcl_minecarts_minecart.png^[colorizehsl:0:75:8)^redalert_cart_light_" .. light .. ".png" end
local function light_of(e) return (e._redalert_charge <= 0 and "off") or (e._redalert_charge <= (e._redalert_cap or 0) / 4 and "yellow") or "green" end

-- Carts look like carts. Bots (spec.robot) are the same carts shown as the hovering robot (own model and texture, no cart body or light).
local function textures(spec, light)
	local t = table.copy(spec.textures or {})
	if not spec.robot then t[#t + 1] = body(light) end
	return t
end

local function show_light(e)
	local light = light_of(e)
	if redalert.carts[e.name].robot then return end -- no charge light on a bot (and new properties would restart its float)
	if e._redalert_light ~= light then
		e._redalert_light = light
		e.object:set_properties({ textures = textures(redalert.carts[e.name], light) })
	end
end

local HOVER = -2.4 -- model units (10 = 1 node): the robot's feet hover just above the rail
local SWING = math.rad(-110) -- the arm, forward and up
function redalert.swing_arm(obj, down, up)
	local function turn(x, t) obj:set_bone_override("arm_right", { rotation = { vec = vector.new(x, 0, 0), interpolation = t, absolute = false } }) end
	turn(SWING, down or 0.12)
	core.after((down or 0.12) + 0.06, function() if obj:is_valid() then turn(0, up or 0.25) end end)
end

-- The robot (bone "body") faces the way it rides, or what it works on (spec.look_at(e) -> position) while riding
-- on. The cart object keeps its own rail yaw, so the bone holds the difference. Carts never turn.
local TAU = 2 * math.pi
local function face(e, spec)
	local v, pos = e.object:get_velocity(), e.object:get_pos()
	if math.abs(v.x) + math.abs(v.z) > 0.1 then e._ra_face = vector.new(v.x, 0, v.z) end
	local at = spec.look_at and spec.look_at(e)
	local dir = at and vector.subtract(at, pos) or e._ra_face
	local yaw = e.object:get_yaw()
	local turn = dir and (yaw - core.dir_to_yaw(dir)) % TAU or 0
	local old = e._ra_turn
	if old and math.abs((turn - old + math.pi) % TAU - math.pi) < 0.05 then return end
	-- smooth, except when the cart itself just turned (a corner): then the bone must follow at once
	local smooth = old and yaw == e._ra_yaw and 0.2 or 0
	e._ra_turn, e._ra_yaw = turn, yaw
	e.object:set_bone_override("body", { position = { vec = vector.new(0, HOVER, 0), interpolation = 0, absolute = false },
		rotation = { vec = vector.new(0, turn, 0), interpolation = smooth, absolute = false } })
end

-- The float is the model's own animation, started once and played smoothly by each player's game; at work the arm swings slowly.
local function animate(e, spec, dtime)
	if not e._ra_floating then
		e._ra_floating = true
		e.object:set_animation({ x = 0, y = 60 }, 20, 0, true)
	end
	if not (spec.swings and spec.look_at(e)) then return end
	e._ra_swing = (e._ra_swing or 0) - dtime
	if e._ra_swing <= 0 then
		e._ra_swing = 1
		redalert.swing_arm(e.object, 0.35, 0.45)
	end
end

-- The stock cart step sets the animation as it rides (the tilt frames of the cart model), which would stop the float. While that step
-- runs for a bot, its object ignores set_animation; every other call goes to the real object.
local function without_animation(step, self, dtime)
	local real = self.object
	self.object = setmetatable({}, { __index = function(_, k)
		if k == "set_animation" then return function() end end
		return function(_, ...) return real[k](real, ...) end
	end })
	local ok, err = pcall(step, self, dtime)
	self.object = real
	if not ok then error(err, 0) end
end

---------------------------------------------------------------- slots (battery + tools): own detached inventory per cart
-- lists: "battery" (1) and one per spec.tools entry { list, group, label, start }. Hoppers only see the storage list of mcl_entity_invs.
local owners = {} -- detached inventory name -> entity
local function xid(e) return "redalert_slots_" .. e._inv_id end
local function slot_inv(e) return e._inv_id and core.get_inventory({ type = "detached", name = xid(e) }) end

local function slot_ok(spec, list, stack)
	if list == "battery" then return redalert.cell_capacity(stack:get_name()) ~= nil end
	for _, t in ipairs(spec.tools or {}) do
		if t.list == list then
			-- bots take only the game's own tools
			if spec.robot and not t.item and not stack:get_name():find("^mcl_") then return false end
			if t.item then return stack:get_name() == t.item end
			return core.get_item_group(stack:get_name(), t.group) > 0
		end
	end
	return false
end

local function slots_table(inv, spec)
	local t = { battery = inv:get_stack("battery", 1):to_string() }
	for _, tool in ipairs(spec.tools or {}) do
		if (tool.size or 1) == 1 then t[tool.list] = inv:get_stack(tool.list, 1):to_string()
		else
			local a = {}
			for i = 1, tool.size do a[i] = inv:get_stack(tool.list, i):to_string() end
			t[tool.list] = a
		end
	end
	return t
end

-- the battery slot decides capacity and charge; call after anything changed it
function redalert.cart_slots_changed(e)
	local inv = slot_inv(e)
	local st = inv and inv:get_stack("battery", 1)
	local cap = st and redalert.cell_capacity(st:get_name()) or 0
	e._redalert_cap = cap
	e._redalert_charge = cap > 0 and redalert.cell_charge(st) or 0
	show_light(e)
end

local function near(e, player)
	local p = e.object:get_pos()
	local spec = redalert.carts[e.name]
	if spec and spec.may and player and not spec.may(e, player) then return false end -- e.g. only the owner of a sentry cart
	return p and player and vector.distance(p, player:get_pos()) <= 6
end
local function owner_of(inv) return owners[inv:get_location().name] end
local slot_callbacks = {
	allow_put = function(inv, list, _, stack, player)
		local e = owner_of(inv)
		return (e and near(e, player) and slot_ok(redalert.carts[e.name], list, stack)) and stack:get_count() or 0
	end,
	allow_take = function(inv, _, _, stack, player)
		local e = owner_of(inv)
		return (e and near(e, player)) and stack:get_count() or 0
	end,
	allow_move = function(inv, from_list, from_index, to_list, _, count, player)
		local e = owner_of(inv)
		return (e and near(e, player) and slot_ok(redalert.carts[e.name], to_list, inv:get_stack(from_list, from_index))) and count or 0
	end,
	on_put = function(inv) local e = owner_of(inv); if e then redalert.cart_slots_changed(e) end end,
	on_take = function(inv) local e = owner_of(inv); if e then redalert.cart_slots_changed(e) end end,
	on_move = function(inv) local e = owner_of(inv); if e then redalert.cart_slots_changed(e) end end,
}

-- the slot inventory of a cart (created on first use from what the cart saved; a new cart starts with spec.tools[].start)
local function slots_inv(e)
	local inv = slot_inv(e)
	if inv or not e._inv_id then return inv end
	local spec = redalert.carts[e.name]
	inv = core.create_detached_inventory(xid(e), slot_callbacks)
	inv:set_size("battery", 1)
	local saved = e._redalert_slots
	if not saved then
		saved = {}
		for _, t in ipairs(spec.tools or {}) do saved[t.list] = t.start end
	end
	for _, t in ipairs(spec.tools or {}) do inv:set_size(t.list, t.size or 1) end
	for list, v in pairs(saved) do
		if type(v) == "table" then for i, str in ipairs(v) do if i <= inv:get_size(list) then inv:set_stack(list, i, ItemStack(str)) end end
		elseif inv:get_size(list) > 0 then inv:set_stack(list, 1, ItemStack(v)) end
	end
	e._redalert_slots = nil
	owners[xid(e)] = e
	redalert.cart_slots_changed(e)
	return inv
end

-- the tool in a tool slot (nil when empty): what the cart works with
redalert.cart_slots_name, redalert.cart_slots_inv = xid, slots_inv
function redalert.cart_tool(e, list)
	local inv = slot_inv(e)
	local st = inv and inv:get_stack(list, 1)
	if st and not st:is_empty() then return st end
end

function redalert.cart_set_charge(e, charge)
	local cap = e._redalert_cap or 0
	e._redalert_charge = math.max(0, math.min(cap, charge))
	local inv = cap > 0 and slot_inv(e)
	if inv then
		local st = inv:get_stack("battery", 1)
		if redalert.cell_capacity(st:get_name()) then inv:set_stack("battery", 1, redalert.cell_set(st, e._redalert_charge)) end
	end
	show_light(e)
end
-- puts a cart battery of that tier into the slot (tests, commands); charge defaults to full
function redalert.cart_give_battery(e, tier, charge)
	local inv = slots_inv(e)
	local stack = ItemStack("redalert:cell_" .. tier)
	redalert.cell_set(stack, charge or redalert.cell_capacity(stack:get_name()))
	inv:set_stack("battery", 1, stack)
	redalert.cart_slots_changed(e)
end
function redalert.cart_give_tool(e, list, item)
	slots_inv(e):set_stack(list, 1, ItemStack(item))
end
function redalert.cart_missing(e) return (e._redalert_cap or 0) - (e._redalert_charge or 0) end

core.register_on_player_receive_fields(function(player, formname, fields)
	if type(formname) ~= "string" or formname:sub(1, 11) ~= "entity_inv_" then return end
	local e = mcl_entity_invs.get_entity_by_invname(formname)
	local spec = e and redalert.carts[e.name]
	if not (spec and spec.checks and near(e, player)) then return end
	e._redalert_opts = e._redalert_opts or {}
	for _, c in ipairs(spec.checks) do
		if fields[c.key] ~= nil then e._redalert_opts[c.key] = fields[c.key] == "true" end
	end
end)

-- the cart as an item: battery and tools go with it (item meta "slots"); a plain crafted item has none and starts with its wooden tools
local function item_with_slots(spec, e)
	local stack = ItemStack(spec.item)
	local inv = slots_inv(e)
	if inv then
		local m = stack:get_meta()
		m:set_string("slots", core.serialize(slots_table(inv, spec)))
		m:set_string("opts", core.serialize(e._redalert_opts or {}))
		if (e._redalert_cap or 0) > 0 then
			m:set_string("description", spec.description .. "\n" .. core.colorize("#bbb", S("Charge: @1 / @2", e._redalert_charge, e._redalert_cap)))
		end
	end
	e._redalert_taken = true -- its contents go with the item, none drop
	return stack
end

local function show_form(e, player)
	local spec = redalert.carts[e.name]
	local inv = slots_inv(e)
	mcl_entity_invs.load_inv(e, e._inv_size)
	if not inv then return end
	local F, bg = core.formspec_escape, mcl_formspec.get_itemslot_bg
	local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(core.colorize("#313131", text)) .. "]" end
	local id, x = e._inv_id, xid(e)
	local fs = "size[9,10.3]" .. label(0, 0, spec.description) .. label(0, 0.5, S("Battery"))
		.. "list[detached:" .. x .. ";battery;0,0.9;1,1;]" .. bg(0, 0.9, 1, 1)
	local at = 2
	for _, t in ipairs(spec.tools or {}) do
		local n = t.size or 1
		fs = fs .. label(at, 0.5, t.label) .. "list[detached:" .. x .. ";" .. t.list .. ";" .. at .. ",0.9;" .. n .. ",1;]" .. bg(at, 0.9, n, 1)
		at = at + n * 1.25 + 0.25
	end
	for _, c in ipairs(spec.checks or {}) do -- on/off options of the cart (e.g. tilling)
		local where = at < 8 and (at .. ",0.9") or "2.5,2.05" -- a full slot row: the box goes beside the Storage label
		fs = fs .. "checkbox[" .. where .. ";" .. c.key .. ";" .. F(c.label) .. ";" .. tostring((e._redalert_opts or {})[c.key] == true) .. "]"
		at = at + 2.5
	end
	fs = fs .. label(0, 2.2, S("Storage")) .. "list[detached:" .. id .. ";main;0,2.6;9,3;]" .. bg(0, 2.6, 9, 3)
		.. label(0, 5.8, S("Inventory"))
		.. "list[current_player;main;0,6.2;9,3;9]" .. bg(0, 6.2, 9, 3)
		.. "list[current_player;main;0,9.34;9,1;]" .. bg(0, 9.34, 9, 1)
		.. "listring[detached:" .. id .. ";main]listring[current_player;main]"
	e._inv_open = true
	core.show_formspec(player:get_player_name(), id, fs)
end

-- sneak + punch: the cart goes back to the player with its charge; what it carries drops (mcl_entity_invs)
function redalert.cart_pick_up(e, player)
	local spec = redalert.carts[e.name]
	local stack = item_with_slots(spec, e)
	if core.is_creative_enabled(player:get_player_name()) then
		local inv = player:get_inventory()
		if not inv:contains_item("main", stack, true) then inv:add_item("main", stack) end
	else
		core.add_item(e.object:get_pos(), stack)
	end
	e.object:remove()
end

-- Tool carts do no work until they have stopped at a powered Station Rail; from then on they count the blocks driven since the last one.
function redalert.cart_at_station(e) e._redalert_found, e._redalert_trip, e._redalert_home, e._redalert_laid = true, 0, nil, nil end
-- charge to hold back for the way to that station
function redalert.cart_reserve(e) return math.ceil((e._redalert_trip or 0) / 5) + 1 end

local function motor(e, dtime)
	if e._redalert_charge <= 0 then return end
	local v = e.object:get_velocity()
	local speed = math.sqrt(v.x * v.x + v.z * v.z)
	if speed <= 0.3 then return end
	if core.get_node(vector.round(e.object:get_pos())).name == "mcl_minecarts:golden_rail" then return end -- an unpowered golden rail still brakes
	if speed < CRUISE - 0.5 and not e._punched then
		mcl_minecarts:set_velocity(e, vector.new(v.x / speed, 0, v.z / speed), CRUISE - speed)
	end
	e._redalert_way = (e._redalert_way or 0) + speed * dtime
	e._redalert_trip = (e._redalert_trip or 0) + speed * dtime -- blocks since the last Station Rail (see cart_reserve)
	if e._redalert_way >= BLOCKS then
		e._redalert_way = e._redalert_way - BLOCKS
		redalert.cart_set_charge(e, e._redalert_charge - 1)
	end
end

-- Red carts drive past cactus; only running head-on into one (track that ends at it) breaks them. Mineclonia's cart step breaks a cart
-- with cactus on any of its four sides, so while that step runs next to one, cactus reads as air.
local AROUND = { vector.new(1, 0, 0), vector.new(0, 0, 1), vector.new(-1, 0, 0), vector.new(0, 0, -1) }
local function is_cactus(pos) return core.get_node(pos).name == "mcl_core:cactus" end
local function touches_cactus(pos)
	for _, d in ipairs(AROUND) do if is_cactus(vector.add(pos, vector.multiply(d, 0.6))) then return true end end
	return false
end
local function runs_into_cactus(self, pos)
	local v = self.object:get_velocity()
	if math.abs(v.x) + math.abs(v.z) < 0.1 then return false end
	local d = math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1)
	if not is_cactus(vector.add(pos, vector.multiply(d, 0.6))) then return false end
	local cell = vector.round(pos)
	for _, side in ipairs({ vector.new(d.z, 0, d.x), vector.new(-d.z, 0, -d.x) }) do -- a bend: the cart turns away
		for dy = -1, 1 do
			if core.get_item_group(core.get_node(vector.offset(cell, side.x, dy, side.z)).name, "rail") > 0 then return false end
		end
	end
	return true
end
local function step_past_cactus(step, self, dtime)
	local get_node = core.get_node
	core.get_node = function(p)
		local node = get_node(p)
		if node.name == "mcl_core:cactus" then return { name = "air", param1 = node.param1, param2 = 0 } end
		return node
	end
	local ok, err = pcall(step, self, dtime)
	core.get_node = get_node
	if not ok then error(err, 0) end
end
-- ordinary Mineclonia carts drive past cactus too (red carts copied the plain cart before this and handle it in their own step)
core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_entities) do
		local step = def.on_step
		if step and name:find("^mcl_minecarts:") and not name:find("^mcl_minecarts:redalert_") then
			def.on_step = function(self, dtime)
				local pos = self.object:get_pos()
				if pos and touches_cactus(pos) and not runs_into_cactus(self, pos) then return step_past_cactus(step, self, dtime) end
				return step(self, dtime)
			end
		end
	end
end)

-- place the cart item on a rail (Mineclonia's place function only knows its own items)
local function place(spec, itemstack, placer, pointed_thing)
	if pointed_thing.type ~= "node" then return end
	local pos = (mcl_minecarts:is_rail(pointed_thing.under) and pointed_thing.under) or (mcl_minecarts:is_rail(pointed_thing.above) and pointed_thing.above)
	if not pos then return end
	local name = placer and placer:is_player() and placer:get_player_name() or ""
	if core.is_protected(pos, name) then core.record_protection_violation(pos, name); return end
	local node = core.get_node(pos).name
	local obj = core.add_entity(pos, spec.entity)
	local e = obj and obj:get_luaentity()
	if not e then return end
	e._railtype = core.get_item_group(node, "connect_to_raillike")
	local saved = itemstack:get_meta():get_string("slots")
	e._redalert_slots = saved ~= "" and core.deserialize(saved) or nil -- none: a freshly crafted cart starts with its wooden tools
	local opts = itemstack:get_meta():get_string("opts")
	e._redalert_opts = opts ~= "" and core.deserialize(opts) or {}
	slots_inv(e)
	if spec.on_placed then spec.on_placed(e, placer) end
	if node == "redalert:station_rail" and name ~= "" then e._redalert_dir = redalert.station_faced(pos, placer:get_look_horizontal()) end
	obj:set_yaw(core.dir_to_yaw(mcl_minecarts:get_rail_direction(pos, vector.new(1, 0, 0), nil, nil, e._railtype)))
	if node == "mcl_minecarts:detector_rail" then mcl_redstone.swap_node(pos, { name = "mcl_minecarts:detector_rail_on", param2 = core.get_node(pos).param2 }) end
	if node == "mcl_minecarts:golden_rail_on" then
		local dir = mcl_minecarts:get_start_direction(pos)
		if dir then mcl_minecarts:set_velocity(e, dir) end
	end
	if not core.is_creative_enabled(name) then itemstack:take_item() end
	return itemstack
end

-- spec: id, description, tt_help, longdesc, mesh_of (stock cart whose model is used), textures (before the cart body), slots, recipe,
-- work(entity, dtime) -> true while busy (motor off), keep = { group, count } items hoppers leave in the cart
function redalert.register_cart(spec)
	spec.item = spec.item or "redalert:" .. spec.id .. "_cart"
	spec.entity = "mcl_minecarts:redalert_" .. spec.id .. "_minecart"
	local base = core.registered_entities["mcl_minecarts:minecart"]
	local def = table.copy(base)
	def.name = nil
	def.description = spec.description
	def.initial_properties.mesh = spec.robot and "redalert_bot.b3d" or core.registered_entities[spec.mesh_of or "mcl_minecarts:minecart"].initial_properties.mesh
	if spec.robot then def.initial_properties.selectionbox = { -0.4, -0.45, -0.4, 0.4, 1.45, 0.4 } end
	if spec.visual_size then def.initial_properties.visual_size = spec.visual_size end
	def.initial_properties.textures = textures(spec, "off")
	def.on_rightclick = nil -- nobody sits in it; right-click opens the storage
	def._redalert_charge = 0
	def._identifiable_id = spec.item
	def._identifiable_lines = function(self)
		local used, size = 0, self._inv_size or spec.slots
		for _, it in pairs(self._items or {}) do if it ~= "" then used = used + 1 end end
		local lines = { { text = S("Charge: @1 / @2", self._redalert_charge, self._redalert_cap or 0) }, { text = S("Storage: @1 of @2 slots used", used, size) } }
		if self._redalert_job then lines[#lines + 1] = { text = S("Working") } end
		return lines
	end
	def.on_step = function(self, dtime)
		local pos = self.object:get_pos()
		if not pos then return end
		if runs_into_cactus(self, pos) then -- the copied step would drop a plain minecart
			core.add_item(pos, item_with_slots(spec, self)); self.object:remove(); return
		end
		if not self._redalert_ready then self._redalert_ready = true; slots_inv(self) end
		local step = base.on_step
		if spec.robot then step = function(e, dt) return without_animation(base.on_step, e, dt) end end
		if touches_cactus(pos) then step_past_cactus(step, self, dtime) else step(self, dtime) end
		if not self.object:get_pos() then return end
		if not (spec.work and spec.work(self, dtime)) then
			if not redalert.traffic(self, dtime) then motor(self, dtime) end
		end
		show_light(self)
		if spec.robot then
			face(self, spec)
			animate(self, spec, dtime)
		end
	end
	local old_deactivate = def.on_deactivate
	def.on_deactivate = function(self, removal)
		local inv = slot_inv(self)
		if inv then
			if removal and not self._redalert_taken then
				local pos = self.object:get_pos()
				for _, v in pairs(slots_table(inv, spec)) do
					for _, stack in ipairs(type(v) == "table" and v or { v }) do if pos and stack ~= "" then core.add_item(pos, stack) end end
				end
			end
			core.remove_detached_inventory(xid(self)); owners[xid(self)] = nil
		end
		if old_deactivate then return old_deactivate(self, removal) end
	end
	def.on_punch = function(self, puncher, ...)
		if puncher and puncher:is_player() and puncher:get_player_control().sneak then
			if spec.may and not spec.may(self, puncher) then return end
			redalert.cart_pick_up(self, puncher); return
		end
		if spec.interrupt then spec.interrupt(self) end
		self._redalert_job = nil
		return base.on_punch(self, puncher, ...)
	end
	local activate, save = base.on_activate, base.get_staticdata
	def.on_activate = function(self, staticdata, ...)
		activate(self, staticdata, ...)
		local data = core.deserialize(staticdata or "")
		self._redalert_charge, self._redalert_cap = 0, 0
		self._redalert_slots = type(data) == "table" and data._redalert_slots or nil
		self._redalert_opts = type(data) == "table" and data._redalert_opts or {}
		self._redalert_trip = type(data) == "table" and data._redalert_trip or 0
		self._redalert_home = type(data) == "table" and data._redalert_home or nil
		self._redalert_found = type(data) == "table" and data._redalert_found or nil
		self._redalert_laid = type(data) == "table" and data._redalert_laid or nil
		local d = type(data) == "table" and data._redalert_working
		if d then self._redalert_job = { dir = vector.new(d.x, d.y, d.z), tree = data._redalert_tree, time = 0 } end -- was working: go on
		if spec.on_load then spec.on_load(self) end
	end
	def.get_staticdata = function(self)
		local data = core.deserialize(save(self)) or {}
		local inv = slot_inv(self)
		data._redalert_opts = self._redalert_opts
		data._redalert_trip, data._redalert_home, data._redalert_found = self._redalert_trip, self._redalert_home, self._redalert_found
		data._redalert_laid = self._redalert_laid
		data._redalert_slots = inv and slots_table(inv, spec) or self._redalert_slots
		local d = self._redalert_job and self._redalert_job.dir
		data._redalert_working = d and { x = d.x, y = d.y, z = d.z } or nil
		data._redalert_tree = d and self._redalert_job.tree or nil
		return core.serialize(data)
	end
	redalert.carts[spec.entity] = spec
	core.register_entity(":" .. spec.entity, def)
	mcl_entity_invs.register_inv(spec.entity, spec.description, spec.slots, false, true)
	core.registered_entities[spec.entity].on_rightclick = function(self, clicker)
		if spec.window then spec.window(self, clicker) else show_form(self, clicker) end
	end
	core.register_craftitem(spec.item, {
		description = spec.description,
		_tt_help = spec.tt_help,
		_doc_items_longdesc = spec.longdesc,
		inventory_image = spec.image or ("redalert_cart_" .. spec.id .. "_item.png"),
		stack_max = 1,
		groups = { minecart = 1, transport = 1 },
		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then return end
			local rc = mcl_util.call_on_rightclick(itemstack, placer, pointed_thing)
			if rc then return rc end
			return place(spec, itemstack, placer, pointed_thing)
		end,
		_on_dispense = function(stack, _, droppos, dropnode)
			local placed = core.get_item_group(dropnode.name, "rail") ~= 0
				and place(spec, stack, nil, { type = "node", under = droppos, above = vector.offset(droppos, 0, 1, 0) })
			if not placed then core.add_item(droppos, stack) end
		end,
	})
	if spec.recipe then core.register_craft({ type = "shapeless", output = spec.item, recipe = spec.recipe }) end
end

-- The bot of a cart: the same job and rules as the robot. Built at the Bot Station (no crafting recipe) and comes without tools.
-- own: the fields that differ (id, item, description, tt_help, longdesc, image, look_at, swings)
function redalert.register_bot(cart, own)
	local spec = table.copy(cart)
	spec.item, spec.entity, spec.recipe, spec.mesh_of, spec.textures = nil, nil, nil, nil, { "redalert_bot.png" }
	spec.robot = true
	for k, v in pairs(own) do spec[k] = v end
	for _, t in ipairs(spec.tools or {}) do t.start = nil end
	redalert.register_cart(spec)
	redalert.bot_list[#redalert.bot_list + 1] = spec -- the Bot Station builds these (bots/station.lua)
end
redalert.bot_list = {}

dofile(core.get_modpath("redalert") .. "/traffic.lua")
dofile(core.get_modpath("redalert") .. "/forester.lua")
dofile(core.get_modpath("redalert") .. "/chestcart.lua")
dofile(core.get_modpath("redalert") .. "/harvester.lua")
dofile(core.get_modpath("redalert") .. "/miner.lua")
