-- The sentry bot: a rebuilt snow golem that throws rocks at whatever is on its attack list. It runs on a cart battery, guards its post
-- (stationary) or wanders around it (patrol), and goes to a charging pad when low or hurt. Everything it knows is in plain fields, so the mob
-- saves them; the same fields travel in the bot item.
local B = ...
local S = B.S
local hash = core.hash_node_position
local mob_class = mcl_mobs.mob_class
local SPEED = 1 -- of movement_speed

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
local function spend(e, n)
	local have = B.charge(e)
	B.set_charge(e, have - n)
end

---------------------------------------------------------------- the bot as an item
local KEPT = { "_ra_battery", "_ra_targets", "_ra_mode", "_ra_radius", "health" }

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

-- puts a bot item down at pos (its post) for owner
function B.deploy(stack, pos, owner)
	local data = core.deserialize(stack:get_meta():get_string("bot")) or {}
	data._ra_targets = data._ra_targets or default_targets()
	data._ra_mode = data._ra_mode or "stay"
	data._ra_radius = data._ra_radius or B.RADII[2]
	data._ra_battery = data._ra_battery or ""
	data.health = data.health or B.HEALTH
	data._ra_owner = owner
	data._ra_post = vector.round(pos)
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
	_tt_help = S("Guards a spot and throws rocks at hostile mobs"),
	_doc_items_longdesc = S("A rebuilt snow golem. Right-click the ground to set it up there, then right-click the bot, put a cart battery into it and choose what it attacks. It stands guard or patrols around its spot, and walks to a powered Charging Pad when its battery runs low. Only you can open or take back your bot. Built at the Bot Station."),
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

---------------------------------------------------------------- what it does
local function flat(a, b) local x, z = a.x - b.x, a.z - b.z; return math.sqrt(x * x + z * z) end

local function wanted(e, obj)
	if obj == e.object or not obj:is_valid() then return false end
	local cr = rawget(_G, "conflictresolution") -- not there when the world feature is off
	if cr and cr.blocked(obj, e._ra_owner) then return false end
	local le = obj:get_luaentity()
	if le then return le.is_mob == true and not le.dead and (le.health or 0) > 0 and (e._ra_targets or {})[le.name] == true end
	if not obj:is_player() then return false end
	local name = obj:get_player_name()
	return name ~= e._ra_owner and obj:get_hp() > 0 and e._ra_targets["player:" .. name] == true and core.settings:get_bool("enable_pvp", true)
end

-- the nearest wanted target it can see; looked for 4 times a second, kept while it stays good
local function find_target(e, pos, dtime)
	e._ra_look = (e._ra_look or 0) - dtime
	local t = e._ra_target
	if t and wanted(e, t) and vector.distance(pos, t:get_pos()) <= B.RANGE and e:target_visible(pos, t) then return t end
	e._ra_target = nil
	if e._ra_look > 0 then return nil end
	e._ra_look = 0.25
	local best, dist
	for _, obj in ipairs(core.get_objects_inside_radius(pos, B.RANGE)) do
		if wanted(e, obj) then
			local d = vector.distance(pos, obj:get_pos())
			if (not dist or d < dist) and e:target_visible(pos, obj) then best, dist = obj, d end
		end
	end
	e._ra_target = best
	return best
end

local function stand(e)
	if e:is_navigating() or e.pathfinding_context then e:cancel_navigation() end
	if e.movement_goal or e._current_animation == "walk" then e:halt_in_tracks() end
	e._ra_goal = nil
end

-- walks to pos; a new path only for a new goal or when the last one ended short
local function walk(e, pos, dtime, speed)
	speed = speed or SPEED
	e._ra_repath = (e._ra_repath or 0) - dtime
	local same = e._ra_goal and vector.equals(e._ra_goal, pos)
	if same and (not e:navigation_finished() or e._ra_repath > 0) then return end
	e._ra_goal, e._ra_repath = vector.copy(pos), 1
	local here = e.object:get_pos()
	if same and flat(here, pos) < 1.6 then e:go_to_stupidly(pos, speed) -- the last step the path does not take
	else e:gopath(pos, speed, "walk") end
end

-- the last bit to the middle of a pad: slid there in small steps, which the path finder cannot do
local function centre(e, pos, pad, dtime)
	local dx, dz = pad.x - pos.x, pad.z - pos.z
	local left = math.sqrt(dx * dx + dz * dz)
	if left < 0.02 then return end
	local k = math.min(1, 1.2 * dtime / left)
	local v = e.object:get_velocity()
	e.object:set_velocity(vector.new(0, v.y, 0))
	e.object:set_pos(vector.new(pos.x + dx * k, math.max(pos.y, pad.y - 0.365), pos.z + dz * k))
end

local function throw_at(e, pos, target, dtime)
	e:look_at(target:get_pos())
	if (e._ra_reload or 0) > 0 or B.charge(e) < B.ROCK_COST then return end
	e._ra_reload = B.ROCK_GAP
	if B.throw(e.object, vector.offset(pos, 0, 1.5, 0), target) then spend(e, B.ROCK_COST) end
