-- Dressing passes (after the room decorations, before the exit rings): a type-specific scatter over the finished interior.
-- Overgrown Ruin: moss on the floor, vines hanging from the ceiling, and glowing skylights (a lantern in the ceiling with vines beneath).
local function overgrown(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 77)
	local MOSS, VINES = core.get_content_id("dungeoneer:moss"), core.get_content_id("dungeoneer:vines")
	local AIR, FLOOR, LANTERN = ctx.AIR, ctx.FLOOR, ctx.LANTERN
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local function at(x, y, z) return area:index(ox + x, oy + y, oz + z) end
	local function dress_box(x1, z1, x2, z2, y0, h) -- a floor rectangle with ceiling at y0 + h (the first solid row above the air)
		for x = x1, x2 do for z = z1, z2 do
			if data[at(x, y0, z)] == AIR then
				if data[at(x, y0 - 1, z)] == FLOOR and rng:next(1, 100) <= 12 then data[at(x, y0 - 1, z)] = MOSS end
				if data[at(x, y0 + h, z)] ~= AIR and rng:next(1, 100) <= 7 then
					for k = 1, rng:next(1, 4) do
						if data[at(x, y0 + h - k, z)] == AIR then data[at(x, y0 + h - k, z)] = VINES else break end
					end
				end
			end
		end end
	end
	for _, r in ipairs(layout.rooms) do
		local h = (r.h or 9)
		dress_box(r.cx - r.hs, r.cz - r.hs, r.cx + r.hs, r.cz + r.hs, r.y0, h)
		-- skylights: a lantern in the ceiling (the ceiling row is y0 + h, replaced) with vines under it, two per room
		for _ = 1, 2 do
			local x, z = r.cx + rng:next(-r.hs + 1, r.hs - 1), r.cz + rng:next(-r.hs + 1, r.hs - 1)
			if data[at(x, r.y0 + h, z)] ~= AIR then
				data[at(x, r.y0 + h, z)] = LANTERN
				for k = 1, 3 do if data[at(x, r.y0 + h - k, z)] == AIR then data[at(x, r.y0 + h - k, z)] = VINES else break end end
			end
		end
	end
	for _, e in ipairs(layout.edges) do
		for t = 0, 25 do
			local a, b = e[1], e[2]
			local dx, dz = 0, 0
			if a.col == b.col then dz = b.cz > a.cz and 1 or -1 else dx = b.cx > a.cx and 1 or -1 end
			local y = math.min(a.y0, b.y0)
			if a.y0 == b.y0 then
				local x, z = a.cx + dx * t, a.cz + dz * t
				dress_box(x - (dz ~= 0 and cor_half or 0), z - (dx ~= 0 and cor_half or 0), x + (dz ~= 0 and cor_half or 0), z + (dx ~= 0 and cor_half or 0), y, cor_h)
			end
		end
	end
end
dungeoneer.dress.overgrown = overgrown

-- Catacombs: bones scattered on the floor (8% of the floor blocks of rooms and corridors), cobwebs in the ceiling corners of the rooms
dungeoneer.dress.catacombs = function(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 99)
	local BONES, WEB = core.get_content_id("dungeoneer:bones"), core.get_content_id("mcl_core:cobweb")
	local AIR, FLOOR = ctx.AIR, ctx.FLOOR
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local function at(x, y, z) return area:index(ox + x, oy + y, oz + z) end
	for _, r in ipairs(layout.rooms) do
		for x = -r.hs, r.hs do for z = -r.hs, r.hs do
			local i = at(r.cx + x, r.y0 - 1, r.cz + z)
			if data[i] == FLOOR and data[at(r.cx + x, r.y0, r.cz + z)] == AIR and rng:next(1, 100) <= 8 then data[i] = BONES end
		end end
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			local i = at(r.cx + sx * r.hs, r.y0 + (r.h or 9) - 1, r.cz + sz * r.hs)
			if data[i] == AIR then data[i] = WEB end
		end end
	end
end

