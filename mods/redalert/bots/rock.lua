-- The sentry bot's rock. It steers at its one target and looks at nothing else, so it can never hurt (or anger) a bystander.
-- Walls stop it.
local B = ...
local NAME = "redalert:rock"
local SPEED, LIFE, HIT = 18, 2, 0.7

local function aim_at(obj)
	local box = obj:get_properties().collisionbox
	return vector.offset(obj:get_pos(), 0, (box[2] + box[5]) / 2, 0)
end

core.register_entity(NAME, {
	initial_properties = {
		visual = "sprite", textures = { "redalert_rock.png" }, visual_size = { x = 0.3, y = 0.3 },
		physical = false, pointable = false, static_save = false, collisionbox = { 0, 0, 0, 0, 0, 0 },
	},
	on_step = function(self, dtime)
		self.age = (self.age or 0) + dtime
		local target = self.target
		if not target or not target:is_valid() or self.age > LIFE then return self.object:remove() end
		local pos, to = self.object:get_pos(), aim_at(target)
		local left = vector.distance(pos, to)
		if left <= math.max(HIT, SPEED * dtime) then
			local shooter = self.shooter and self.shooter:is_valid() and self.shooter or nil
			mcl_util.deal_damage(target, B.DAMAGE, { type = "mob", source = shooter, direct = self.object })
			return self.object:remove()
		end
		local node = core.registered_nodes[core.get_node(pos).name]
		if self.age > 0.1 and node and node.walkable and (node.drawtype == "normal") then return self.object:remove() end
		self.object:set_velocity(vector.multiply(vector.direction(pos, to), SPEED))
	end,
})

function B.throw(shooter, from, target)
	local obj = core.add_entity(from, NAME)
	if not obj then return end
	local e = obj:get_luaentity()
	e.shooter, e.target = shooter, target
	obj:set_velocity(vector.multiply(vector.direction(from, aim_at(target)), SPEED))
	core.sound_play("mcl_throwing_throw", { pos = from, gain = 0.3, max_hear_distance = 16 }, true)
	return obj
end