end

-- a spot to stand on near x, z (a few nodes up or down from the post)
local function ground(post, x, z)
	for dy = 3, -3, -1 do
		local p = vector.new(x, post.y + dy, z)
		local function solid(q) local d = core.registered_nodes[core.get_node(q).name]; return d and d.walkable end
		local here = core.registered_nodes[core.get_node(p).name]
		if solid(vector.offset(p, 0, -1, 0)) and not solid(p) and not solid(vector.offset(p, 0, 1, 0)) and here.liquidtype == "none" then return p end
	end
end

local function patrol(e, pos, dtime)
	local post, r = e._ra_post, e._ra_radius
	if flat(pos, post) > r + 1 then return walk(e, post, dtime) end
	if e._ra_goal then
		e._ra_walking = (e._ra_walking or 0) + dtime
		if not e:navigation_finished() and e._ra_walking < 20 then return end
		stand(e)
		e._ra_wait = 2 + math.random() * 3
		return
	end
	e._ra_wait = (e._ra_wait or 1) - dtime
	if e._ra_wait > 0 then return end
	local a, d = math.random() * math.pi * 2, r * math.sqrt(math.random())
	local spot = ground(post, math.floor(post.x + math.cos(a) * d + 0.5), math.floor(post.z + math.sin(a) * d + 0.5))
	if spot and flat(spot, post) <= r then e._ra_walking = 0; walk(e, spot, dtime) else e._ra_wait = 0.5 end
end

local function on_duty(e, pos, target, dtime)
	if target then stand(e); return throw_at(e, pos, target, dtime) end
	if e._ra_mode == "patrol" then return patrol(e, pos, dtime) end
	if flat(pos, e._ra_post) > 0.7 then walk(e, e._ra_post, dtime) else stand(e) end
end

local function duty(e, pos, dtime)
	e._ra_reload = (e._ra_reload or 0) - dtime
	-- walking costs power; standing is free
	local last = e._ra_last
	e._ra_last = vector.copy(pos)
	if last then
		local moved = flat(pos, last)
		if moved > 0.005 and moved < 2 then e._ra_walked = (e._ra_walked or 0) + moved end
		if (e._ra_walked or 0) >= B.WALK_PER_POWER then e._ra_walked = e._ra_walked - B.WALK_PER_POWER; spend(e, 1) end
	end
	local have, cap = B.charge(e)
	if cap == 0 then B.release(e); e._ra_seek = false; stand(e); return "redalert_off" end
	if have <= 0 then e._ra_walked = 0 end -- the crawl to a pad is free
	if have < cap * B.LOW then e._ra_seek = true elseif have >= cap then e._ra_seek = false end
	-- to a pad when low (enemies or not), or hurt with nothing to fight; once on it, a hurt bot stays and throws from there
	local target = find_target(e, pos, dtime)
	local hurt = e.health < B.HEALTH
	local pad = (e._ra_seek or (hurt and (not target or (e._ra_pad and B.at_pad(pos, e._ra_pad))))) and B.seek_pad(e, dtime)
	if not pad and have <= 0 then B.release(e); stand(e); return "redalert_off" end
	if pad then
		if B.at_pad(pos, pad) then
			stand(e)
			B.occupy(pad, e)
			centre(e, pos, pad, dtime)
			if target then throw_at(e, pos, target, dtime) end
			return "redalert_charging"
		end
		walk(e, pad, dtime, have <= 0 and B.CRAWL or nil)
		return "redalert_to_pad"
	end
	B.release(e)
	on_duty(e, pos, target, dtime)
	return "redalert_duty"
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
	collisionbox = { -0.35, -0.01, -0.35, 0.35, 1.89, 0.35 },
	visual = "mesh",
	mesh = "mobs_mc_snowman.b3d",
	textures = { "mobs_mc_snowman.png^[multiply:#8d939f", "redalert_sentry_side.png", "redalert_sentry_top.png", "redalert_sentry_face.png",
		"redalert_sentry_side.png", "redalert_sentry_side.png", "redalert_sentry_top.png" },
	visual_size = { x = 3, y = 3 },
	movement_speed = 4.0,
	view_range = B.RANGE,
	makes_footstep_sound = true,
	animation = { stand_start = 20, stand_end = 40, stand_speed = 25, walk_start = 0, walk_end = 20, walk_speed = 25 },
	drops = {},
}

sentry.ai_functions = {
	function(self, pos, dtime)
		if not self._ra_post then -- not set up from an item (summoned)
			self._ra_post, self._ra_targets, self._ra_mode, self._ra_radius = vector.round(pos), self._ra_targets or default_targets(), "stay", B.RADII[2]
		end
		duty(self, pos, dtime)
		return true
	end,
}
sentry._targeting_rules = {}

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
