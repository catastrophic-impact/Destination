-- Room types of the castle dungeon. Every ordinary room gets one type (picked from the room's distance from the start: easy rooms early, hard
-- ones near the boss). A type has: decorate(c, r) = writes its blocks (c = build context, see generator.lua), free(dx, dz, hs) = where a
-- monster may stand (offsets from the room centre), count = pack size factor, kinds(tier) = monster kinds (nil = the tier's normal kinds),
-- fixed(r, tier) = extra monsters at fixed spots { {dx, dz, kind}, ... }. The four doors of a room are the axis lines |dx| <= 1 / |dz| <= 1:
-- every type keeps them open so all rooms stay connected. Loot never lies around in rooms: only the boss chest and mob drops give loot.
local T = {}
dungeoneer.room_types = T

local function strongest(tier) return dungeoneer.kinds_for(tier)[#dungeoneer.kinds_for(tier)] end
local function on_axis(x, z) return math.abs(x) <= 1 or math.abs(z) <= 1 end

-- a basin (sunk 3 deep, ring walkway 2 wide around it, bridges along both axes): dig_basin clears it, the type fills it
local function basin_inside(hs, x, z) return math.abs(x) <= hs - 2 and math.abs(z) <= hs - 2 and not on_axis(x, z) end
local function dig_basin(c, r)
	local m = r.hs - 2
	c.box(r, -r.hs, -4, -r.hs, r.hs, -1, r.hs, c.FLOOR) -- solid under the whole room down to y0-4
	c.box(r, -m, -3, -m, m, -1, m, c.AIR)
	c.box(r, -1, -1, -m, 1, -1, m, c.FLOOR); c.box(r, -m, -1, -1, m, -1, 1, c.FLOOR) -- the bridges, flush with the walkway
	return m
end

T.pillars = {
	free = function(x, z) return not (math.abs(x) % 2 == 0 and math.abs(z) % 2 == 0 and not on_axis(x, z)) end,
	count = 1.2,
	decorate = function(c, r)
		for x = -r.hs + 1, r.hs - 1 do for z = -r.hs + 1, r.hs - 1 do
			if not on_axis(x, z) and x % 2 == 0 and z % 2 == 0 then c.box(r, x, 0, z, x, 8, z, c.BRICK) end
		end end
	end,
}

T.pit = {
	free = function(x, z, hs) return not basin_inside(hs, x, z) end,
	decorate = function(c, r)
		local m = dig_basin(c, r)
		-- each quarter has two steps up to the bridge
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, sx * 2, -3, sz * 2, sx * 2, -2, sz * 2, c.FLOOR)
			if m >= 3 then c.box(r, sx * 3, -3, sz * 2, sx * 3, -3, sz * 2, c.FLOOR) end
		end end
	end,
}

T.flooded = {
	free = function(x, z, hs) return not basin_inside(hs, x, z) end,
	count = 0.8,
	decorate = function(c, r)
		local m = dig_basin(c, r)
		-- water 2 deep (y0-2, y0-1 minus the bridge), islands of brick
		for x = -m, m do for z = -m, m do
			if not (math.abs(x) <= 1 or math.abs(z) <= 1) then c.box(r, x, -2, z, x, -1, z, c.WATER) end
		end end
		for _, p in ipairs({ { -3, -3 }, { 3, 3 }, { -3, 3 }, { 3, -3 } }) do
			if math.abs(p[1] + (p[1] > 0 and 1 or -1)) <= m and math.abs(p[2] + (p[2] > 0 and 1 or -1)) <= m then
				c.box(r, math.min(p[1], p[1] + (p[1] > 0 and 1 or -1)), -3, math.min(p[2], p[2] + (p[2] > 0 and 1 or -1)), math.max(p[1], p[1] + (p[1] > 0 and 1 or -1)), -1, math.max(p[2], p[2] + (p[2] > 0 and 1 or -1)), c.FLOOR)
			end
		end
	end,
}

T.lava = {
	count = 0.6,
	free = function(x, z, hs) return not basin_inside(hs, x, z) end,
	kinds = function(tier) return { strongest(tier) } end,
	fixed = function(r, tier)
		local k = strongest(tier)
		return { { 0, 0, k }, { 2, 2, k }, { -2, -2, k } }
	end,
	decorate = function(c, r)
		local m = dig_basin(c, r)
		for x = -m, m do for z = -m, m do
			if not (math.abs(x) <= 1 or math.abs(z) <= 1) then c.box(r, x, -2, z, x, -1, z, c.LAVA) end
		end end
		-- the platform in the middle: the bridge crosses the lava on both axes and meets in a 5 x 5 island
		c.box(r, -2, -3, -2, 2, -1, 2, c.FLOOR)
	end,
}

local function lib_cell(x, z, h)
	local ax, az = math.abs(x), math.abs(z)
	if ax <= 1 and az <= 1 then return false end
	if (az == h and ax > 1) or (ax == h and az > 1) then return true end
	return az == 3 and ax >= 2 and ax <= h - 2
end
T.library = {
	free = function(x, z, hs) return not lib_cell(x, z, hs) end,
	decorate = function(c, r)
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do if lib_cell(x, z, r.hs) then c.box(r, x, 0, z, x, 2, z, c.BOOKS) end end end
	end,
}

local function bunk_cell(x, z, h)
	local ax, az = math.abs(x), math.abs(z)
	return (az == 2 or az == 4) and az <= h - 1 and ax >= 2 and ax <= h and (ax - 2) % 3 < 2
end
T.barracks = {
	count = 1.6,
	free = function(x, z, hs) return not bunk_cell(x, z, hs) end,
	decorate = function(c, r)
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do if bunk_cell(x, z, r.hs) then c.box(r, x, 0, z, x, 0, z, c.BUNK) end end end
	end,
}

-- cells along the north and south walls: dividers of brick, bars across the front with a one-node gap, a monster inside each
T.prison = {
	count = 0.5,
	free = function(x, z, hs) return math.abs(z) <= hs - 3 end,
	fixed = function(r, tier)
		local out, k = {}, dungeoneer.kinds_for(tier)
		for _, zs in ipairs({ -1, 1 }) do for _, xs in ipairs({ -1, 1 }) do
			for x0 = 3, r.hs - 1, 3 do out[#out + 1] = { xs * x0, zs * (r.hs - 1), k[(x0 + zs + xs) % #k + 1] } end
		end end
		return out
	end,
	decorate = function(c, r)
		local h = r.hs
		for _, zs in ipairs({ -1, 1 }) do for _, xs in ipairs({ -1, 1 }) do
			for x0 = 3, h - 1, 3 do
				local xa = xs * x0
				c.box(r, xs * (x0 - 1), 0, zs * (h - 1), xs * (x0 - 1), 3, zs * h, c.BRICK) -- divider
				c.box(r, xa, 0, zs * (h - 2), xa, 3, zs * (h - 2), c.BARS)                 -- bars; the second column stays open
			end
		end end
	end,
}

local function tomb_cell(x, z, h)
	local ax = math.abs(x)
	return math.abs(z) == 3 and ax >= 2 and ax <= h - 1 and (ax - 2) % 3 < 2
end
T.crypt = {
	count = 1.3,
	kinds = function(tier) if tier >= 3 then return { "mobs_mc:skeleton", "mobs_mc:stray" } end return { "mobs_mc:skeleton" } end,
	free = function(x, z, hs) return not tomb_cell(x, z, hs) end,
	decorate = function(c, r)
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do if tomb_cell(x, z, r.hs) then c.box(r, x, 0, z, x, 0, z, c.TOMB) end end end
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, sx * (r.hs - 1), 0, sz * (r.hs - 1), sx * (r.hs - 1), 2, sz * (r.hs - 1), c.WEB)
		end end
	end,
}

T.throne = {
	count = 0.6,
	free = function(x, z, hs) return not (z <= -hs + 2 and x >= 2) end,
	fixed = function(r, tier)
		local k = strongest(tier)
		return { { -4, -1, k }, { 4, -1, k }, { -2, 1, k }, { 2, 1, k } }
	end,
	decorate = function(c, r)
		local h = r.hs -- the dais sits in the north-east corner so the doors (axis lines) stay open
		c.box(r, 2, 0, -h, h, 0, -h + 2, c.FLOOR)        -- dais, 1 high
		c.box(r, h - 1, 1, -h, h, 1, -h + 1, c.FLOOR)    -- seat step, 2 high
		c.box(r, h, 2, -h, h, 4, -h, c.BOOKS)             -- the throne back (a shelf stack for lack of a better block)
	end,
}

T.spiders = {
	count = 1.4,
	kinds = function() return { "mobs_mc:spider" } end,
	free = function() return true end,
	decorate = function(c, r)
		local rng = PcgRandom(r.col * 977 + r.row * 131 + 5)
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do
			if not on_axis(x, z) then
				for y = 0, 3 do if rng:next(1, 100) <= 14 then c.box(r, x, y, z, x, y, z, c.WEB) end end
			end
		end end
	end,
}

-- OVERGROWN RUIN rooms
-- garden: a patch of real grass in each corner (dirt with a grass top replaced by moss blocks for the ruin look), leaves hanging from the ceiling in clumps
T.garden = {
	count = 1.1,
	free = function() return true end,
	decorate = function(c, r)
		local rng = PcgRandom(r.col * 131 + r.row * 977 + 11)
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do
			if not on_axis(x, z) then
				if rng:next(1, 100) <= 35 then c.box(r, x, -1, z, x, -1, z, c.MOSS) end
				if rng:next(1, 100) <= 6 then c.box(r, x, 7, z, x, 8, z, c.GROWTH) end
			end
		end end
	end,
}
-- root hall: thick root pillars (2 x 2, floor to ceiling) in a loose ring, overgrowth clumps in the ceiling
T.root_hall = {
	count = 1.0,
	free = function(x, z, hs) return not (math.abs(x) >= 3 and math.abs(x) <= 4 and math.abs(z) >= 3 and math.abs(z) <= 4) end,
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if r.hs >= 5 and not (r.kind == "boss" and sx == -1 and sz == -1) then c.box(r, math.min(sx * 3, sx * 4), 0, math.min(sz * 3, sz * 4), math.max(sx * 3, sx * 4), 8, math.max(sz * 3, sz * 4), c.ROOT) end
		end end
		c.box(r, -1, 7, -1, 1, 8, 1, c.GROWTH)
	end,
}

-- FORGE boss hall: four lava wells (2 x 2, floor level, solid below) at (+-4..5, +-3..4) and four basalt pillars between the wells and the walls
T.forge_hall = {
	decorate = function(c, r)
		c.box(r, -r.hs, -3, -r.hs, r.hs, -1, r.hs, c.FLOOR)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, math.min(sx * 4, sx * 5), -1, math.min(sz * 3, sz * 4), math.max(sx * 4, sx * 5), -1, math.max(sz * 3, sz * 4), c.LAVA)
			c.box(r, sx * 6, 0, sz * 2, sx * 6, 6, sz * 2, c.BRICK)
		end end
	end,
}

