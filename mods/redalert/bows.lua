-- Power Bow and Power Crossbow: one of each per cart battery. No arrows: they shoot a red energy bolt that flies and hits like a
-- full-grown arrow (the bolt is a copy of Mineclonia's arrow that vanishes where it lands). Drawing and loading take as long as with
-- the normal ones; better metal adds damage and charge. Same gear table, battery and Power Station as the tools (powered.lua).
local S = core.get_translator("redalert")
local MARK = "^redalert_powered_mark.png"
local gear, bases = redalert.powered.gear, redalert.powered.bases

local BOLT = "redalert:bolt"
local SPEED, GRAVITY = 60, 9.81 -- a fully drawn arrow's
local DRAW_HALF, DRAW_FULL = mcl_bows.BOW_CHARGE_TIME_HALF, mcl_bows.BOW_CHARGE_TIME_FULL
local LOAD_HALF, LOAD_FULL = mcl_bows.CROSSBOW_CHARGE_TIME_HALF, mcl_bows.CROSSBOW_CHARGE_TIME_FULL
local COST = { bow = 2, crossbow = 3 }

-- bonus: damage added to a normal arrow's (7-11 at full draw)
local TIERS = {
	{ id = "copper", metal = "mcl_copper:copper_ingot", bonus = -1, tint = "#c4663a", bow = S("Copper Power Bow"), crossbow = S("Copper Power Crossbow") },
	{ id = "iron", metal = "mcl_core:iron_ingot", bonus = 0, tint = "#d8d8d8", bow = S("Iron Power Bow"), crossbow = S("Iron Power Crossbow") },
	{ id = "gold", metal = "mcl_core:gold_ingot", bonus = 1, tint = "#f2c230", bow = S("Golden Power Bow"), crossbow = S("Golden Power Crossbow") },
	{ id = "diamond", metal = "mcl_core:diamond", bonus = 2, tint = "#45dcd2", bow = S("Diamond Power Bow"), crossbow = S("Diamond Power Crossbow") },
	{ id = "netherite", metal = "mcl_nether:netherite_ingot", bonus = 3, tint = "#453a42", bow = S("Netherite Power Bow"), crossbow = S("Netherite Power Crossbow") },
}
-- the normal crafting shapes with the metal where the sticks are
local function shape(kind, m)
	local s = "mcl_mobitems:string"
	if kind == "bow" then return { { "", m, s }, { m, "", s }, { "", m, s } } end
	return { { m, "mcl_core:iron_ingot", m }, { s, "mcl_bows:arrow", s }, { "", m, "" } }
end

---------------------------------------------------------------- the bolt
local arrow = core.registered_entities["mcl_bows:arrow_entity"]
local bolt = table.copy(arrow)
bolt.initial_properties = table.merge(arrow.initial_properties, {
	visual = "cube", visual_size = { x = 0.55, y = 0.07, z = 0.07 }, glow = 14, static_save = false,
	textures = { "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png" },
})
bolt.initial_properties.mesh = nil
function bolt:calculate_damage(v) return math.max(1, arrow.calculate_damage(self, v) + (self._ra_bonus or 0)) end
function bolt:do_particle()
	if self._particle_id then return end
	self._particle_id = core.add_particlespawner({
		amount = 60, time = 2, attached = self.object, pos = vector.zero(), vel = vector.zero(), exptime = 0.2, size = 1,
		texture = "redalert_bolt.png", glow = 14,
	})
end
-- no sticking: gone one step after it lands in a block or a player (the arrow code still needs the object during the hit)
function bolt:step_on_stuck() self:remove() end
function bolt:on_step(dtime, moveresult)
	if self._in_player then return self:remove() end
	return arrow.on_step(self, dtime, moveresult)
end
core.register_entity(BOLT, bolt)

local function shoot(player, g, ratio, critical)
	local pos = mcl_util.target_eye_pos(player)
	pos.y = pos.y - 0.1
	local dir = player:get_look_dir()
	local obj = core.add_entity(pos, BOLT)
	if not obj then return false end
	obj:set_velocity(vector.multiply(dir, ratio * SPEED))
	obj:set_acceleration(vector.new(0, -GRAVITY, 0))
	obj:set_yaw(core.dir_to_yaw(dir) - math.pi / 2)
	local e = obj:get_luaentity()
	e._shooter, e._startpos, e._damage, e._is_critical, e._ra_bonus, e._collectable = player, pos, 2, critical, g.bonus, false
	e:do_particle()
	core.sound_play("mcl_bows_bow_shoot", { pos = pos, max_hear_distance = 16 }, true)
	return obj
end

-- fires the wielded power weapon and takes its cost
local function fire(player, stack, g, ratio, critical)
	if not shoot(player, g, ratio, critical) then return end
	local free = core.is_creative_enabled(player:get_player_name())
	redalert.gear_set(stack, redalert.gear_charge(stack) - (free and 0 or COST[g.type]))
	stack:get_meta():set_string("active", "")
	player:set_wielded_item(stack, true)
end

---------------------------------------------------------------- drawing and loading
local drawing = {} -- player name -> { g, index, start }
local stage = {}   -- item name of a half drawn weapon -> its level

local function stop(player)
	local name = player:get_player_name()
	drawing[name] = nil
	playerphysics.remove_physics_factor(player, "speed", "redalert:draw")
	playerphysics.remove_physics_factor(player, "fov", "redalert:draw")
end
-- puts every half drawn weapon back (a loaded crossbow stays loaded)
local function relax(player)
	stop(player)
	local inv = player:get_inventory()
	for i, stack in ipairs(inv:get_list("main") or {}) do
		if stage[stack:get_name()] then
			stack:get_meta():set_string("active", "")
			inv:set_stack("main", i, redalert.gear_set(stack, redalert.gear_charge(stack)))
		end
	end
end

controls.register_on_hold(function(player, key)
	if key ~= "RMB" and key ~= "zoom" then return end
	local name = player:get_player_name()
	local stack = player:get_wielded_item()
	local d = drawing[name]
	if not d then
		local g = gear[stack:get_name()]
		if not g or not g.draw or stack:get_name() ~= g.full or not (stack:get_meta():get("active") or key == "zoom") then return end
		drawing[name] = { g = g, index = player:get_wield_index(), start = core.get_us_time() }
		stack:set_name(g.full .. "_0")
		player:set_wielded_item(stack, true)
		playerphysics.add_physics_factor(player, "speed", "redalert:draw", 0.3)
		if g.type == "bow" then playerphysics.add_physics_factor(player, "fov", "redalert:draw", 0.8) end
		return
	end
	local level = stage[stack:get_name()]
	if not level or player:get_wield_index() ~= d.index then return relax(player) end
	local t = (core.get_us_time() - d.start) / 1e6
	local half, full = DRAW_HALF, DRAW_FULL
	if d.g.type == "crossbow" then half, full = LOAD_HALF, LOAD_FULL end
	local now = t >= full and 2 or t >= half and 1 or 0
	if now > level then stack:set_name(d.g.full .. "_" .. now); player:set_wielded_item(stack, true) end
end)

controls.register_on_release(function(player, key)
	if key ~= "RMB" and key ~= "zoom" then return end
	local d = drawing[player:get_player_name()]
	if not d then return end
	local stack = player:get_wielded_item()
	if not stage[stack:get_name()] or player:get_wield_index() ~= d.index then return relax(player) end
	local t = (core.get_us_time() - d.start) / 1e6
	stop(player)
	if d.g.type == "bow" then
		fire(player, stack, d.g, math.min(t / DRAW_FULL, 1), t >= DRAW_FULL)
	else
		stack:get_meta():set_string("active", "")
		if t >= LOAD_FULL then
			stack:set_name(d.g.full .. "_loaded")
			core.sound_play("mcl_bows_crossbow_load", { object = player, gain = 0.3, max_hear_distance = 16 }, true)
		else
			stack:set_name(d.g.full)
		end
		player:set_wielded_item(stack, true)
	end
end)

controls.register_on_press(function(player, key)
	if key ~= "LMB" then return end
	local stack = player:get_wielded_item()
	local g = gear[stack:get_name()]
	if g and stack:get_name() == g.full .. "_loaded" then fire(player, stack, g, 1, true) end
end)

mcl_player.register_globalstep(function(player)
	local d = drawing[player:get_player_name()]
	if d and (player:get_wield_index() ~= d.index or not stage[player:get_wielded_item():get_name()]) then relax(player) end
end)
core.register_on_joinplayer(relax)
core.register_on_leaveplayer(relax)
core.register_on_dieplayer(relax)

---------------------------------------------------------------- the items
local function use(stack, user, pointed)
	local used = mcl_util.call_on_rightclick(stack, user, pointed)
	if used then return used end
	stack:get_meta():set_string("active", "true")
	return stack
end

-- an empty or loaded weapon: right click only works the thing pointed at
local function open_only(stack, user, pointed) return mcl_util.call_on_rightclick(stack, user, pointed) or nil end

local KINDS = {
	bow = { image = "mcl_bows_bow" },
	crossbow = { image = "mcl_bows_crossbow", loaded = "mcl_bows_crossbow_3" },
}

for _, tier in ipairs(TIERS) do
	for kind, k in pairs(KINDS) do
		local full = "redalert:power_" .. kind .. "_" .. tier.id
		local cap = redalert.cell_capacity("redalert:cell_" .. tier.id)
		local base = "redalert:shape_" .. kind .. "_" .. tier.id -- not an item: the key of the station shape
		local g = { full = full, empty = full .. "_empty", cap = cap, tier = tier.id, type = kind, title = tier[kind],
			bonus = tier.bonus, shape = shape(kind, tier.metal), own = true, draw = true }
		gear[g.full], gear[g.empty], bases[base] = g, g, g
		local function image(file) return file .. ".png^[colorize:" .. tier.tint .. ":110" .. MARK end
		local help = kind == "bow"
			and S("A bow with a built-in battery that shoots red energy bolts instead of arrows. Hold the right mouse button to draw, release to shoot. Each shot costs 2 power. It never wears out and cannot be enchanted; empty, recharge it in a Power Station. Holds @1 power.", cap)
			or S("A crossbow with a built-in battery that shoots red energy bolts instead of arrows. Hold the right mouse button until it is drawn and release to load, then press the left mouse button to shoot. Each shot costs 3 power. It never wears out and cannot be enchanted; empty, recharge it in a Power Station. Holds @1 power.", cap)
		local function register(item, def)
			core.register_tool(item, table.merge({
				description = g.title, stack_max = 1, wield_scale = mcl_vars.tool_wield_scale, _doc_items_longdesc = help,
				on_use = function() end, -- left click neither digs nor hits
				touch_interaction = "short_dig_long_place", _doc_items_create_entry = false,
			}, def))
		end
		-- the group "bow" / "crossbow" (as the stock ones: crossbow 1 idle, 2+level while loading, 5 loaded) makes mcl_player pose the arms
		-- for drawing; without it a held right mouse button looked like digging and the arms swung for ever
		local groups = { weapon = 2, weapon_ranged = 1, disable_repair = 1, offhand_item = 1, [kind] = 1 }
		local hidden = table.merge(groups, { not_in_creative_inventory = 1, not_in_craft_guide = 1 })
		register(g.full, { _tt_help = S("Shoots energy bolts (@1 power), never breaks", cap), inventory_image = image(k.image),
			groups = groups, range = 4, on_place = use, on_secondary_use = use, _doc_items_create_entry = true })
		register(g.empty, { _tt_help = S("Empty: recharge it in a Power Station"), inventory_image = image(k.image), groups = hidden,
			range = 4, on_place = open_only, on_secondary_use = open_only })
		for level = 0, 2 do
			stage[full .. "_" .. level] = level
			gear[full .. "_" .. level] = g
			register(full .. "_" .. level, { inventory_image = image(k.image .. "_" .. level), groups = table.merge(hidden, { [kind] = kind == "crossbow" and 2 + level or 1 }), range = 0,
				on_place = function(stack) return stack end,
				on_drop = function(stack, dropper, pos)
					stop(dropper)
					stack:get_meta():set_string("active", "")
					return core.item_drop(redalert.gear_set(stack, redalert.gear_charge(stack)), dropper, pos)
				end })
		end
		if k.loaded then
			gear[full .. "_loaded"] = g
			register(full .. "_loaded", { _tt_help = S("Loaded: left click to shoot"), inventory_image = image(k.loaded), groups = table.merge(hidden, { crossbow = 5 }), range = 4,
				on_place = open_only, on_secondary_use = open_only })
		end
	end
end

redalert.bows = { fire = fire, shoot = shoot, BOLT = BOLT } -- for tests
