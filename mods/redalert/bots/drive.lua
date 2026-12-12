-- Driving rules of a bot (the stock cart step still does all rail work; this only starts and limits the speed):
--  1. One bot per rail path (bots/path.lua refuses a second at placement), so bots never wait for each other. Should two ever meet
--     (a mended line, a tunnel that joins another track) they roll through each other: traffic.lua ignores bots.
--  2. A bot at rest with a battery looks for a charger (state.lua scan) and rolls towards it; at a dead end the same rule sends it back.
--  3. A powered Charging Rail (rails.lua) is a charger: a bot missing at least 5% of its battery (or not yet checked in) rolls to the middle,
--     charges until full and rolls on; a full bot rolls over it. A Station Rail holds every bot.
--  4. Out of power: no work, half speed, it keeps rolling until it reaches a charger.
--  5. A bot that was heading for a charger and finds none any more stops: "Route broken", until the rails are mended.
local B = ...
local CRUISE, CRAWL, LOOK = 3, 1.5, 1

local function flat(v) return math.sqrt(v.x * v.x + v.z * v.z) end
local function axis(v) return math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1) end

-- Two bots never overlap: a bot stops when another bot is less than GAP blocks ahead on its line (centre to centre, so at least a
-- block of rail between them) and starts again when the way is free. Head on, the one that needs the charge less turns back.
local GAP = 2.3 -- the bots stop 2.0-2.3 apart (centre to centre: one block of rail between them; a bot stops 0.2-0.3 after it is told)
local function blocker(e, dir)
	local me = e.object:get_pos()
	for _, o in ipairs(core.get_objects_inside_radius(me, GAP + 0.5)) do
		local other = o ~= e.object and o:get_luaentity()
		if other and other.name == B.ENTITY then
			local p = o:get_pos()
			local rx, rz, ry = p.x - me.x, p.z - me.z, math.abs(p.y - me.y)
			local along = rx * dir.x + rz * dir.z
			local side = math.abs(rx * dir.z - rz * dir.x)
			if along > 0.1 and along < GAP and side < 0.7 and ry < 1.6 then return other, o end
		end
	end
end

local function head_on(e, other, dir)
	local v = other.object:get_velocity()
	return v.x * dir.x + v.z * dir.z < -0.3
end

-- true when the bot may not go on this way now (it has been stopped, or turned back)
local function held_back(e, dir)
	local other = blocker(e, dir)
	if not other then return false end
	if head_on(e, other, dir) then
		local mine, theirs = (e._redalert_charge or 0) / math.max(1, e._redalert_cap or 1), (other._redalert_charge or 0) / math.max(1, other._redalert_cap or 1)
		local pa, pb = e.object:get_pos(), other.object:get_pos()
		if mine > theirs or (mine == theirs and (pa.x + pa.z) * (dir.x + dir.z) < (pb.x + pb.z) * (dir.x + dir.z)) then
			e._ra_yield = vector.multiply(dir, -1) -- it stops now (the stock step stops a cart whose velocity flips) and turns back at its next look
		end
	end
	e._velocity = vector.zero(); e._old_pos = nil
	e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
	return true
end

function B.drive(e, dtime)
	local v = e.object:get_velocity()
	local speed = flat(v)
	if (e._redalert_cap or 0) <= 0 then return end -- no battery: it is only a cart
	local cell = B.rail_cell(e)
	if not cell or redalert.station_holds(e) then e._ra_broken = nil; return end
	local empty = (e._redalert_charge or 0) <= 0
	if speed > 0.3 then
		local dir = axis(v)
		if held_back(e, dir) then return true end
		if speed > B.ROLL + 0.3 then -- a stop rail that wants it is close ahead: slow down now, it rolls in whole
			local ahead = vector.round(vector.add(e.object:get_pos(), vector.multiply(dir, 0.75)))
			for _, dy in ipairs({ 0, -1, 1 }) do
				local c = vector.offset(ahead, 0, dy, 0)
				if B.charger_at(c) and redalert.stop_wants(c, e) then B.roll(e, dir); return true end
			end
		end
		if empty and speed > CRAWL + 0.3 then B.set_speed(e, dir, CRAWL) end
		local target = not empty and B.mission_target(e)
		if target then -- a mission (miner): ride the way that leads to its target
			e._ra_steer = (e._ra_steer or 0) - dtime
			if e._ra_steer <= 0 then
				e._ra_steer = LOOK
				if not B.route(e, target, dir) then
					local back = vector.multiply(dir, -1)
					if B.route(e, target, back) then B.set_speed(e, back, CRUISE)
					elseif not B.route(e, target) then B.mission_lost(e) end
				end
			end
		end
		return
	end
	e._ra_look = (e._ra_look or 0) - dtime
	if e._ra_look > 0 then return end
	e._ra_look = LOOK
	if e._ra_yield then
		local back = e._ra_yield
		e._ra_yield = nil
		if not blocker(e, back) then B.set_speed(e, back, CRUISE); return end
	end
	if not empty and B.mission_waits(e) then return end
	local target = not empty and B.mission_target(e)
	if target then
		local dist, dir = B.route(e, target)
		if not dist then B.mission_lost(e); return end
		if dist > 0 and not blocker(e, dir) then mcl_minecarts:set_velocity(e, dir, CRUISE) end
		return
	end
	local found = B.scan(e, true)
	if not found then
		if e._ra_goal then e._ra_broken, e._ra_goal = true, nil end -- it had a goal and lost it; stays until a scan finds one
		return
	end
	e._ra_broken, e._ra_goal = nil, true
	if found.dist > 0 and found.dir and not blocker(e, found.dir) then mcl_minecarts:set_velocity(e, found.dir, empty and CRAWL or CRUISE) end
end