-- Abandoned Mine: timber supports every 6 nodes of every tunnel (a plank beam under the ceiling, timber posts set into the walls: the walkway stays free),
-- ore veins in the walls (about 1.2% of the wall nodes next to air), cobwebs in the ceiling corners of the rooms
dungeoneer.dress.mine = function(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 55)
	local AIR, BRICK = ctx.AIR, ctx.BRICK
	local TIMBER, PLANK, WEB = c.TIMBER, c.PLANK, core.get_content_id("mcl_core:cobweb")
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local function at(x, y, z) return area:index(ox + x, oy + y, oz + z) end
	for _, e in ipairs(layout.edges) do
		for t = 4, 22, 6 do
			local x1, z1, x2, z2, y = dungeoneer.edge_col(e, t, cor_half)
			local alongz = x1 ~= x2
			for x = x1, x2 do for z = z1, z2 do
				if data[at(x, y + cor_h - 1, z)] == AIR then data[at(x, y + cor_h - 1, z)] = PLANK end
			end end
			for h = 0, cor_h - 2 do
				local px, pz, qx, qz
				if alongz then px, pz, qx, qz = x1 - 1, z1, x2 + 1, z2 else px, pz, qx, qz = x1, z1 - 1, x2, z2 + 1 end
				if data[at(px, y + h, pz)] == BRICK then data[at(px, y + h, pz)] = TIMBER end
				if data[at(qx, y + h, qz)] == BRICK then data[at(qx, y + h, qz)] = TIMBER end
			end
		end
	end
	for _, e in ipairs(layout.edges) do -- rails down the middle of every tunnel (flat stretches only)
		for t = 2, 23 do
			local x, z, _, _, y = dungeoneer.edge_col(e, t, 0)
			if data[at(x, y, z)] == AIR and data[at(x, y - 1, z)] == ctx.FLOOR then data[at(x, y, z)] = c.RAIL end
		end
	end
	local ore = { c.ORE.coal, c.ORE.coal, c.ORE.coal, c.ORE.iron, c.ORE.iron, c.ORE.gold, c.ORE.diamond }
	local ys, zs = area.ystride, area.zstride
	for z = 1, dungeoneer.slot_size.z - 2 do for y = 1, dungeoneer.slot_size.y - 2 do
		local base = area:index(ox, oy + y, oz + z)
		for x = 1, dungeoneer.slot_size.x - 2 do
			local i = base + x
			if data[i] == AIR and rng:next(1, 1000) <= 12 then
				local sides = { i - 1, i + 1, i - zs }
				local j = sides[rng:next(1, 3)]
				if data[j] == BRICK then data[j] = ore[rng:next(1, #ore)] end
			end
		end
	end end
	for _, r in ipairs(layout.rooms) do
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			local i = at(r.cx + sx * r.hs, r.y0 + (r.h or 9) - 1, r.cz + sz * r.hs)
			if data[i] == AIR then data[i] = WEB end
		end end
	end
end

-- Sand Tomb: drifts of sand on the floor (8%), carved sandstone in the walls (3% of the wall nodes beside open air), cobwebs in the room corners
dungeoneer.dress.sand = function(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 33)
	local AIR, BRICK, FLOOR = ctx.AIR, ctx.BRICK, ctx.FLOOR
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local ys, zs = area.ystride, area.zstride
	for z = 1, dungeoneer.slot_size.z - 2 do for y = 1, dungeoneer.slot_size.y - 2 do
		local base = area:index(ox, oy + y, oz + z)
		for x = 1, dungeoneer.slot_size.x - 2 do
			local i = base + x
			if data[i] == AIR then
				if data[i - ys] == FLOOR and rng:next(1, 100) <= 8 then data[i - ys] = c.SAND end
				if rng:next(1, 1000) <= 30 then
					local j = ({ i - 1, i + 1, i - zs, i + zs })[rng:next(1, 4)]
					if data[j] == BRICK then data[j] = c.CARVED end
				end
			end
		end
	end end
end
-- Ice Fortress: snow drifts on the floor (10%), blue ice veins in the walls (2%)
dungeoneer.dress.ice = function(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 44)
	local AIR, BRICK, FLOOR = ctx.AIR, ctx.BRICK, ctx.FLOOR
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local ys, zs = area.ystride, area.zstride
	for z = 1, dungeoneer.slot_size.z - 2 do for y = 1, dungeoneer.slot_size.y - 2 do
		local base = area:index(ox, oy + y, oz + z)
		for x = 1, dungeoneer.slot_size.x - 2 do
			local i = base + x
			if data[i] == AIR then
				if data[i - ys] == FLOOR and rng:next(1, 100) <= 10 then data[i - ys] = c.SNOW end
				if rng:next(1, 1000) <= 20 then
					local j = ({ i - 1, i + 1, i - zs, i + zs })[rng:next(1, 4)]
					if data[j] == BRICK then data[j] = c.BLUEICE end
				end
			end
		end
	end end
end

-- Sunken Temple: prismarine-like blocks in the walls (4% of the wall nodes beside open air), seaweed in the shallow pool water (a third of the cells)
dungeoneer.dress.sunken = function(ctx, layout, c, cor_half, cor_h)
	local rng = PcgRandom(layout.seed + 22)
	local AIR, BRICK = ctx.AIR, ctx.BRICK
	local WATER = c.WATER
	local data, area, ox, oy, oz = ctx.data, ctx.area, ctx.ox, ctx.oy, ctx.oz
	local ys, zs = area.ystride, area.zstride
	for z = 1, dungeoneer.slot_size.z - 2 do for y = 1, dungeoneer.slot_size.y - 2 do
		local base = area:index(ox, oy + y, oz + z)
		for x = 1, dungeoneer.slot_size.x - 2 do
			local i = base + x
			local d = data[i]
			if d == AIR then
				if rng:next(1, 1000) <= 40 then
					local j = ({ i - 1, i + 1, i - zs, i + zs })[rng:next(1, 4)]
					if data[j] == BRICK then data[j] = c.PRISM end
				end
			elseif d == WATER and data[i + ys] == AIR and data[i - ys] ~= WATER and data[i - ys] ~= AIR and rng:next(1, 100) <= 33 then
				data[i] = c.SEAWEED
			end
		end
	end end
end