-- CATACOMBS rooms
-- ossuary: the walls lined 3 high with stacked bones (doors left open), a knee-high heap in each quarter
T.ossuary = {
	count = 1.2,
	kinds = function(tier) if tier >= 2 then return { "mobs_mc:skeleton", "mobs_mc:zombie", "mobs_mc:stray" } end return { "mobs_mc:skeleton", "mobs_mc:zombie" } end,
	free = function(x, z, hs) return not (math.abs(x) >= hs - 1 or math.abs(z) >= hs - 1) or on_axis(x, z) end,
	decorate = function(c, r)
		local hs = r.hs
		for i = -hs, hs do
			if math.abs(i) > 1 then
				c.box(r, i, 0, -hs, i, 2, -hs, c.BONES); c.box(r, i, 0, hs, i, 2, hs, c.BONES)
				c.box(r, -hs, 0, i, -hs, 2, i, c.BONES); c.box(r, hs, 0, i, hs, 2, i, c.BONES)
			end
		end
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do c.box(r, sx * 3, 0, sz * 3, sx * 3, 0, sz * 3, c.BONES) end end
	end,
}
-- boss hall of the catacombs: four sarcophagi and four bone pillars, the chest corner (north-west) free
T.tomb_hall = {
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, sx * 3, 0, sz * 3, sx * 3, 0, sz * 3, c.TOMB)
			if not (sx == -1 and sz == -1) then c.box(r, sx * 6, 0, sz * 6, sx * 6, 6, sz * 6, c.BONES); c.box(r, sx * 6, 7, sz * 6, sx * 6, 7, sz * 6, c.LANTERN) end
		end end
	end,
}

