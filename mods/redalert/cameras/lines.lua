-- Which cameras are wired to a screen, and which one it shows.
local C = ...
local hash, REACH, scans, is_origin, screen_of, is_on =
	C.hash, C.REACH, C.scans, C.is_origin, C.screen_of, C.is_on

local sixdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }

-- the cameras and wires on the camera lines of a screen (all sides but the backs)
local function lines_of(g)
	local cams, wires, seen = {}, {}, {}
	-- the line is read from the saved map where it is not in memory, as far as REACH
	local function peek(p)
		if vector.distance(p, g.origin) > REACH then return nil end
		local node = core.get_node_or_nil(p)
		if not node then core.load_area(p); node = core.get_node_or_nil(p) end
		return node
	end
	for _, pos in ipairs(g.members) do
		for _, d in ipairs(sixdirs) do
			local q = vector.add(pos, d)
			local n = core.get_node_or_nil(q)
			local def = n and core.registered_nodes[n.name]
			if not vector.equals(d, g.back) and def and not seen[hash(q)] and (def._redalert == "camera" or (def.groups.redalert_wire or 0) > 0) then
				local net = redalert.walk(q, peek)
				for h in pairs(net.members) do seen[h] = true end
				for _, p in ipairs(net.cameras) do cams[hash(p)] = p end
				for _, p in ipairs(net.wires) do wires[hash(p)] = p end
			end
		end
	end
	local list = {}
	for _, p in pairs(cams) do list[#list + 1] = p end
	table.sort(list, function(a, b)
		local da, db = vector.distance(g.origin, a), vector.distance(g.origin, b)
		if da ~= db then return da < db end
		return hash(a) < hash(b)
	end)
	return list, wires
end
redalert.monitor_cameras = function(pos) return (lines_of(screen_of(pos))) end

-- A screen shows the camera chosen in its window, and a camera is on one screen only. The screen keeps the choice (meta "cam"
-- of its origin) and the camera points back (meta "screen"); the claim holds only while both still say so, so nothing needs
-- cleaning up when a block is dug.
local function chosen(g) return core.string_to_pos(core.get_meta(g.origin):get_string("cam")) end
local function release(g) core.get_meta(g.origin):set_string("cam", "") end

-- the origin of another switched-on screen that shows this camera, or nil
local function taken_by(g, campos)
	core.load_area(campos)
	local p = core.string_to_pos(core.get_meta(campos):get_string("screen"))
	if not p or vector.equals(p, g.origin) then return nil end
	core.load_area(p)
	if not is_origin(core.get_node(p).name) then return nil end
	local other = screen_of(p)
	if not is_on(other) then return nil end
	local c = chosen(other)
	if not (c and vector.equals(c, campos)) then return nil end
	for _, q in ipairs((lines_of(other))) do
		if vector.equals(q, campos) then return p end
	end
end

local function claim(g, campos)
	local cam, screen = core.pos_to_string(campos), core.pos_to_string(g.origin)
	local mine, theirs = core.get_meta(g.origin), core.get_meta(campos)
	if mine:get_string("cam") ~= cam then mine:set_string("cam", cam) end
	if theirs:get_string("screen") ~= screen then theirs:set_string("screen", screen) end
end

local function scan(g)
	local cams, wires = lines_of(g)
	local want, cam = chosen(g), nil
	for _, p in ipairs(cams) do if want and vector.equals(p, want) then cam = p end end
	if cam and is_on(g) then
		if taken_by(g, cam) then release(g); cam = nil else claim(g, cam) end
	end
	local s = { cams = cams, wires = wires, cam = cam }
	scans[hash(g.origin)] = s
	return s
end

C.lines_of, C.release, C.taken_by, C.claim, C.scan =
	lines_of, release, taken_by, claim, scan
