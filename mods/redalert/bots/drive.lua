-- Driving rules of a bot (the stock cart step still does all rail work; this only starts and limits the speed):
--  1. One bot per rail path (bots/path.lua refuses a second at placement), so bots never wait for each other. Should two ever meet
--     (a mended line, a tunnel that joins another track) they roll through each other: traffic.lua ignores bots.
--  2. A bot at rest with a battery looks for a charger (state.lua scan) and rolls towards it; at a dead end the same rule sends it back.
--  3. A plain rail cell beside a live Charging Pad is a charger too: a bot missing at least 5% of its battery (or not yet checked in) stops in the
--     middle of that cell until it is full, then rolls on the way it came (pad.lua). A full bot rolls past.
--  4. Out of power: no work, half speed, it keeps rolling until it reaches a charger.
--  5. A bot that was heading for a charger and finds none any more stops: "Route broken", until the rails are mended.
local B = ...
local CRUISE, CRAWL, LOOK = 3, 1.5, 1

local function flat(v) return math.sqrt(v.x * v.x + v.z * v.z) end
local function axis(v) return math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1) end

-- stop in the middle of the cell next to the pad
local function dock(e, cell, pad, dir)
	local p = e.object:get_pos()
	e.object:set_pos(vector.new(cell.x, p.y, cell.z))
	e.object:set_velocity(vector.zero()); e._velocity = vector.zero(); e._old_pos = nil
	B.dock(e, pad)
	e._ra_dir = dir
	redalert.cart_at_station(e) -- checked in (it also resets the way-home count)
end

function B.drive(e, dtime)
	local v = e.object:get_velocity()
	local speed = flat(v)
	if (e._redalert_cap or 0) <= 0 then return end -- no battery: it is only a cart
	local cell = B.rail_cell(e)
	if not cell or redalert.station_holds(e) then e._ra_broken = nil; B.undock(e); return end
	local empty = (e._redalert_charge or 0) <= 0
	if e._ra_dock then -- standing at a pad
		if B.pad_beside(cell) and redalert.cart_missing(e) > 0 then return end
		B.undock(e)
		e._ra_skip = core.hash_node_position(cell)
		mcl_minecarts:set_velocity(e, e._ra_dir or vector.new(1, 0, 0), empty and CRAWL or CRUISE)
		return
	end
	if speed > 0.3 then
		local dir = axis(v)
		e._ra_dir = dir
		if e._ra_skip and e._ra_skip ~= core.hash_node_position(cell) then e._ra_skip = nil end
		local pad = not e._ra_skip and B.pad_beside(cell)
		if pad and not B.pad_holder(pad) and (redalert.cart_missing(e) >= (e._redalert_cap or 0) * 0.05 or not e._redalert_found) then
			local p = e.object:get_pos()
			if math.abs(p.x - cell.x) * math.abs(dir.x) + math.abs(p.z - cell.z) * math.abs(dir.z) <= 0.4 then dock(e, cell, pad, dir); return end
		end
		if empty and speed > CRAWL + 0.3 then mcl_minecarts:set_velocity(e, dir, CRAWL) end
		local target = not empty and B.mission_target(e)
		if target then -- a mission (miner): ride the way that leads to its target
			e._ra_steer = (e._ra_steer or 0) - dtime
			if e._ra_steer <= 0 then
				e._ra_steer = LOOK
				if not B.route(e, target, dir) then
					local back = vector.multiply(dir, -1)
					if B.route(e, target, back) then mcl_minecarts:set_velocity(e, back, CRUISE)
					elseif not B.route(e, target) then B.mission_lost(e) end
				end
			end
		end
		return
	end
	e._ra_look = (e._ra_look or 0) - dtime
	if e._ra_look > 0 then return end
	e._ra_look = LOOK
	if not empty and B.mission_waits(e) then return end
	local target = not empty and B.mission_target(e)
	if target then
		local dist, dir = B.route(e, target)
		if not dist then B.mission_lost(e); return end
		if dist > 0 then mcl_minecarts:set_velocity(e, dir, CRUISE) end
		return
	end
	local found = B.scan(e, true)
	if not found then
		if e._ra_goal then e._ra_broken, e._ra_goal = true, nil end -- it had a goal and lost it; stays until a scan finds one
		return
	end
	e._ra_broken, e._ra_goal = nil, true
	if found.dist > 0 and found.dir then mcl_minecarts:set_velocity(e, found.dir, empty and CRAWL or CRUISE) end
end
