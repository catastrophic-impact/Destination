-- The camera picture: one ray per dot walks through a copy of the map. Normally runs in a background (async) thread, which has
-- no map access, so the caller passes a VoxelManip. Loaded in both environments (see cameras.lua). Blocks that are not full
-- cubes are tested against their selection boxes; only the main thread can work those out (core.get_node_boxes), so a picture
-- reports the shapes it was missing and the caller draws it again. Shared data: "redalert:camnames", "redalert:camshapes".
local MAX_TEXTURE = 64000 -- an object texture string must stay under 64 KB
local SKY, SKY_NIGHT, FALLBACK = { 135, 175, 235 }, { 22, 28, 52 }, { 140, 125, 120 }

---------------------------------------------------------------- colours, from the average of each texture (camcolours.lua)
local function split(n) return math.floor(n / 65536), math.floor(n / 256) % 256, n % 256 end
local function parse_colour(c) -- "#rrggbb" or { r, g, b }; anything else (also "white") leaves a colour as it is
	if type(c) == "string" then
		local hex = c:match("^#(%x%x%x%x%x%x)")
		if hex then return split(tonumber(hex, 16)) end
	elseif type(c) == "table" and c.r then return c.r, c.g, c.b end
end
local function hsl(h, s, l)
	local function f(n) local k = (n + h / 30) % 12; return 255 * (l - s * math.min(l, 1 - l) * math.max(-1, math.min(k - 3, 9 - k, 1))) end
	return f(0), f(8), f(4)
end
local resolved = {}
-- the colour of a texture string and how much of it is opaque (0..1); nil when nothing of it is known
function redalert_camcolour(str)
	if type(str) ~= "string" then return nil end
	local known = resolved[str]
	if known == nil then
		local r, g, b, cover = nil, nil, nil, 0
		for part in str:gsub("[()]", ""):gmatch("[^%^]+") do
			if part:sub(1, 1) ~= "[" then
				local e = redalert_camtextures.textures[part]
				local a = e and (e % 256) / 255 or 0
				if a > 0 then
					local nr, ng, nb = split(math.floor(e / 256))
					if r then r, g, b = r + (nr - r) * a, g + (ng - g) * a, b + (nb - b) * a else r, g, b = nr, ng, nb end
					cover = math.max(cover, a)
				end
			elseif r then
				local hex = part:match("^%[multiply:#(%x%x%x%x%x%x)")
				if hex then local mr, mg, mb = split(tonumber(hex, 16)); r, g, b = r * mr / 255, g * mg / 255, b * mb / 255 end
				local chex, ratio = part:match("^%[colorize:#(%x%x%x%x%x%x):?(%w*)")
				if chex then
					local cr, cg, cb = split(tonumber(chex, 16))
					local a = (tonumber(ratio) or 128) / 255
					r, g, b = r + (cr - r) * a, g + (cg - g) * a, b + (cb - b) * a
				end
				local h, s, l = part:match("^%[colorizehsl:(-?%d+):?(-?%d*):?(-?%d*)")
				if h then
					local lum = (0.3 * r + 0.59 * g + 0.11 * b) / 255
					r, g, b = hsl(tonumber(h) % 360, (tonumber(s) or 50) / 100, math.max(0, math.min(1, lum + (tonumber(l) or 0) / 200)))
				end
			end
		end
		known = r and { r, g, b, cover } or false
		resolved[str] = known
	end
	if known then return known, known[4] end
end

