-- Mobs push each other (and are pushed by players) smoothly. Mineclonia's own push starts at full strength the moment two boxes touch, grows
-- with the number of neighbours without limit and adds random noise: pairs were flung far apart, crowds were launched and two mobs walking
-- head-on bounced against each other for good (recorded with tests/mob_jitter). This one is zero at first contact, grows with the overlap,
-- is capped and has no noise. The return values are those of mob_class:collision (velocity to add per step: x, z; number of neighbours).
local PUSH = 1.2     -- velocity added per step at full overlap
local MAX_PUSH = 1.2 -- cap for the sum over all neighbours
local MAX_COUNT = 25 -- Mineclonia's cramming damage starts at 24 neighbours
-- the push is turned a little to one side: two that walk exactly head-on slide past each other instead of standing face to face
local TURN_COS, TURN_SIN = math.cos(0.6), math.sin(0.6)

local function box_of(object)
	local ent = object:get_luaentity()
	if ent then
		return ent.is_mob and ent.pushable and not ent.dead and ent.collisionbox or nil
	end
	return object:is_player() and object:get_properties().collisionbox or nil
end

function mcl_mobs.mob_class:collision(pos)
	local box, me = self.collisionbox, self.object
	local w = box[4] - box[1]
	local x, z, count = 0, 0, 0
	for object in core.objects_inside_radius(pos, w + 1.0) do
		if object ~= me and not object:get_attach() then
			local other = box_of(object)
			local p = other and object:get_pos()
			if p and box[2] + pos.y <= p.y + other[5] and box[5] + pos.y >= p.y + other[2] then
				local dx, dz = pos.x - p.x, pos.z - p.z
				local d = math.sqrt(dx * dx + dz * dz)
				local reach = (w + other[4] - other[1]) / 2
				if d < reach then
					count = count + 1
					if count >= MAX_COUNT then break end
					if d < 0.01 then -- same spot: each of the two takes its own direction
						local a = math.atan2(pos.z, pos.x) + (tostring(me) < tostring(object) and 0 or math.pi)
						dx, dz, d = math.cos(a), math.sin(a), 1
					end
					local f = PUSH * (1 - math.min(d, reach) / reach)
					local nx, nz = dx / d, dz / d
					x, z = x + (nx * TURN_COS - nz * TURN_SIN) * f, z + (nx * TURN_SIN + nz * TURN_COS) * f
				end
			end
		end
	end
	local len = math.sqrt(x * x + z * z)
	if len > MAX_PUSH then x, z = x * MAX_PUSH / len, z * MAX_PUSH / len end
	return x, z, count
end
