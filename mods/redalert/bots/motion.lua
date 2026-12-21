-- How a bot moves (shared by every job and the stop rails): a move is always whole, never a snap or a jump.
--   it slows to ROLL and rolls to the middle of the cell it entered (B.roll, then B.arrived says when), and stops there (B.stop_at)
--   at the cell it turns to what it works on (the job sets job.at, look.lua turns the body), waits TURN, works,
--   turns forward again (job.at cleared), waits TURN, and sets off (redalert.cart_drive_on)
local B = ...
B.TURN = 0.5 -- seconds it takes to turn to the work or back to the way it rides
B.ROLL = 1.2 -- blocks per second into the middle of a cell
local EDGE = 0.1 -- how close to the middle counts as arrived (the last bit is closed by stop_at, too small to see)

-- the stock cart step ADDS _velocity to the current velocity, so to slow a moving bot the speed is set on the object itself and the
-- stock step is told (_punched) to add nothing. The object velocity is never zero in between (a stop rail would take it for a standing cart).
function B.set_speed(e, dir, speed)
	e.object:set_velocity(vector.multiply(dir, speed))
	e._velocity = vector.zero(); e._old_pos = nil; e._punched = true
end

function B.roll(e, dir)
	local v = e.object:get_velocity()
	if math.sqrt(v.x * v.x + v.z * v.z) > B.ROLL + 0.3 then B.set_speed(e, dir, B.ROLL) end
end

-- at (or past) the middle of the cell, along the way it rolls
function B.arrived(e, cell, dir)
	local p = e.object:get_pos()
	return (cell.x - p.x) * dir.x + (cell.z - p.z) * dir.z <= EDGE
end

function B.stop_at(e, cell)
	local pos = e.object:get_pos()
	e._velocity = vector.zero(); e._old_pos = nil; e._punched = false
	e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
	e.object:set_pos(vector.new(cell.x, pos.y, cell.z))
end

-- is another bot standing busy in this cell (working, or held by a Station or Charging Rail)? Derived from the other bot's state, no stored flag.
-- A bot then rolls on instead of stopping or starting work there.
function B.cell_busy(e, cell)
	for _, o in ipairs(core.get_objects_inside_radius(cell, 1.2)) do
		local other = o ~= e.object and o:get_luaentity()
		if other and other.name == B.ENTITY and (other._redalert_job or redalert.station_holds(other)) then
			local p = vector.round(o:get_pos())
			if p.x == cell.x and p.z == cell.z and math.abs(p.y - cell.y) <= 1 then return true end
		end
	end
	return false
end
