-- The sentry bot: a hovering robot that throws rocks at whatever is on its attack list and runs on a cart battery. This file: its
-- battery, items, looks and mob; what it does is in duty.lua. Everything it knows is in plain fields, so the mob saves them; the
-- battery, list and health also travel in the bot item.
local B = ...
local S = B.S
local mob_class = mcl_mobs.mob_class

---------------------------------------------------------------- the attack list
-- every monster the game has, the sometimes hostile ones (endermen, zombified piglins) too
function B.monsters()
	local list = {}
	for name, def in pairs(mcl_mobs.registered_mobs) do if def.type == "monster" then list[#list + 1] = name end end
	table.sort(list)
	return list
end
local function default_targets()
	local t = {}
	for _, name in ipairs(B.monsters()) do t[name] = true end
	return t
end

B.default_targets = default_targets

---------------------------------------------------------------- battery
-- the bot keeps its battery as an item string; the charge lives in that item
function B.battery(e)
	local st = ItemStack(e._ra_battery or "")
	if not redalert.cell_capacity(st:get_name()) then return nil end
	return st
end
function B.charge(e)
	local st = B.battery(e)
	if not st then return 0, 0 end
	return redalert.cell_charge(st), redalert.cell_capacity(st:get_name())
end
function B.set_battery(e, stack)
	e._ra_battery = stack and not stack:is_empty() and stack:to_string() or ""
	if B.slot_changed then B.slot_changed(e) end
end
function B.set_charge(e, charge)
	local st = B.battery(e)
	if st then B.set_battery(e, redalert.cell_set(st, charge)) end
end
function B.spend(e, n)
	local have = B.charge(e)
	B.set_charge(e, have - n)
end

---------------------------------------------------------------- the bot as an item
local KEPT = { "_ra_battery", "_ra_targets", "health" }

function B.pack(e, name)
	local data = {}
	for _, k in ipairs(KEPT) do data[k] = e[k] end
	if name == B.BROKEN then data.health = nil end
	local stack = ItemStack(name)
	local m = stack:get_meta()
	m:set_string("bot", core.serialize(data))
	local have, cap = B.charge(e)
	local text = core.registered_items[name].description
	if cap > 0 then text = text .. "\n" .. core.colorize("#bbb", S("Charge: @1 / @2", have, cap)) end
	m:set_string("description", text)
	return stack
end

-- puts a bot item down at pos for owner; it starts with no order
function B.deploy(stack, pos, owner)
	local data = core.deserialize(stack:get_meta():get_string("bot")) or {}
	data._ra_targets = data._ra_targets or default_targets()
	data._ra_battery = data._ra_battery or ""
	data.health = data.health or B.HEALTH
	data._ra_owner = owner
	return core.add_entity(vector.offset(vector.round(pos), 0, -0.49, 0), B.SENTRY, core.serialize(data))
end

local function place(stack, placer, pointed)
	if pointed.type ~= "node" or not placer or not placer:is_player() then return stack end
	local used = mcl_util.call_on_rightclick(stack, placer, pointed)
	if used then return used end
	local pos, name = pointed.above, placer:get_player_name()
	if core.is_protected(pos, name) then core.record_protection_violation(pos, name); return stack end
	for y = 0, 1 do
		local d = core.registered_nodes[core.get_node(vector.offset(pos, 0, y, 0)).name]
		if not d or d.walkable then return stack end
	end
	if not B.deploy(stack, pos, name) then return stack end
	if not core.is_creative_enabled(name) then stack:take_item() end
	return stack
end

core.register_craftitem(B.ITEM, {
	description = S("Sentry Bot"),
	_tt_help = S("Follows you or guards a spot and throws rocks at hostile mobs"),
	_doc_items_longdesc = S("A hovering guard robot. Right-click the ground to set it up there, then right-click the bot, put a cart battery into it and choose what it attacks. Its window has two switches, Follow and Guard here; with both off it goes to a powered Charging Pad and stays there. Low or hurt, it visits a free pad within 48 blocks by itself and then goes back to its order. It follows you only within 48 blocks of a powered pad. When stuck it fades out and reappears where it was heading. Only you can open or take back your bot. Built at the Bot Station."),
	inventory_image = "redalert_sentry_item.png",
	stack_max = 1,
	on_place = place,
})
core.register_craftitem(B.BROKEN, {
	description = S("Broken Sentry Bot"),
	_tt_help = S("Repair it at the Bot Station"),
	_doc_items_longdesc = S("What is left of a sentry bot that lost all its health. It keeps its battery and its attack list. Put it into the Bot Station with 2 iron ingots to repair it."),
	inventory_image = "redalert_sentry_broken.png",
	stack_max = 1,
})
B.bots[#B.bots + 1] = {
	name = S("Sentry Bot"), item = B.ITEM, broken = B.BROKEN,
	parts = { { "mcl_core:snowblock", 2 }, { "mcl_farming:pumpkin_face", 1 }, { "mcl_core:iron_ingot", 2 }, { "mcl_redstone:redstone", 2 }, { "mcl_core:cobble", 4 } },
	repair = { { "mcl_core:iron_ingot", 2 } },
}

---------------------------------------------------------------- looks
local LIFT = 2 -- hover height in model units (10 = 1 node); the slow bob is in the model's own frames
local SWING = math.rad(-110) -- the throwing arm, forward and up

-- floats, or sits on the ground (while charging, or without power)
local function hover(e, up)
	if e._ra_up == up then return end
	e._ra_up = up
	e.object:set_bone_override("body", { position = { vec = vector.new(0, up and LIFT or 0, 0), interpolation = 0.6, absolute = false } })
	local now = e._current_animation or "stand"
	e._current_animation = nil
	e:set_animation(now == "land" and "stand" or now)
end

function B.swing_arm(obj)
	local function turn(x, t) obj:set_bone_override("arm_right", { rotation = { vec = vector.new(x, 0, 0), interpolation = t, absolute = false } }) end
	turn(SWING, 0.12)
	core.after(0.18, function() if obj:is_valid() then turn(0, 0.25) end end)
end

local sentry = {
	description = S("Sentry Bot"),
	type = "npc",
	_spawn_category = "misc",
	can_despawn = false,
	persistent = true,
	hp_min = B.HEALTH,
	hp_max = B.HEALTH,
	_no_fall_damage = true,
	_can_freeze = false,
	head_eye_height = 1.7,
	armor = { fleshy = 100 },
	use_texture_alpha = true, -- for the fade of a teleport (beam.lua)
	collisionbox = { -0.35, -0.01, -0.35, 0.35, 1.89, 0.35 },
	visual = "mesh",
	mesh = "redalert_bot.b3d", -- tools/make_bot_model.py
	textures = { "redalert_bot.png" },
	visual_size = { x = 1, y = 1 },
	movement_speed = 4.0,
	view_range = B.RANGE,
	makes_footstep_sound = false,
	animation = { stand_start = 0, stand_end = 60, stand_speed = 20, walk_start = 0, walk_end = 60, walk_speed = 20,
		land_start = 64, land_end = 68, land_speed = 20 },
	drops = {},
}

sentry.ai_functions = {
	function(self, pos, dtime)
		self._ra_targets = self._ra_targets or default_targets() -- not set up from an item (summoned)
		if self._ra_beam then B.beam_step(self, dtime); return true end
		local doing = B.duty(self, pos, dtime)
		hover(self, doing ~= "redalert_charging" and doing ~= "redalert_off")
		return true
	end,
}
sentry._targeting_rules = {}

-- Mineclonia asks for "stand"/"walk" as it moves: a landed bot stays still
function sentry:set_animation(anim, fixed_frame)
	if self._ra_up == false and anim ~= "die" then anim = "land" end
	return mob_class.set_animation(self, anim, fixed_frame)
end

-- nothing touches a bot while it teleports
function sentry.do_punch(self) if self._ra_beam then return false end end
function sentry:receive_damage(reason, damage)
	if self._ra_beam then return false end
	return mob_class.receive_damage(self, reason, damage)
end

function sentry:on_rightclick(clicker)
	if B.show_window then B.show_window(self, clicker) end
end

-- out of health: the bot drops as a broken bot with its battery and list
function sentry:on_die(pos)
	if not self._ra_gone then
		self._ra_gone = true
		B.release(self)
		core.add_item(vector.offset(pos, 0, 0.5, 0), B.pack(self, B.BROKEN))
		if B.closed then B.closed(self) end
	end
	return true
end

mcl_mobs.register_mob(B.SENTRY, sentry)
