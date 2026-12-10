-- Rail traffic for red carts: they keep a gap to the cart ahead (smooth slowing, no stop-and-go), wait behind a stopped one and move on
-- when it is clear. Two carts that meet head-on: the one with MORE charge turns the other around (a tie: fixed by position).
-- Only reads positions and sets velocity; the stock cart step (Mineclonia) still does all rail work.
local SAFE, SEE, EASE, CRUISE = 2.4, 8, 3, 3 -- gap kept (nodes), look-ahead, how fast speed follows the target, restart speed
local LATERAL = 0.8 -- a cart further than this beside the line is on another track

local function flat(v) return math.sqrt(v.x * v.x + v.z * v.z) end

-- the nearest cart ahead of e (moving along dir): entity, distance along dir
local function is_bot(le) local spec = le.name and redalert.carts[le.name]; return spec and spec.look ~= nil end

local function ahead(e, pos, dir)
	local best, bgap
	for _, o in ipairs(core.get_objects_inside_radius(pos, SEE)) do
		local le = o:get_luaentity()
		if le and le ~= e and le.name and le.name:find("minecart$") and not is_bot(le) then
			local p = o:get_pos()
			local dx, dz = p.x - pos.x, p.z - pos.z
			local along = dx * dir.x + dz * dir.z
			local lat = math.abs(dx * dir.z - dz * dir.x)
			if along > 0.1 and lat <= LATERAL and (not bgap or along < bgap) then best, bgap = le, along end
		end
	end
	return best, bgap
end

local function charge(e) return e._redalert_charge or 0 end

-- is e the one that gives way? (less charge; same charge: the one further west/north)
local function gives_way(e, other)
	if charge(e) ~= charge(other) then return charge(e) < charge(other) end
	local a, b = e.object:get_pos(), other.object:get_pos()
	if a.x ~= b.x then return a.x < b.x end
	return a.z < b.z
end

local function turn_around(e, dir)
	e.object:set_velocity(vector.zero())
	e._old_vel = vector.zero() -- else the cart step stops a cart whose direction flips
	e._ra_dir = vector.new(-dir.x, 0, -dir.z)
	mcl_minecarts:set_velocity(e, e._ra_dir, CRUISE)
end

-- returns true while it holds the speed down (the motor must not speed up again)
function redalert.traffic(e, dtime)
	if is_bot(e) then return false end -- bots roll through everything (bots/drive.lua)
	local pos = e.object:get_pos()
	if not pos then return false end
	local v = e.object:get_velocity()
	local speed = flat(v)
	if speed > 0.3 then e._ra_dir = vector.new(v.x / speed, 0, v.z / speed) end
	local dir = e._ra_dir
	if not dir then return false end
	local lead, gap = ahead(e, pos, dir)
	if not lead then
		if e._ra_hold and speed <= 0.3 then -- the way is clear again
			e._ra_hold = nil
			mcl_minecarts:set_velocity(e, dir, CRUISE)
		elseif speed > 0.3 then e._ra_hold = nil end
		return false
	end
	local lv = lead.object:get_velocity()
	local along = lv.x * dir.x + lv.z * dir.z -- the lead's speed along our way (negative = head-on)
	if along < -0.3 and gap < SAFE + 1.2 then
		if gives_way(e, lead) then turn_around(e, dir) end
		return true
	end
	if e._ra_hold and gap > SAFE + 1.5 and speed <= 0.3 then
		e._ra_hold = nil
		mcl_minecarts:set_velocity(e, dir, CRUISE)
		return false
	end
	local target = math.max(along, 0) * 0.9 + math.max(gap - SAFE, 0) * 1.2
	if gap <= SAFE then target = 0 end
	if target >= speed then return false end
	local nv = speed + (target - speed) * math.min(1, EASE * dtime)
	if nv < 0.15 then nv = 0 end
	e.object:set_velocity(vector.new(dir.x * nv, v.y, dir.z * nv))
	if nv == 0 and charge(e) > 0 then e._ra_hold = true end
	return true
end
