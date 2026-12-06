-- Dungeon layouts and the builder. The castle (and the types built on grid_layout): ONE linear path of rooms joined by corridors (no branches,
-- no choices). The start room is at the west edge, the boss room at the end of the path. Layout is random from a seed (PcgRandom): a random
-- self-avoiding walk over the 6 x 5 grid; some cells on the path are corridor-only "halls" (longer hallways between rooms). Rooms get different
-- sizes, lanterns light everything.
-- dungeoneer.layout(seed, tier, type) -> pure data (offsets from the slot corner); dungeoneer.build(minp, maxp, layout, cb) writes it.
local GX, GZ, PITCH = 6, 5, 25        -- 6 x 5 cells of 25 nodes = 150 x 125 nodes (a slot is 160 x 80 x 160)
local MARGIN = 5
local FLOOR_Y = 16                    -- offset of the floor top above the slot bottom
local ROOM_H = 9                      -- interior height of a room (r.h overrides it: the sunken tower hall is taller)
local function rh(r) return r.h or ROOM_H end
local COR_H, COR_HALF = 4, 1          -- corridor interior height, half width (3 wide)
local LEVEL_H = 12                  -- height of one level (a ramp drops/climbs this much over 12 nodes)

dungeoneer.slot_size = { x = 160, y = 80, z = 160 }

