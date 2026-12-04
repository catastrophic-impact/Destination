-- Red carts: our own cart types with a battery and a motor. An empty one behaves like a standard cart and can be punched along.
-- With charge the motor keeps a rolling cart at CRUISE speed (1 power per BLOCKS blocks); a powered Station Rail charges it.
-- A new cart type is one redalert.register_cart call; hoppers, stations and saving follow from the registry redalert.carts.
-- The entity names carry the mcl_minecarts: prefix because rails, stations and golden rails recognise carts by it.
local S = core.get_translator("redalert")
local BATTERY, RATE, BLOCKS, CRUISE = 200, 20, 5, 3
local LOW = BATTERY / 4
redalert.CART_BATTERY, redalert.CART_CHARGE_RATE = BATTERY, RATE

local function body(light) return "(mcl_minecarts_minecart.png^[colorizehsl:0:75:8)^redalert_cart_light_" .. light .. ".png" end
local function light_of(charge) return (charge <= 0 and "off") or (charge <= LOW and "yellow") or "green" end

local function textures(spec, light)
	local t = table.copy(spec.textures)
	t[#t + 1] = body(light)
	return t
end

local function show_light(e)
	local light = light_of(e._redalert_charge)
	if e._redalert_light ~= light then
		e._redalert_light = light
		e.object:set_properties({ textures = textures(redalert.carts[e.name], light) })
	end
end

function redalert.cart_set_charge(e, charge)
	e._redalert_charge = math.max(0, math.min(BATTERY, charge))
	show_light(e)
end
function redalert.cart_missing(e) return BATTERY - (e._redalert_charge or 0) end

local function item_with_charge(spec, charge)
	local stack = ItemStack(spec.item)
	if charge > 0 then
		local m = stack:get_meta()
		m:set_int("charge", charge)
		m:set_string("description", spec.description .. "\n" .. core.colorize("#bbb", S("Charge: @1 / @2", charge, BATTERY)))
	end
	return stack
end

-- sneak + punch: the cart goes back to the player with its charge; what it carries drops (mcl_entity_invs)
function redalert.cart_pick_up(e, player)
	local spec = redalert.carts[e.name]
	local stack = item_with_charge(spec, e._redalert_charge)
	if core.is_creative_enabled(player:get_player_name()) then
		local inv = player:get_inventory()
		if not inv:contains_item("main", stack, true) then inv:add_item("main", stack) end
	else
		core.add_item(e.object:get_pos(), stack)
	end
	e.object:remove()
end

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
	if e._redalert_way >= BLOCKS then
		e._redalert_way = e._redalert_way - BLOCKS
		redalert.cart_set_charge(e, e._redalert_charge - 1)
	end
end

local function touches_cactus(pos)
	for _, d in ipairs({ { 0.6, 0 }, { 0, 0.6 }, { -0.6, 0 }, { 0, -0.6 } }) do
		if core.get_node(vector.offset(pos, d[1], 0, d[2])).name == "mcl_core:cactus" then return true end
	end
	return false
end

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
	redalert.cart_set_charge(e, itemstack:get_meta():get_int("charge"))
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
	spec.item = "redalert:" .. spec.id .. "_cart"
	spec.entity = "mcl_minecarts:redalert_" .. spec.id .. "_minecart"
	local base = core.registered_entities["mcl_minecarts:minecart"]
	local def = table.copy(base)
	def.name = nil
	def.description = spec.description
	def.initial_properties.mesh = core.registered_entities[spec.mesh_of].initial_properties.mesh
	def.initial_properties.textures = textures(spec, "off")
	def.on_rightclick = nil -- nobody sits in it; right-click opens the storage
	def._redalert_charge = 0
	def._identifiable_id = spec.item
	def._identifiable_lines = function(self)
		local used, size = 0, self._inv_size or spec.slots
		for _, it in pairs(self._items or {}) do if it ~= "" then used = used + 1 end end
		local lines = { { text = S("Charge: @1 / @2", self._redalert_charge, BATTERY) }, { text = S("Storage: @1 of @2 slots used", used, size) } }
		if self._redalert_job then lines[#lines + 1] = { text = S("Working") } end
		return lines
	end
	def.on_step = function(self, dtime)
		local pos = self.object:get_pos()
		if not pos then return end
		if touches_cactus(pos) then -- the copied step would drop a plain minecart
			core.add_item(pos, item_with_charge(spec, self._redalert_charge)); self.object:remove(); return
		end
		base.on_step(self, dtime)
		if not self.object:get_pos() then return end
		if not (spec.work and spec.work(self, dtime)) then motor(self, dtime) end
		show_light(self)
	end
	def.on_punch = function(self, puncher, ...)
		if puncher and puncher:is_player() and puncher:get_player_control().sneak then redalert.cart_pick_up(self, puncher); return end
		if spec.interrupt then spec.interrupt(self) end
		self._redalert_job = nil
		return base.on_punch(self, puncher, ...)
	end
	local activate, save = base.on_activate, base.get_staticdata
	def.on_activate = function(self, staticdata, ...)
		activate(self, staticdata, ...)
		local data = core.deserialize(staticdata or "")
		self._redalert_charge = type(data) == "table" and data._redalert_charge or 0
		local d = type(data) == "table" and data._redalert_working
		if d then self._redalert_job = { dir = vector.new(d.x, d.y, d.z), tree = data._redalert_tree, time = 0 } end -- was working: go on
	end
	def.get_staticdata = function(self)
		local data = core.deserialize(save(self)) or {}
		data._redalert_charge = self._redalert_charge
		local d = self._redalert_job and self._redalert_job.dir
		data._redalert_working = d and { x = d.x, y = d.y, z = d.z } or nil
		data._redalert_tree = d and self._redalert_job.tree or nil
		return core.serialize(data)
	end
	redalert.carts[spec.entity] = spec
	core.register_entity(":" .. spec.entity, def)
	mcl_entity_invs.register_inv(spec.entity, spec.description, spec.slots, false, true)
	core.register_craftitem(spec.item, {
		description = spec.description,
		_tt_help = spec.tt_help,
		_doc_items_longdesc = spec.longdesc,
		inventory_image = "redalert_cart_" .. spec.id .. "_item.png",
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
	core.register_craft({ type = "shapeless", output = spec.item, recipe = spec.recipe })
end

dofile(core.get_modpath("redalert") .. "/forester.lua")
dofile(core.get_modpath("redalert") .. "/chestcart.lua")
