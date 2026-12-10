-- Sentry job (a bow or crossbow): throws energy bolts at everything on the attack list while it rides, as long as it has charge. No arrows:
-- the bow only has to be there. A bolt steers at its one target and looks at nothing else, so it can never hurt (or anger) a bystander;
-- walls stop it. Attack list and owner live in e._redalert_opts (saved with the bot and carried in the item).
local B = ...
local S = B.S
local EYE = 0.9
local NAME = "redalert:sentry_bolt"
local SPEED, LIFE, HIT = 18, 2, 0.7

local function aim_at(obj)
	local box = obj:get_properties().collisionbox
	return vector.offset(obj:get_pos(), 0, (box[2] + box[5]) / 2, 0)
end

-- pushes the target away from the shooter, the way Mineclonia's arrows do
local function knock(target, bolt, dir, weapon)
	if not target:is_valid() then return end
	local flat = vector.new(dir.x, 0, dir.z)
	if vector.length(flat) < 0.001 then return end
	flat = vector.normalize(flat)
	local le = target:get_luaentity()
	if le and le.is_mob then le:projectile_knockback(weapon.knock, flat)
	elseif target:is_player() then -- a player's push has one strength: the crossbow gives it twice
		for _ = 1, weapon == B.WEAPONS.crossbow and 2 or 1 do mcl_player.player_knockback(target, bolt, flat, nil, weapon.damage) end
	end
end

local function fly(obj, dir)
	obj:set_velocity(vector.multiply(dir, SPEED))
	local rot = vector.dir_to_rotation(dir)
	obj:set_rotation(vector.new(0, rot.y - math.pi / 2, 0))
end

core.register_entity(NAME, {
	initial_properties = {
		visual = "cube", visual_size = { x = 0.55, y = 0.07, z = 0.07 }, glow = 14,
		textures = { "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png", "redalert_bolt.png" },
		physical = false, pointable = false, static_save = false, collisionbox = { 0, 0, 0, 0, 0, 0 },
	},
	on_step = function(self, dtime)
		self.age = (self.age or 0) + dtime
		local target = self.target
		if not target or not target:is_valid() or self.age > LIFE then return self.object:remove() end
		local pos, to = self.object:get_pos(), aim_at(target)
		if vector.distance(pos, to) <= math.max(HIT, SPEED * dtime) then
			local shooter = self.shooter and self.shooter:is_valid() and self.shooter or nil
			local weapon = self.weapon or B.WEAPONS.bow
			mcl_util.deal_damage(target, weapon.damage, { type = "mob", source = shooter, direct = self.object })
			knock(target, self.object, vector.direction(pos, to), weapon)
			return self.object:remove()
		end
		local node = core.registered_nodes[core.get_node(pos).name]
		if self.age > 0.1 and node and node.walkable and (node.drawtype == "normal") then return self.object:remove() end
		fly(self.object, vector.direction(pos, to))
	end,
})

function B.shoot(shooter, from, target, weapon)
	local obj = core.add_entity(from, NAME)
	if not obj then return end
	local e = obj:get_luaentity()
	e.shooter, e.target, e.weapon = shooter, target, weapon
	e._ra_owner = shooter:get_luaentity() and shooter:get_luaentity()._ra_owner -- kept if the bot is gone when the bolt lands
	fly(obj, vector.direction(from, aim_at(target)))
	core.sound_play("mcl_bows_bow_shoot", { pos = from, gain = 0.3, max_hear_distance = 16 }, true)
	return obj
end

-- every monster the game has, the sometimes hostile ones (endermen, zombified piglins) too
function B.monsters()
	local list = {}
	for name, def in pairs(mcl_mobs.registered_mobs) do if def.type == "monster" then list[#list + 1] = name end end
	table.sort(list)
	return list
end
function B.default_targets()
	local t = {}
	for _, name in ipairs(B.monsters()) do t[name] = true end
	return t
end

local function opts(e) e._redalert_opts = e._redalert_opts or {}; return e._redalert_opts end
function B.targets(e)
	local o = opts(e)
	o.targets = o.targets or B.default_targets()
	return o.targets
end

-- never the owner, no player while friendly, never hurt bystanders, Conflict Resolution respected
local function wanted(e, obj)
	if not obj:is_valid() then return false end
	local owner = opts(e).owner
	local cr = rawget(_G, "conflictresolution")
	if cr and cr.blocked(obj, owner) then return false end
	local le = obj:get_luaentity()
	if le then return le.is_mob == true and not le.dead and (le.health or 0) > 0 and B.targets(e)[le.name] == true end
	if not obj:is_player() then return false end
	local name = obj:get_player_name()
	return name ~= owner and not B.friendly(e) and obj:get_hp() > 0 and B.targets(e)["player:" .. name] == true and core.settings:get_bool("enable_pvp", true)
end

local function sees(from, obj)
	local p = obj:get_pos()
	return p and core.line_of_sight(from, vector.offset(p, 0, 1, 0))
end

local function work(e, dtime)
	e._ra_owner = opts(e).owner -- the bolt remembers who sent it
	e._ra_reload = (e._ra_reload or 0) - dtime
	e._ra_look = (e._ra_look or 0) - dtime
	local pos = e.object:get_pos()
	if not pos or e._redalert_charge < B.COST then e._ra_target = nil; return false end
	local eye = vector.offset(pos, 0, EYE, 0)
	local t = e._ra_target
	if not (t and wanted(e, t) and vector.distance(pos, t:get_pos()) <= B.RANGE and sees(eye, t)) then
		t, e._ra_target = nil, nil
		if e._ra_look <= 0 then
			e._ra_look = 0.25
			local dist
			for _, obj in ipairs(core.get_objects_inside_radius(pos, B.RANGE)) do
				if wanted(e, obj) and sees(eye, obj) then
					local d = vector.distance(pos, obj:get_pos())
					if not dist or d < dist then t, dist = obj, d end
				end
			end
			e._ra_target = t
		end
	end
	if t and e._ra_reload <= 0 then
		local tool = redalert.cart_tool(e, "tool")
		local weapon = B.WEAPONS[tool and tool:get_name():find("^mcl_bows:crossbow") and "crossbow" or "bow"]
		e._ra_reload = weapon.gap
		if B.shoot(e.object, eye, t, weapon) then
			redalert.cart_set_charge(e, e._redalert_charge - B.COST)
		end
	end
	return false -- it keeps riding while it shoots
end

B.add_job({
	id = "sentry",
	aims = function(e) local t = e._ra_target; return t ~= nil and t:is_valid() end, -- the arm stays up (look.lua)
	name = S("Sentry"),
	accepts = function(item) return item:find("^mcl_bows:bow") ~= nil or item:find("^mcl_bows:crossbow") ~= nil end,
	work = work,
	-- the bot faces the enemy it shoots at, else the way it rides (look.lua)
	look_at = function(e)
		local t = e._ra_target
		return t and t:is_valid() and t:get_pos() or nil
	end,
})
