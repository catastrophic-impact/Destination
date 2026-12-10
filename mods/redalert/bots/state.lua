-- What a bot is doing, as one line of text (step 1 of the charging rework: reads only, never moves a bot), and the scan that finds chargers.
-- The scan follows the rails exactly the way the stock cart does (mcl_minecarts:get_rail_direction; at a dead end the path turns back),
-- at most REACH rail blocks, and returns the first powered charger on that path.
local B = ...
local S = B.S
B.REACH = 64
local AXES = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }

local function is_rail(pos) return core.get_item_group(core.get_node(pos).name, "rail") > 0 end

-- the rail cell a bot is on
function B.rail_cell(e)
	local p = e.object:get_pos()
	if not p then return end
	p = vector.round(p)
	for _, dy in ipairs({ 0, -1, 1 }) do
		local c = vector.offset(p, 0, dy, 0)
		if is_rail(c) then return c end
	end
end

-- a charger is a Station Rail on a live power network, or a plain rail with a live Charging Pad beside it
function B.charger_at(pos)
	if core.get_node(pos).name == "redalert:station_rail" then
		if not redalert.in_network(pos) then return false end
		local _, alive = redalert.charge_at(pos)
		return alive == true
	end
	return B.pad_beside(pos) ~= nil
end

-- distance in rail blocks to the first charger when leaving cell in direction dir (0 = it stands on one); nil = none within REACH
local function walk(cell, dir, railtype, skip_here)
	local pos, d, first = cell, dir, nil
	for n = 0, B.REACH do
		if (n > 0 or not skip_here) and B.charger_at(pos) then return n, pos, first end
		local nd = mcl_minecarts:get_rail_direction(pos, d, nil, nil, railtype)
		if not nd or (nd.x == 0 and nd.z == 0) then return end
		first = first or vector.new(nd.x, 0, nd.z)
		pos = vector.add(pos, nd)
		d = vector.new(nd.x, 0, nd.z)
	end
end

-- the nearest charger the bot would reach: along its way when it rides, in either way when it stands
function B.scan(e, skip_here)
	local cell = B.rail_cell(e)
	if not cell then return end
	local railtype = e._railtype or core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
	local v = e.object:get_velocity()
	local axes = AXES
	if v and math.abs(v.x) + math.abs(v.z) > 0.3 then
		axes = { math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1) }
	end
	local best, at, dir
	for _, axis in ipairs(axes) do
		local n, pos, first = walk(cell, axis, railtype, skip_here)
		if n and (not best or n < best) then best, at, dir = n, pos, first end
	end
	if best then return { dist = best, pos = at, dir = dir } end
end

-- distance in rail blocks from the bot to a rail cell, going the way dir (or any way when nil); nil = no way there
function B.route(e, target, dir)
	local cell = B.rail_cell(e)
	if not cell then return end
	local railtype = e._railtype or core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
	local best, first_dir
	for _, axis in ipairs(dir and { dir } or AXES) do
		local pos, d = cell, axis
		for n = 0, B.ROUTE_REACH do
			if pos.x == target.x and pos.z == target.z then
				if not best or n < best then best, first_dir = n, axis end
				break
			end
			local nd = mcl_minecarts:get_rail_direction(pos, d, nil, nil, railtype)
			if not nd or (nd.x == 0 and nd.z == 0) then break end
			pos = vector.add(pos, nd)
			d = vector.new(nd.x, 0, nd.z)
		end
	end
	return best, first_dir
end
B.ROUTE_REACH = 1500

-- the status line of a bot (priority order; "Route broken" will come first)
function B.status(e)
	if (e._redalert_cap or 0) <= 0 then return S("No battery") end
	if e._ra_broken then return S("Route broken") end
	if (e._redalert_charge or 0) <= 0 then return S("Out of power") end
	if e._ra_dock then return S("Charging") end
	local job = B.job and B.job(e)
	local own = job and job.status and job.status(e)
	if own then return own end
	local found = B.scan(e)
	if not found then return S("No charging locations found within @1 rail blocks", B.REACH) end
	if found.dist == 0 then return redalert.station_holds and redalert.station_holds(e) and S("Charging") or S("At a charger") end
	return S("Charger found @1 rail blocks away", found.dist)
end