-- ABANDONED MINE rooms. cavern: irregular rock (stalagmites up from the floor and stalactites down from the ceiling at hashed spots, off the door axes);
-- ore_room: the walls inlaid with ore veins (the dress pass adds more everywhere); mine_hall (boss): a big cavern with four timber pillars, chest corner free
local function hash(a, b, k) return (a * 73856093 + b * 19349663 + k * 83492791) % 1000003 end
local function rock(c, r, count, boss, mat)
	for k = 1, count do
		local x = hash(r.cx, r.cz, k) % (2 * r.hs - 1) - r.hs + 1
		local z = hash(r.cz, r.cx, k + 50) % (2 * r.hs - 1) - r.hs + 1
		if not on_axis(x, z) and not (boss and x <= -r.hs + 3 and z <= -r.hs + 3) then
			local h = 2 + hash(x, z, k) % 5
			if k % 2 == 0 then c.box(r, x, 0, z, x, h - 1, z, mat or c.BRICK) else c.box(r, x, 8 - h, z, x, 8, z, mat or c.BRICK) end
		end
	end
end
T.cavern = {
	count = 1.2,
	free = function(x, z, hs) return true end,
	decorate = function(c, r) rock(c, r, r.hs * 2 + 2) end,
}
T.ore_room = {
	decorate = function(c, r)
		local ores = { c.ORE.coal, c.ORE.iron, c.ORE.gold, c.ORE.diamond }
		for i = -r.hs, r.hs do
			if math.abs(i) > 1 then
				local o = ores[1 + hash(r.cx + i, r.cz, 7) % 4]
				c.box(r, i, 0, -r.hs, i, 1, -r.hs, o); c.box(r, i, 0, r.hs, i, 1, r.hs, ores[1 + hash(r.cx, r.cz + i, 8) % 4])
				c.box(r, -r.hs, 0, i, -r.hs, 1, i, ores[1 + hash(r.cx - i, r.cz, 9) % 4]); c.box(r, r.hs, 0, i, r.hs, 1, i, ores[1 + hash(r.cx, r.cz - i, 10) % 4])
			end
		end
	end,
}
T.mine_hall = {
	decorate = function(c, r)
		rock(c, r, 8, true)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if not (sx == -1 and sz == -1) then
				c.box(r, sx * 5, 0, sz * 5, sx * 5, 8, sz * 5, c.TIMBER)
				c.box(r, sx * 5, 3, sz * 5 - sz, sx * 5, 3, sz * 5 - sz, c.LANTERN)
			end
		end end
	end,
}