-- LAYOUT CONTRACT (every type's layout function returns this; the shared builder and the rest of the mod rely on it):
--   rooms = list of { cx, cz, y0, hs, kind ("start"|"room"|"boss"), type (room type name or nil), index }   (square rooms; room decorators use cx/cz/y0/hs)
--   halls = list of corridor-only cells (may be empty); edges/path = used by the shape's own carve function
--   start, boss (rooms), start_pos, boss_pos {x,y,z}, exits = { start, boss } portal ring spots, chest {x,y,z}, side_rooms (rooms that get a side chest)
--   shape = name of the carve function in dungeoneer.shapes ("grid" = the castle grid of rooms and corridors)
-- A new dungeon type = a function in dungeoneer.layouts[type] + (if it needs another way to carve) a function in dungeoneer.shapes[shape].
dungeoneer.layouts = {}
-- the hexagon of a room of half size hs: |dx| + 0.55 |dz| <= hs (pointed along x; the door bands |d| <= 1 are inside); margin = nodes kept free of the wall
function dungeoneer.hex_outside(hs, dx, dz, margin) return math.abs(dx) + 0.55 * math.abs(dz) > hs - (margin or 0) end
dungeoneer.dress = {} -- per-type dressing passes (name = layout.dress): function(ctx, layout, c, cor_half, cor_h) after the room decorations
dungeoneer.shapes = {}
function dungeoneer.layout(seed, tier, type_)
	return (dungeoneer.layouts[type_] or dungeoneer.layouts.castle)(seed, tier)
end

-- opts.levels (default 1): number of levels (max 5, a slot is 80 high); opts.up: levels climb instead of descend. Level changes happen on the edge
-- that leaves a forced hall cell (a ramp, see edge_col); the start room is on the top (descent) or bottom (climb) level and the boss on the last.
local function grid_layout(seed, tier, opts)
	opts = opts or {}
	local levels = math.max(1, math.min(5, opts.levels or dungeoneer.force_levels or 1))
	local rng = PcgRandom(seed)
	local function rnd(a, b) return rng:next(a, b) end
	local start_row = rnd(0, GZ - 1)
	local grid = {}
	for c = 0, GX - 1 do
		grid[c] = {}
		for r = 0, GZ - 1 do
			grid[c][r] = { col = c, row = r, cx = MARGIN + c * PITCH + 12, cz = MARGIN + r * PITCH + 12, y0 = FLOOR_Y }
		end
	end
	-- ONE path: a random self-avoiding walk from the start cell (west column) to a cell in the east column, at least MIN_PATH cells long
	-- (randomized depth-first search with a step limit; the minimum is lowered if the limit is hit). The boss room is the end of the path.
	local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
	local path
	local want = (({ 12, 14, 16, 18, 20, 22 })[tier] or 16) + (opts.extra_len or 0) -- a longer walk with the tier (falls back when the search cannot find one)
	local fallbacks = opts.extra_len and { want, want - 3, want - 6, want - 9, 10, 2 } or { want, math.max(10, want - 3), 10, 2 } -- (the longer chain only for opts.extra_len: castle layouts of existing runs must not change)
	for _, minlen in ipairs(fallbacks) do
		local steps, used, cur = 0, {}, { grid[0][start_row] }
		used[cur[1]] = true
		local function walk()
			local last = cur[#cur]
			if last.col == GX - 1 and #cur >= minlen then return true end
			steps = steps + 1
			if steps > 4000 then return false end
			local opts = {}
			for _, d in ipairs(DIRS) do
				local n = grid[last.col + d[1]] and grid[last.col + d[1]][last.row + d[2]]
				if n and not used[n] then opts[#opts + 1] = n end
			end
			for i = #opts, 2, -1 do local j = rnd(1, i); opts[i], opts[j] = opts[j], opts[i] end
			for _, n in ipairs(opts) do
				used[n] = true; cur[#cur + 1] = n
				if walk() then return true end
				cur[#cur] = nil; used[n] = nil
				if steps > 4000 then return false end
			end
			return false
		end
		if walk() then path = cur break end
	end
	local rooms, edges, halls = {}, {}, {}
	local n = #path
	-- level changes: levels-1 forced halls, spread evenly along the path (never the start or the boss: a hall needs a next cell)
	local forced = {}
	for k = 1, levels - 1 do
		local i = math.max(2, math.min(n - 1, math.floor(k * n / levels + 0.5)))
		while forced[i] and i > 2 do i = i - 1 end
		forced[i] = true
	end
	local lvl = 0
	local prev_hall = false
	for i, cell in ipairs(path) do
		cell.y0 = FLOOR_Y + (opts.up and lvl or (levels - 1 - lvl)) * LEVEL_H
		if i == 1 then cell.kind, cell.hs = "start", 6
		elseif i == n then cell.kind, cell.hs = "boss", 10
		elseif forced[i] then cell.kind = "hall"; lvl = lvl + 1 -- cells after it are one level further
		elseif not prev_hall and not forced[i + 1] and rnd(1, 100) <= 30 then cell.kind = "hall" -- corridor-only cell (a longer hallway between two rooms, with a bend or straight)
		else cell.kind, cell.hs = "room", rnd(4, 7) end
		prev_hall = cell.kind == "hall"
		cell.index = i
		cell.level = lvl -- 0 = the first level walked (the top of a descent, the bottom of a climb); a hall counts as the level it ends
		if cell.kind == "hall" then halls[#halls + 1] = cell else rooms[#rooms + 1] = cell end
		if i > 1 then edges[#edges + 1] = { path[i - 1], cell } end
	end
	for _, r in ipairs(rooms) do
		if r.kind == "room" then r.type = dungeoneer.force_type or (opts.pick and opts.pick(r, n, rnd)) or dungeoneer.pick_room_type(r.index - 1, n, rnd) end
	end
	local start, boss = path[1], path[n]
	-- 1-3 side chests (standard loot) in ordinary rooms of the path; the exact corner is picked when the room is built (a free floor cell)
	local ordinary = {}
	for _, r in ipairs(rooms) do if r.kind == "room" then ordinary[#ordinary + 1] = r end end
	local side_rooms = {}
	for _ = 1, math.min(rnd(1, 3), #ordinary) do
		local i = rnd(1, #ordinary)
		side_rooms[#side_rooms + 1] = ordinary[i]; table.remove(ordinary, i)
	end
	-- exit portals (opening lower corner, plane x/y): in the start and boss rooms, off the corridor mouths (which sit at cx-1..cx+1)
	local function exit_of(r) return { x = r.cx + 3, y = r.y0, z = r.cz + r.hs - 1 } end
	local chest = { x = boss.cx - boss.hs + 1, y = boss.y0, z = boss.cz - boss.hs + 1 } -- north-west corner of the boss room
	if opts.hex then -- hexagonal chambers: the corners are solid, so the portal ring stands in the middle of the room and the chest inside the hexagon
		exit_of = function(r) return { x = r.cx + 1, y = r.y0, z = r.cz + 3 } end
		chest = { x = boss.cx - 3, y = boss.y0, z = boss.cz - (boss.hs - 3) }
		for _, r in ipairs(rooms) do r.hex = true end
	end
	if opts.wind then -- windy hallways: every corridor is an S-curve (sideways shift up to 3 nodes), some carry a lava river in the middle
		for _, e in ipairs(edges) do
			e.wind = (rnd(0, 1) == 0 and -1 or 1) * rnd(2, 3)
			e.lava = opts.lava ~= false and rnd(1, 100) <= 35
		end
	end
	return { wind = opts.wind, hex = opts.hex, cor_half = opts.cor_half, cor_h = opts.cor_h, dress = opts.dress, shape = "grid", seed = seed, tier = tier, rooms = rooms, halls = halls, path = path, side_rooms = side_rooms, edges = edges, start = start, boss = boss,
		start_pos = { x = start.cx, y = start.y0, z = start.cz }, boss_pos = { x = boss.cx, y = boss.y0, z = boss.cz },
		exits = { start = exit_of(start), boss = exit_of(boss) },
		chest = chest }
end

dungeoneer.layouts.castle = function(seed, tier) return grid_layout(seed, tier) end
dungeoneer.grid_layout = grid_layout

-- Forge: a nether-like fortress: hexagonal chambers (the room's square with solid corners), windy S-curve hallways (some with a lava river in the
-- middle lane), 3 levels going DOWN (the nether is below). Lava rooms deeper in; the boss hall has four lava wells.
local FORGE_POOLS = {
	[0] = { "pillars", "barracks", "pit", "pillars", "prison" },
	{ "lava", "barracks", "pillars", "prison", "throne", "pit" },
	{ "lava", "throne", "lava", "pit", "crypt" },
}
dungeoneer.layouts.forge = function(seed, tier)
	local l = grid_layout(seed, tier, { hex = true, wind = true, levels = 3, pick = function(r, n, rnd) local pool = FORGE_POOLS[r.level] or FORGE_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.boss.type = "forge_hall"
	return l
end

-- Catacombs: a MAZE. Every cell of the 6 x 5 grid is a chamber (a perfect maze = a spanning tree: no loops, many dead ends); the start is on the west
-- edge, the boss in the cell farthest from it (by walking distance). Side chests (up to 4) sit in dead ends. layout.path = the solution; layout.dead_ends.
local CATA_POOL = { "crypt", "ossuary", "crypt", "pillars", "ossuary", "prison", "spiders", "barracks" }
dungeoneer.layouts.catacombs = function(seed, tier)
	local rng = PcgRandom(seed)
	local function rnd(a, b) return rng:next(a, b) end
	local grid = {}
	for c = 0, GX - 1 do
		grid[c] = {}
		for r = 0, GZ - 1 do grid[c][r] = { col = c, row = r, cx = MARGIN + c * PITCH + 12, cz = MARGIN + r * PITCH + 12, y0 = FLOOR_Y, nbrs = {} } end
	end
	local start = grid[0][rnd(0, GZ - 1)]
	local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
	local seen, stack, edges = { [start] = true }, { start }, {}
	while #stack > 0 do -- growing-tree maze: usually extend the newest cell (long winding runs), 45% of the time a random older one (branches and dead ends)
		local idx = rnd(1, 100) <= 45 and rnd(1, #stack) or #stack
		local cur = stack[idx]
		local opts = {}
		for _, d in ipairs(DIRS) do
			local n = grid[cur.col + d[1]] and grid[cur.col + d[1]][cur.row + d[2]]
			if n and not seen[n] then opts[#opts + 1] = n end
		end
		if #opts == 0 then table.remove(stack, idx)
		else
			local n = opts[rnd(1, #opts)]
			seen[n] = true; stack[#stack + 1] = n
			edges[#edges + 1] = { cur, n }; cur.nbrs[#cur.nbrs + 1] = n; n.nbrs[#n.nbrs + 1] = cur; n.parent = cur
		end
	end
	-- walking distance from the start (the tree: follow parents)
	local function depth(c) local d = 0; while c.parent do c = c.parent; d = d + 1 end return d end
	local all = {}
	for c = 0, GX - 1 do for r = 0, GZ - 1 do all[#all + 1] = grid[c][r] end end
	local boss = start
	local best = -1
	for _, c in ipairs(all) do c.depth = depth(c); if c.depth > best then best = c.depth; boss = c end end
	local path = {}
	do local c = boss; while c do table.insert(path, 1, c); c = c.parent end end
	local rooms, dead = {}, {}
	for _, c in ipairs(all) do
		if c == start then c.kind, c.hs = "start", 6
		elseif c == boss then c.kind, c.hs = "boss", 8
		else c.kind, c.hs = "room", rnd(4, 6); c.type = dungeoneer.force_type or CATA_POOL[rnd(1, #CATA_POOL)] end
		c.index = c.depth + 1
		rooms[#rooms + 1] = c
		if #c.nbrs == 1 and c ~= start and c ~= boss then dead[#dead + 1] = c end
	end
	boss.type = "tomb_hall"
	local side = {}
	for _ = 1, math.min(4, #dead) do local i = rnd(1, #dead); side[#side + 1] = dead[i]; table.remove(dead, i) end
	local function exit_of(r) return { x = r.cx + 3, y = r.y0, z = r.cz + r.hs - 1 } end
	return { dim = true, mob_factor = 0.45, dress = "catacombs", shape = "grid", seed = seed, tier = tier, rooms = rooms, halls = {}, path = path, side_rooms = side, edges = edges, start = start, boss = boss,
		dead_ends = dead, start_pos = { x = start.cx, y = start.y0, z = start.cz }, boss_pos = { x = boss.cx, y = boss.y0, z = boss.cz },
		exits = { start = exit_of(start), boss = exit_of(boss) },
		chest = { x = boss.cx - boss.hs + 1, y = boss.y0, z = boss.cz - boss.hs + 1 } }
end
-- Storm Citadel: a climb through 5 levels (entrance at the bottom, boss on top); chasm rooms (falls!) get commoner higher up
local STORM_POOLS = {
	[0] = { "pillars", "barracks", "library", "pit", "pillars" },
	{ "chasm", "pillars", "barracks", "prison", "library" },
	{ "chasm", "crypt", "library", "pit", "prison", "chasm" },
	{ "chasm", "spiders", "prison", "barracks", "chasm" },
	{ "chasm", "throne", "crypt", "chasm", "prison" },
}
dungeoneer.layouts.storm = function(seed, tier)
	local l = grid_layout(seed, tier, { levels = 5, up = true, pick = function(r, n, rnd) local pool = STORM_POOLS[r.level] or STORM_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.start.type, l.start.h = "tower_hall", 14   -- the foot of the citadel: the same tall hall as the sunken tower
	l.boss.type = "storm_hall"
	return l
end
-- Overgrown Ruin: a long ruined city on one level: wide streets (5 wide, 6 high), plazas, gardens, root halls, moss, vines and shafts of light (dress.lua)
local OVERGROWN_POOLS = {
	{ "pillars", "garden", "pillars", "library", "garden" },
	{ "garden", "plaza", "root_hall", "pillars", "barracks", "crypt", "spiders", "pit" },
	{ "root_hall", "plaza", "garden", "spiders", "prison", "pit", "crypt", "root_hall" },
}
dungeoneer.layouts.overgrown = function(seed, tier)
	local l = grid_layout(seed, tier, { cor_half = 2, cor_h = 6, extra_len = 5, dress = "overgrown", pick = function(r, n, rnd)
		local pool = OVERGROWN_POOLS[math.min(#OVERGROWN_POOLS, 1 + math.floor((r.index - 1) * #OVERGROWN_POOLS / math.max(1, n - 1)))] or OVERGROWN_POOLS[1]
		return pool[rnd(1, #pool)]
	end })
	l.boss.type = "root_hall"
	return l
end
-- Sunken Temple: a descent through 5 levels; deeper levels get wetter rooms (pools, waterfalls, flooded basins), never flooded levels
local SUNKEN_POOLS = {
	[0] = { "pillars", "library", "barracks", "pool", "pillars" },
	{ "pool", "barracks", "pillars", "waterfall", "crypt", "library" },
	{ "waterfall", "pool", "prison", "pit", "barracks", "flooded" },
	{ "flooded", "waterfall", "pool", "crypt", "spiders", "prison" },
	{ "flooded", "pool", "waterfall", "throne", "flooded" },
}
dungeoneer.layouts.sunken = function(seed, tier)
	local l = grid_layout(seed, tier, { levels = 5, dress = "sunken", pick = function(r, n, rnd) local pool = SUNKEN_POOLS[r.level] or SUNKEN_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.start.type, l.start.h = "tower_hall", 14   -- the way in: a tall hall (the top of the sunken tower); the boss hall is a flooded temple
	l.boss.type = "sunken_hall"
	return l
end

-- Abandoned Mine: a descent through 4 levels (ramps = the mine shafts), winding tunnels (no lava), cavern rooms, timber supports and ore veins (dress 'mine')
local MINE_POOLS = {
	[0] = { "cavern", "pillars", "cavern", "barracks", "ore_room" },
	{ "cavern", "ore_room", "chasm", "library", "cavern" },
	{ "cavern", "ore_room", "spiders", "chasm", "pit", "cavern" },
	{ "cavern", "ore_room", "crypt", "spiders", "cavern" },
}
dungeoneer.layouts.mine = function(seed, tier)
	local l = grid_layout(seed, tier, { levels = 4, wind = true, lava = false, dress = "mine", pick = function(r, n, rnd) local pool = MINE_POOLS[r.level] or MINE_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.boss.type = "mine_hall"
	return l
end

-- Sand Tomb: a climb through 4 levels inside the pyramid (start at the bottom, the burial chamber on top); sarcophagus halls and carved walls (dress 'sand')
local SAND_POOLS = {
	[0] = { "pillars", "barracks", "crypt", "pillars", "library" },
	{ "crypt", "sand_hall", "trap_hall", "pillars", "spiders" },
	{ "sand_hall", "trap_hall", "prison", "pit", "spiders" },
	{ "sand_hall", "trap_hall", "throne", "spiders", "trap_hall" },
}
dungeoneer.layouts.sand = function(seed, tier)
	local l = grid_layout(seed, tier, { levels = 4, up = true, dress = "sand", pick = function(r, n, rnd) local pool = SAND_POOLS[r.level] or SAND_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.boss.type = "burial_hall"
	return l
end
-- Ice Fortress: a glacier fortress: wide frozen halls (5 wide), 2 levels down, ice-pillar caverns and slippery rinks (dress 'ice')
local ICE_POOLS = {
	[0] = { "ice_cavern", "pillars", "rink", "ice_cavern", "barracks" },
	{ "rink", "ice_cavern", "library", "prison", "rink", "pit" },
}
dungeoneer.layouts.ice = function(seed, tier)
	local l = grid_layout(seed, tier, { levels = 2, cor_half = 2, cor_h = 6, dress = "ice", pick = function(r, n, rnd) local pool = ICE_POOLS[r.level] or ICE_POOLS[0]; return pool[rnd(1, #pool)] end })
	l.boss.type = "ice_hall"
	return l
end

-- One cross-section of the corridor of edge e at distance t from the centre of its first cell (t = 0..PITCH between the two centres): returns the
-- rectangle x1,z1,x2,z2 (half width h) and the floor-top y. Edges between cells of different y0 are RAMPS: flat for 3 nodes, then 1 node of height
-- per node of length (45 degrees, full-block steps a player or mob can jump), then flat again.
local RAMP_START = 3
local function edge_col(e, t, h)
	local a, b = e[1], e[2]
	local dx, dz = 0, 0
	if a.col == b.col then dz = b.cz > a.cz and 1 or -1 else dx = b.cx > a.cx and 1 or -1 end
	local d = a.y0 - b.y0
	local y = a.y0 - (d > 0 and 1 or -1) * (d == 0 and 0 or math.max(0, math.min(t - RAMP_START, math.abs(d))))
	local x, z = a.cx + dx * t, a.cz + dz * t
	if e.wind then -- S-curve between the two rooms' walls (flat at the doors: a hexagon's door is only 1-3 wide); the amplitude shrinks on short stretches
		local from, to = (a.hs or 0) + 3, PITCH - (b.hs or 0) - 3
		local len = to - from
		local amp = math.min(math.abs(e.wind), math.floor(len / 3))
		if len > 0 and amp > 0 and t > from and t < to then
			local off = math.floor((e.wind > 0 and 1 or -1) * amp * math.sin(2 * math.pi * (t - from) / len) + 0.5)
			if dz ~= 0 then x = x + off else z = z + off end
		end
	end
	if dz ~= 0 then return x - h, z, x + h, z, y end
	return x, z - h, x, z + h, y
end

dungeoneer.edge_col = edge_col
-- Shape "grid": rooms joined by straight corridors on the cell grid (castle). ctx = fill/set/ids from dungeoneer.build.
function dungeoneer.shapes.grid(ctx, layout)
	local fill, set, BRICK, FLOOR, LANTERN, AIR = ctx.fill, ctx.set, ctx.BRICK, ctx.FLOOR, ctx.LANTERN, ctx.AIR
	local COR_HALF, COR_H = layout.cor_half or COR_HALF, layout.cor_h or COR_H -- streets (overgrown) are wider and higher than corridors
	-- 1. shells (bricks), floor layer included; 2. interiors carved after all shells are in
	for _, r in ipairs(layout.rooms) do
		fill(r.cx - r.hs - 1, r.y0 - 1, r.cz - r.hs - 1, r.cx + r.hs + 1, r.y0 + rh(r), r.cz + r.hs + 1, BRICK)
	end
	for _, e in ipairs(layout.edges) do -- corridor shells, column by column (ramps change y); shell reaches 2 past the ends: closes the outer corner of a bend
		for t = -2, PITCH + 2 do
			for dt = (e.wind and -1 or 0), (e.wind and 1 or 0) do -- windy edges: also the neighbours' shells, a sideways shift of 2 per node leaves gaps otherwise
				local x1, z1, x2, z2, y = edge_col(e, t + dt, COR_HALF + 1); fill(x1, y - 1, z1, x2, y + COR_H, z2, BRICK)
			end
		end
	end
	for _, r in ipairs(layout.rooms) do
		fill(r.cx - r.hs, r.y0, r.cz - r.hs, r.cx + r.hs, r.y0 + rh(r) - 1, r.cz + r.hs, AIR)
	end
	for _, e in ipairs(layout.edges) do
		for t = 0, PITCH do local x1, z1, x2, z2, y = edge_col(e, t, COR_HALF); fill(x1, y, z1, x2, y + COR_H - 1, z2, AIR) end
	end
	-- 3. floor (inside rooms and corridors) and lanterns
	for _, r in ipairs(layout.rooms) do
		fill(r.cx - r.hs, r.y0 - 1, r.cz - r.hs, r.cx + r.hs, r.y0 - 1, r.cz + r.hs, FLOOR)
		local d = r.hs - 1
		local spots = { { -d, -d }, { d, -d }, { -d, d }, { d, d }, { 0, 0 } }
		if layout.hex then local h2 = math.floor(r.hs / 2); spots = { { 0, 0 }, { -(r.hs - 2), 0 }, { r.hs - 2, 0 }, { 0, -(r.hs - 2) }, { 0, r.hs - 2 }, { -h2, -h2 }, { h2, -h2 }, { -h2, h2 }, { h2, h2 } } end
		for _, p in ipairs(spots) do set(r.cx + p[1], r.y0 + rh(r) - 1, r.cz + p[2], LANTERN) end
		-- wall lanterns (a glowing block in each wall at head height, two per wall, off the doors): the ceiling lights alone left big rooms dark
		local o = math.max(3, math.floor(r.hs / 2) + 1)
		for _, sg in ipairs((layout.dim or layout.hex) and {} or { -1, 1 }) do
			set(r.cx + sg * o, r.y0 + 3, r.cz - r.hs - 1, LANTERN); set(r.cx + sg * o, r.y0 + 3, r.cz + r.hs + 1, LANTERN)
			set(r.cx - r.hs - 1, r.y0 + 3, r.cz + sg * o, LANTERN); set(r.cx + r.hs + 1, r.y0 + 3, r.cz + sg * o, LANTERN)
		end
	end
	for _, e in ipairs(layout.edges) do
		for t = 0, PITCH do
			local x1, z1, x2, z2, y = edge_col(e, t, COR_HALF); fill(x1, y - 1, z1, x2, y - 1, z2, FLOOR)
			if e.lava and t >= 6 and t <= 19 then -- a lava river down the middle lane (the floor below it keeps it in; the ends stay dry)
				local mx, mz = math.floor((x1 + x2) / 2), math.floor((z1 + z2) / 2)
				set(mx, y - 2, mz, FLOOR); set(mx, y - 1, mz, core.get_content_id("mcl_core:lava_source"))
			end
			if (t == 12 and layout.dim) or (t == 8 or t == 16) and not layout.dim then set(math.floor((x1 + x2) / 2), y + COR_H - 1, math.floor((z1 + z2) / 2), LANTERN) end
		end
	end
	-- 3b. room types: decorations (c.box takes offsets from the room centre: x/z from the middle, y from the floor top)
	local cid = core.get_content_id
	local c = { BRICK = BRICK, FLOOR = FLOOR, LANTERN = LANTERN, AIR = AIR, WATER = cid("mcl_core:water_source"), LAVA = cid("mcl_core:lava_source"), WEB = cid("mcl_core:cobweb"),
		MOSS = cid("dungeoneer:moss"), BONES = cid("dungeoneer:bones"), ROOT = cid("dungeoneer:root"), GROWTH = cid("dungeoneer:overgrowth"), BOOKS = cid("dungeoneer:bookshelf"), BUNK = cid("dungeoneer:bunk"), BARS = cid("dungeoneer:bars"), TOMB = cid("dungeoneer:sarcophagus"), TIMBER = cid("dungeoneer:timber"), SAND = cid("dungeoneer:sand"), PRISM = cid("dungeoneer:prismarine"), SEAWEED = cid("dungeoneer:seaweed"), RAIL = cid("dungeoneer:rail"), SPIKES = cid("dungeoneer:spikes"), CARVED = cid("dungeoneer:carved"), ICE = cid("dungeoneer:ice"), BLUEICE = cid("dungeoneer:blue_ice"), SNOW = cid("dungeoneer:snow"), PLANK = cid("dungeoneer:plank"),
		ORE = { coal = cid("dungeoneer:ore_coal"), iron = cid("dungeoneer:ore_iron"), gold = cid("dungeoneer:ore_gold"), diamond = cid("dungeoneer:ore_diamond") } }
	function c.wake(r, x, y, z) ctx.wakes[#ctx.wakes + 1] = vector.new(ctx.ox + r.cx + x, ctx.oy + r.y0 + y, ctx.oz + r.cz + z) end
	function c.box(r, x1, y1, z1, x2, y2, z2, id) fill(r.cx + x1, r.y0 + y1, r.cz + z1, r.cx + x2, r.y0 + y2, r.cz + z2, id) end
	for _, r in ipairs(layout.rooms) do
		local t = r.type and dungeoneer.room_types[r.type]
		if t then t.decorate(c, r) end
	end
	if layout.hex then -- hexagonal chambers: everything outside the hexagon inside the room's square becomes solid again (after the decorations)
		for _, r in ipairs(layout.rooms) do
			for x = -r.hs, r.hs do for z = -r.hs, r.hs do
				if dungeoneer.hex_outside(r.hs, x, z, 0) then fill(r.cx + x, r.y0 - 4, r.cz + z, r.cx + x, r.y0 + rh(r), r.cz + z, BRICK) end
			end end
		end
	end
	if layout.wind then -- windy hallways with ramps: seal by rule instead of by geometry: every void node touching an air node becomes brick
		local VOID = core.get_content_id("mcl_core:void")
		local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
		local ys, zs = area.ystride, area.zstride
		for z = 1, dungeoneer.slot_size.z - 2 do for y = 1, dungeoneer.slot_size.y - 2 do
			local base = area:index(ox, oy + y, oz + z)
			for x = 1, dungeoneer.slot_size.x - 2 do
				local i = base + x
				if data[i] == AIR then
					if data[i - 1] == VOID then data[i - 1] = BRICK end
					if data[i + 1] == VOID then data[i + 1] = BRICK end
					if data[i - ys] == VOID then data[i - ys] = BRICK end
					if data[i + ys] == VOID then data[i + ys] = BRICK end
					if data[i - zs] == VOID then data[i - zs] = BRICK end
					if data[i + zs] == VOID then data[i + zs] = BRICK end
				end
			end
		end end
	end
	if layout.dress and dungeoneer.dress[layout.dress] then dungeoneer.dress[layout.dress](ctx, layout, c, COR_HALF, COR_H) end
end

-- Writes the layout into the slot (emerges it first). cb(true) when done.
function dungeoneer.build(minp, maxp, layout, cb)
	core.emerge_area(minp, maxp, function(_, _, remaining)
		if remaining > 0 then return end
		local vm = core.get_voxel_manip(minp, maxp)
		local emin, emax = vm:get_emerged_area()
		local area = VoxelArea:new{ MinEdge = emin, MaxEdge = emax }
		local data = vm:get_data()
		local nb, nf, nl = dungeoneer.palette(layout.type)
		local BRICK, FLOOR, LANTERN = core.get_content_id(nb), core.get_content_id(nf), core.get_content_id(nl)
		local AIR = core.CONTENT_AIR
		local ox, oy, oz = minp.x, minp.y, minp.z
		local function fill(x1, y1, z1, x2, y2, z2, id)
			for z = oz + z1, oz + z2 do for y = oy + y1, oy + y2 do
				local i = area:index(ox + x1, y, z)
				for x = ox + x1, ox + x2 do data[i] = id; i = i + 1 end
			end end
		end
		local function set(x, y, z, id) data[area:index(ox + x, oy + y, oz + z)] = id end
		local wakes = {} -- water sources that must start flowing (voxel manip writes do not trigger the liquid update)
		local ctx = { wakes = wakes, data = data, area = area, ox = ox, oy = oy, oz = oz, fill = fill, set = set, BRICK = BRICK, FLOOR = FLOOR, LANTERN = LANTERN, AIR = AIR }
		dungeoneer.shapes[layout.shape or "grid"](ctx, layout)
		-- exit portal rings (unbreakable bricks; the opening is lit by runs.lua after the build)
		for _, e in pairs(layout.exits) do
			for i = -1, 2 do for j = -1, 2 do
				local corner = (i == -1 or i == 2) and (j == -1 or j == 2)
				local opening = i >= 0 and i <= 1 and j >= 0 and j <= 1
				if not corner and not opening then set(e.x + i, e.y + j, e.z, BRICK) end
			end end
		end
		set(layout.chest.x, layout.chest.y, layout.chest.z, core.get_content_id("dungeoneer:chest"))
		-- side chests: the first corner of the room with a free floor cell (decorations may have taken some)
		local SIDE = core.get_content_id("dungeoneer:side_chest")
		for _, r in ipairs(layout.side_rooms) do
			local d = r.hs - 1
			local spots = { { -d, -d }, { d, d }, { -d, d }, { d, -d } }
			for k = 2, d do for _, sg in ipairs({ { -1, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 } }) do -- then along the walls, off the door axes
				spots[#spots + 1] = { sg[1] * d, sg[2] * k }; spots[#spots + 1] = { sg[1] * k, sg[2] * d }
			end end
			for _, cc in ipairs(spots) do
				local x, z = r.cx + cc[1], r.cz + cc[2]
				if data[area:index(ox + x, oy + r.y0, oz + z)] == AIR and data[area:index(ox + x, oy + r.y0 - 1, oz + z)] == FLOOR
					and data[area:index(ox + x, oy + r.y0 + 1, oz + z)] == AIR then
					set(x, r.y0, z, SIDE); break
				end
			end
		end
		vm:set_data(data)
		vm:write_to_map(true) -- light is recalculated by the engine for blocks written this way
		-- Night vision (Mineclonia's effect) works by raising the day/night ratio, which only brightens the DAY light bank, and a closed dungeon
		-- has no sunlight: both banks are the same, so the effect did nothing here. Give every interior air node a day bank of 14 (below the 15
		-- of direct sun, so nothing burns); with the dungeon's ratio of 0 nothing changes, and a player with night vision gets a raised ratio
		-- (multiversatile look.night_vision_ratio) that blends in the day bank = a brighter dungeon.
		local vm2 = core.get_voxel_manip(minp, maxp)
		local ld, cd = vm2:get_light_data(), vm2:get_data()
		local bor, band = bit.bor, bit.band
		for i = 1, #cd do
			if cd[i] == AIR then ld[i] = bor(band(ld[i], 0xF0), 14) end
		end
		vm2:set_light_data(ld)
		vm2:write_to_map(false)
		for _, p in ipairs(wakes) do core.transforming_liquid_add(p) end
		if cb then cb(true) end
	end)
end