local masks = { color = 1, colorfacedir = 32, colorwallmounted = 8, color4dir = 4, colordegrotate = 32 } -- param2 steps per colour
local function palette_colour(def, param2)
	local step = masks[def.paramtype2 or ""]
	local pal = step and def.palette and redalert_camtextures.palettes[def.palette]
	if not pal then return nil end
	local c = pal[math.floor((param2 - param2 % step) / math.max(1, math.floor(256 / #pal))) + 1]
	if c then return split(c) end
end
local function pick(list, i) if list and #list > 0 then return list[math.min(i, #list)] end end
local function tile_colour(def, tile, param2)
	if not tile then return nil end
	local own = type(tile) == "table" and tile.color
	local c, cover = redalert_camcolour(type(tile) == "table" and (tile.name or tile.image) or tile)
	if not c then return nil end
	local tr, tg, tb
	if own then tr, tg, tb = parse_colour(own)
	else
		tr, tg, tb = palette_colour(def, param2)
		if not tr then tr, tg, tb = parse_colour(def.color) end
	end
	if tr then return { c[1] * tr / 255, c[2] * tg / 255, c[3] * tb / 255 }, cover end
	return c, cover
end
local function face_colour(def, i, param2)
	local c = tile_colour(def, pick(def.tiles, i), param2)
	local over, a = tile_colour(def, pick(def.overlay_tiles, i), param2)
	if over then c = c and { c[1] + (over[1] - c[1]) * a, c[2] + (over[2] - c[2]) * a, c[3] + (over[3] - c[3]) * a } or over end
	return c or redalert_camcolour(def.inventory_image) or FALLBACK
end

-- what a node looks like: false = see through, else { name, shaped, connected, tinted by param2, colours }
local function look(name)
	local def = core.registered_nodes[name]
	if not def or name == "ignore" or def.drawtype == "airlike" then return false end
	if def.pointable == false and (def.liquidtype or "none") == "none" then return false end
	local box = def.selection_box or (def.drawtype == "nodebox" and def.node_box) or nil
	local nb = def.drawtype == "nodebox" and def.node_box
	return { def, box ~= nil and box.type ~= "regular", (nb and nb.type == "connected" or box and box.type == "connected") and true or false,
		masks[def.paramtype2 or ""] ~= nil and def.palette ~= nil, {} }
end
-- the colour of the face a ray hit: top, bottom or side
local function colour_of(l, param2, axis, dy)
	local key = l[4] and param2 or 0
	local faces = l[5][key]
	if not faces then faces = {}; l[5][key] = faces end
	local i = axis ~= 2 and 3 or dy < 0 and 1 or 2
	local c = faces[i]
	if not c then c = face_colour(l[1], i, key); faces[i] = c end
	return c
end

local names, looks, shapes, version, data, data2 = nil, {}, {}, nil, {}, {}

-- a picture as a texture string; a very noisy big picture is made coarser until it fits
local function texture_of(size, out)
	local raw = table.concat(out)
	local tex = "[png:" .. core.encode_base64(core.encode_png(size, size, raw, 6))
	local step = 16
	while #tex > MAX_TEXTURE and step <= 128 do
		raw = raw:gsub("(.)(.)(.)(.)", function(r, g, b, a) return string.char(r:byte() - r:byte() % step, g:byte() - g:byte() % step, b:byte() - b:byte() % step, a:byte()) end)
		tex = "[png:" .. core.encode_base64(core.encode_png(size, size, raw, 9))
		step = step * 2
	end
	return tex
end

-- distance at which a ray from e along d enters the box, and which axis it crossed; nil = misses (or starts behind it)
local function hit(x1, y1, z1, x2, y2, z2, ex, ey, ez, dx, dy, dz, best)
	local near, far, axis = 0, best, 2
	local a, b = (x1 - ex) / dx, (x2 - ex) / dx
	if a > b then a, b = b, a end
	if a > near then near, axis = a, 1 end
	if b < far then far = b end
	a, b = (y1 - ey) / dy, (y2 - ey) / dy
	if a > b then a, b = b, a end
	if a > near then near, axis = a, 2 end
	if b < far then far = b end
	a, b = (z1 - ez) / dz, (z2 - ez) / dz
	if a > b then a, b = b, a end
	if a > near then near, axis = a, 3 end
	if b < far then far = b end
	if near <= far and near < best then return near, axis end
end
local function side(axis, dy) return axis == 1 and 0.62 or axis == 3 and 0.8 or dy < 0 and 1 or 0.45 end

-- p = { eye, f, r, u, size, fov, range, mobs = { { x1, y1, z1, x2, y2, z2, colour } }, version, night (grey night vision), evening (dark sky) }
-- returns the texture, and the list of missing shapes ({ key, x, y, z, name, param2 }) or nil
function redalert_camrender(vm, p)
	names = names or core.ipc_get("redalert:camnames")
	if version ~= p.version then version = p.version; shapes = core.ipc_get("redalert:camshapes") or {} end
	local emin, emax = vm:get_emerged_area()
	vm:get_data(data); vm:get_param2_data(data2)
	local ys, zs = emax.x - emin.x + 1, (emax.x - emin.x + 1) * (emax.y - emin.y + 1)
	local eye, f, r, u, size, fov, range, mobs = p.eye, p.f, p.r, p.u, p.size, p.fov, p.range, p.mobs
	local ex, ey, ez = eye.x, eye.y, eye.z
	local cx, cy, cz = math.floor(ex + 0.5), math.floor(ey + 0.5), math.floor(ez + 0.5)
	local floor, char, abs, huge = math.floor, string.char, math.abs, math.huge
	local out, missing, asked = {}, nil, {}
	local night = p.night
	local sc = p.evening and SKY_NIGHT or SKY
	local sky = night and char(40, 40, 40, 255) or char(sc[1], sc[2], sc[3], 255)
	for n = 0, size * size - 1 do
		local sx = (2 * ((n % size) + 0.5) / size - 1) * fov
		local sy = (1 - 2 * (floor(n / size) + 0.5) / size) * fov
		local dx, dy, dz = f.x + r.x * sx + u.x * sy, f.y + r.y * sx + u.y * sy, f.z + r.z * sx + u.z * sy
		local len = (dx * dx + dy * dy + dz * dz) ^ 0.5
		dx, dy, dz = dx / len, dy / len, dz / len
		local best, mob, mobshade = range, nil, 1
		for i = 1, #mobs do
			local m = mobs[i]
			local t, axis = hit(m[1], m[2], m[3], m[4], m[5], m[6], ex, ey, ez, dx, dy, dz, best)
			if t then best, mob, mobshade = t, m[7], side(axis, dy) end
		end
		local x, y, z = cx, cy, cz
		local stx, sty, stz = dx < 0 and -1 or 1, dy < 0 and -1 or 1, dz < 0 and -1 or 1
		local tdx, tdy, tdz = dx ~= 0 and abs(1 / dx) or huge, dy ~= 0 and abs(1 / dy) or huge, dz ~= 0 and abs(1 / dz) or huge
		local tx = dx ~= 0 and (x + 0.5 * stx - ex) / dx or huge
		local ty = dy ~= 0 and (y + 0.5 * sty - ey) / dy or huge
		local tz = dz ~= 0 and (z + 0.5 * stz - ez) / dz or huge
		local c, t, shade, grain = nil, 0, 1, true
		while true do
			local axis
			if tx < ty and tx < tz then t = tx; tx = tx + tdx; x = x + stx; axis = 1
			elseif ty < tz then t = ty; ty = ty + tdy; y = y + sty; axis = 2
			else t = tz; tz = tz + tdz; z = z + stz; axis = 3 end
			if t >= best or x < emin.x or x > emax.x or y < emin.y or y > emax.y or z < emin.z or z > emax.z then break end
			local i = (z - emin.z) * zs + (y - emin.y) * ys + (x - emin.x) + 1
			local id = data[i]
			local l = looks[id]
			if l == nil then l = look(names[id] or "ignore"); looks[id] = l end
			if l then
				if not l[2] then c, shade = colour_of(l, data2[i], axis, dy), side(axis, dy); break end
				local key = id * 256 + data2[i]
				if l[3] then key = x .. "," .. y .. "," .. z .. ":" .. key end
				local boxes = shapes[key]
				if boxes then
					local near, face = best, nil
					for k = 1, #boxes do
						local b = boxes[k]
						local tb, a = hit(x + b[1], y + b[2], z + b[3], x + b[4], y + b[5], z + b[6], ex, ey, ez, dx, dy, dz, near)
						if tb then near, face = tb, a end
					end
					if face then c, t, shade = colour_of(l, data2[i], face, dy), near, side(face, dy); break end
				elseif not asked[key] then
					asked[key] = true
					missing = missing or {}
					missing[#missing + 1] = { key = key, x = x, y = y, z = z, name = names[id], param2 = data2[i], connected = l[3] }
				end
			end
		end
		if not c and mob then c, t, shade, grain = mob, best, mobshade, false end
		if c then
			shade = shade * (1 - 0.4 * math.min(1, t / range))
			if grain then -- a little grain per half block so that flat surfaces keep their shape
				local px, py, pz = ex + dx * t, ey + dy * t, ez + dz * t
				shade = shade * (0.93 + 0.14 * ((floor(px * 2) + floor(py * 2) * 3 + floor(pz * 2) * 7) % 3) / 2)
			end
			local cr, cg, cb = c[1] * shade, c[2] * shade, c[3] * shade
			if night then -- grey, and brighter than the eye would see it
				cr = (0.3 * cr + 0.59 * cg + 0.11 * cb) * 1.15 + 16
				cg, cb = cr, cr
			end
			out[n + 1] = char(floor(math.min(255, cr)), floor(math.min(255, cg)), floor(math.min(255, cb)), 255)
		else out[n + 1] = sky end
	end
	return texture_of(size, out), missing
end