-- SAND TOMB: sand_hall = rows of carved columns with sarcophagi between them; burial_hall (boss) = a ring of sarcophagi round the middle and four carved pillars
T.sand_hall = {
	count = 1.1,
	free = function(x, z) return not (math.abs(x) % 3 == 0 and math.abs(z) % 3 == 0 and not on_axis(x, z)) end,
	decorate = function(c, r)
		for x = -r.hs + 1, r.hs - 1 do for z = -r.hs + 1, r.hs - 1 do
			if not on_axis(x, z) and x % 3 == 0 and z % 3 == 0 then c.box(r, x, 0, z, x, 8, z, c.CARVED)
			elseif not on_axis(x, z) and (x + 1) % 3 == 0 and z % 3 == 0 and (x + z) % 2 == 0 then c.box(r, x, 0, z, x, 0, z, c.TOMB) end
		end end
	end,
}
T.burial_hall = {
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, sx * 3, 0, sz * 3, sx * 3, 0, sz * 3, c.TOMB)
			if not (sx == -1 and sz == -1) then c.box(r, sx * 6, 0, sz * 6, sx * 6, 8, sz * 6, c.CARVED) end
		end end
	end,
}
-- ICE FORTRESS: ice_cavern = hanging and standing blue ice spikes; rink = the whole floor slippery ice (the doorways stay stone); ice_hall (boss) = a rink with four blue ice pillars
T.ice_cavern = {
	count = 1.1,
	decorate = function(c, r) rock(c, r, r.hs * 2 + 2, false, c.BLUEICE) end,
}
T.rink = {
	decorate = function(c, r) c.box(r, -r.hs, -1, -r.hs, r.hs, -1, r.hs, c.ICE) end,
}
T.ice_hall = {
	decorate = function(c, r)
		c.box(r, -r.hs, -1, -r.hs, r.hs, -1, r.hs, c.ICE)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if not (sx == -1 and sz == -1) then c.box(r, sx * 5, 0, sz * 5, sx * 5, 8, sz * 5, c.BLUEICE) end
		end end
	end,
}

-- SAND TOMB trap_hall: a spiked 2 x 2 patch in each quarter (visible: spikes stand on the floor, 3 damage a second while you stand in them); the door axes stay clear
T.trap_hall = {
	free = function(x, z) return not (math.abs(x) >= 2 and math.abs(x) <= 5 and math.abs(z) >= 2 and math.abs(z) <= 5 and not on_axis(x, z)) end,
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if r.hs >= 5 then c.box(r, math.min(sx * 3, sx * 4), 0, math.min(sz * 3, sz * 4), math.max(sx * 3, sx * 4), 0, math.max(sz * 3, sz * 4), c.SPIKES) end
		end end
	end,
}
-- OVERGROWN plaza: a shallow fountain (3 x 3, one deep, walk-through) in the middle of a mossy floor with four root pillars
T.plaza = {
	decorate = function(c, r)
		c.box(r, -r.hs, -1, -r.hs, r.hs, -1, r.hs, c.MOSS)
		c.box(r, -1, -2, -1, 1, -2, 1, c.FLOOR)
		c.box(r, -1, -1, -1, 1, -1, 1, c.WATER)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, sx * (r.hs - 2), 0, sz * (r.hs - 2), sx * (r.hs - 2), 6, sz * (r.hs - 2), c.ROOT)
		end end
	end,
}

-- CHASM (storm citadel): like the pit but up to 5 deep, a real fall (about a heart) with a staircase of 1-block steps in each quarter to climb out
T.chasm = {
	free = function(x, z, hs) return not basin_inside(hs, x, z) end,
	decorate = function(c, r)
		local m = r.hs - 2
		local d = math.min(5, m - 1)            -- depth: the lowest standing level is y0 - d
		c.box(r, -r.hs, -(d + 1), -r.hs, r.hs, -1, r.hs, c.FLOOR)
		c.box(r, -m, -d, -m, m, -1, m, c.AIR)
		c.box(r, -1, -d, -m, 1, -1, m, c.FLOOR); c.box(r, -m, -d, -1, m, -1, 1, c.FLOOR)   -- the bridges
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			for j = 0, d - 2 do c.box(r, sx * (2 + j), -d, sz * 2, sx * (2 + j), -2 - j, sz * 2, c.FLOOR) end -- steps: stand level -1-j at x = 2+j
		end end
	end,
}
-- storm citadel boss hall: four lightning rods (bars, 9 high) and nothing else; the chest corner stays free
T.storm_hall = {
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if not (sx == -1 and sz == -1) then c.box(r, sx * 5, 0, sz * 5, sx * 5, 8, sz * 5, c.BARS) end
		end end
		c.box(r, 0, 0, 0, 0, 0, 0, c.AIR)
	end,
}

-- WATER ROOMS (sunken temple). Water is only ever 1 deep, in pools sunk into the floor (solid blocks below), so nothing floods and nothing flows into
-- the corridors. The room is mirrored east/west per room so the layouts differ.
local function mirror(r) return ((r.col + r.row) % 2 == 0) and 1 or -1 end
local function pool_squares(hs) -- the four corner pools: 2..min(hs-1,4) from the centre on both axes (the door axes |d| <= 1 stay dry)
	local m = math.min(hs - 1, 4)
	return m, m >= 2
end
local function in_pools(hs, x, z) local m = pool_squares(hs); return math.abs(x) >= 2 and math.abs(x) <= m and math.abs(z) >= 2 and math.abs(z) <= m end
T.pool = {
	count = 0.9,
	free = function(x, z, hs) return not in_pools(hs, x, z) end,
	decorate = function(c, r)
		c.box(r, -r.hs, -3, -r.hs, r.hs, -1, r.hs, c.FLOOR)
		local m = pool_squares(r.hs)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			c.box(r, math.min(sx * 2, sx * m), -1, math.min(sz * 2, sz * m), math.max(sx * 2, sx * m), -1, math.max(sz * 2, sz * m), c.WATER)
		end end
	end,
}
-- a waterfall alcove in a wall: a 1 x 1 column (x = hs) closed by bricks left/right/above and by bars in front, a source at the top, the water
-- falls behind the bars into a pool; in front of the bars a wading pool 3 x 3. Water only moves inside the closed alcove (a free-standing fall
-- spread over the whole floor in the first probe), so it can never leave the room.
local function fall_zone(hs, x, z) return x >= hs - 3 and z >= 2 and z <= 4 end -- mirrored room coordinates
T.waterfall = {
	count = 0.9,
	free = function(x, z, hs) return not fall_zone(hs, x, z) and not fall_zone(hs, -x, z) end, -- both mirrors kept clear (free() has no room)
	decorate = function(c, r)
		local hs, sx = r.hs, mirror(r)
		c.box(r, -hs, -3, -hs, hs, -1, hs, c.FLOOR)
		c.box(r, math.min(sx * (hs - 3), sx * hs), -1, 2, math.max(sx * (hs - 3), sx * hs), -1, 4, c.WATER)   -- wading pool (and the alcove's own pool)
		c.box(r, sx * hs, 0, 2, sx * hs, 6, 2, c.BRICK)                    -- alcove side walls
		c.box(r, sx * hs, 0, 4, sx * hs, 6, 4, c.BRICK)
		c.box(r, sx * hs, 0, 3, sx * hs, 5, 3, c.AIR)                       -- the shaft the water falls through
		c.box(r, sx * hs, 6, 3, sx * hs, 6, 3, c.WATER)                    -- the source at the top
		c.box(r, sx * (hs - 1), 0, 3, sx * (hs - 1), 6, 3, c.BARS)         -- bars in front, 7 high
		c.wake(r, sx * hs, 6, 3)
	end,
}

-- SUNKEN TEMPLE special halls (set by dungeoneer.layouts.sunken on the start and boss rooms; never picked from a pool, never spawn packs)
T.tower_hall = { -- 14 high: four 2 x 2 pillars with a lantern on top; the exit portal stays clear (its ring is at x +2..+5, z hs-1)
	decorate = function(c, r)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			local x, z = sx * 3, sz * 3
			c.box(r, math.min(x, x + sx), 0, math.min(z, z + sz), math.max(x, x + sx), 6, math.max(z, z + sz), c.BRICK)
			c.box(r, math.min(x, x + sx), 7, math.min(z, z + sz), math.min(x, x + sx), 7, math.min(z, z + sz), c.LANTERN)
		end end
	end,
}
T.sunken_hall = { -- boss hall: wading pools in three corners (the north-west one holds the chest), four pillars among them
	decorate = function(c, r)
		local hs = r.hs
		c.box(r, -hs, -3, -hs, hs, -1, hs, c.FLOOR)
		for _, q in ipairs({ { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			local x1, x2 = math.min(q[1] * 4, q[1] * (hs - 2)), math.max(q[1] * 4, q[1] * (hs - 2))
			local z1, z2 = math.min(q[2] * 4, q[2] * (hs - 2)), math.max(q[2] * 4, q[2] * (hs - 2))
			c.box(r, x1, -1, z1, x2, -1, z2, c.WATER)
		end
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			if not (sx == -1 and sz == -1) then c.box(r, sx * 5, -1, sz * 5, sx * 5, 7, sz * 5, c.BRICK) end
		end end
	end,
}

-- which types a room may get, by its column (the start is column 0, the boss room the last)
local POOLS = {
	{ "pillars", "library", "barracks", "pit", "pillars" },
	{ "pillars", "library", "barracks", "pit", "crypt", "prison", "spiders", "flooded" },
	{ "crypt", "prison", "spiders", "flooded", "pit", "barracks", "lava" },
	{ "lava", "throne", "crypt", "prison", "spiders", "flooded", "throne" },
}
function dungeoneer.pick_room_type(col, ncols, rnd)
	local pool = POOLS[math.min(#POOLS, 1 + math.floor((col - 1) * #POOLS / math.max(1, ncols - 1)))] or POOLS[1]
	return pool[rnd(1, #pool)]
end
