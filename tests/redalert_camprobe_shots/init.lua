-- throwaway probe: one ray per pixel from a camera position, coloured by what it hits, sent to a screen as a [png: texture
local function log(s) core.log("action", "[CAMPROBE] " .. s) end
local COLOURS = { ["mcl_core:dirt_with_grass"] = { 95, 140, 60 }, ["mcl_core:dirt"] = { 120, 85, 55 }, ["mcl_trees:wood_oak"] = { 170, 135, 85 },
	["mcl_trees:tree_oak"] = { 100, 78, 48 }, ["mcl_trees:leaves_oak"] = { 55, 105, 35 }, ["mcl_core:cobble"] = { 120, 120, 120 }, ["mcl_core:stone"] = { 135, 135, 135 },
	["mcl_core:glass"] = { 200, 225, 230 }, ["mcl_chests:chest_small"] = { 150, 105, 45 } }
local SKY, RANGE = { 135, 175, 235 }, 24
local function colour_of(thing)
	if thing.type == "object" then
		local e = thing.ref:get_luaentity()
		if e and e.name:find("cow") then return { 90, 60, 45 } elseif e and e.name:find("pig") then return { 235, 150, 150 } end
		return { 230, 60, 60 }
	end
	local c = COLOURS[core.get_node(thing.under).name]
	return c or { 150, 110, 150 }
end
local function pixel(eye, dir, self)
	for thing in core.raycast(eye, vector.add(eye, vector.multiply(dir, RANGE)), true, false) do
		if not (thing.type == "object" and thing.ref == self) then
			local c, n = colour_of(thing), thing.intersection_normal
			local shade = (n and (n.y > 0.5 and 1 or math.abs(n.x) > 0.5 and 0.62 or n.y < -0.5 and 0.45 or 0.8)) or 0.9
			local p = thing.intersection_point
			if p then
				shade = shade * (1 - 0.4 * math.min(1, vector.distance(eye, p) / RANGE))
				-- a little grain per half block so that flat surfaces keep their shape
				if thing.type == "node" then shade = shade * (0.93 + 0.14 * ((math.floor(p.x * 2) + math.floor(p.y * 2) * 3 + math.floor(p.z * 2) * 7) % 3) / 2) end
			end
			return string.char(math.floor(math.min(255, c[1] * shade)), math.floor(math.min(255, c[2] * shade)), math.floor(math.min(255, c[3] * shade)), 255)
		end
	end
	return string.char(SKY[1], SKY[2], SKY[3], 255)
end
local function render(eye, yaw, pitch, size)
	local f = vector.new(-math.sin(yaw) * math.cos(pitch), -math.sin(pitch), math.cos(yaw) * math.cos(pitch))
	local r = vector.new(math.cos(yaw), 0, math.sin(yaw))
	local u = vector.cross(f, r); if u.y < 0 then u = vector.multiply(u, -1) end
	local t, out = math.tan(math.rad(40)), {}
	local t0 = core.get_us_time()
	for j = 0, size - 1 do
		local y = (1 - 2 * (j + 0.5) / size) * t
		for i = 0, size - 1 do
			local x = (2 * (i + 0.5) / size - 1) * t
			out[#out + 1] = pixel(eye, vector.normalize(vector.new(f.x + r.x * x + u.x * y, f.y + r.y * x + u.y * y, f.z + r.z * x + u.z * y)))
		end
	end
	local t1 = core.get_us_time()
	local png = core.encode_png(size, size, table.concat(out), 6)
	local tex = "[png:" .. core.encode_base64(png)
	local t2 = core.get_us_time()
	return tex, (t1 - t0) / 1000, (t2 - t1) / 1000, #tex
end
core.register_entity("redalert_camprobe_shots:screen", { initial_properties = { visual = "upright_sprite", visual_size = { x = 3, y = 3 }, textures = { "blank.png", "blank.png" }, physical = false, pointable = false, glow = 14, static_save = false } })
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function() player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false }); if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end end)
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		for x = -12, 12 do for z = -6, 40 do N(P(x, 0, z), z > 12 and "mcl_core:dirt_with_grass" or "mcl_core:stone"); for y = 1, 10 do N(P(x, y, z), "air") end end end
		-- the watched scene (z 14..32): a small house, a tree, a chest, animals and a "person"
		for x = -7, -3 do for y = 1, 3 do N(P(x, y, 24), "mcl_trees:wood_oak") end end
		N(P(-5, 1, 24), "air"); N(P(-5, 2, 24), "air"); N(P(-6, 2, 24), "mcl_core:glass"); N(P(-4, 2, 24), "mcl_core:glass")
		for y = 1, 4 do N(P(5, y, 25), "mcl_trees:tree_oak") end
		for x = 3, 7 do for z = 23, 27 do for y = 4, 6 do if core.get_node(P(x, y, z)).name == "air" then N(P(x, y, z), "mcl_trees:leaves_oak") end end end end
		N(P(2, 1, 20), "mcl_chests:chest_small"); for x = -8, 8 do N(P(x, 1, 30), "mcl_core:cobble") end
		core.add_entity(P(-1, 1, 21), "mobs_mc:cow"); core.add_entity(P(3, 1, 18), "mobs_mc:pig")
		core.add_entity(P(0, 1, 18), "mobs_mc:villager")
		-- screens (viewer side, behind the camera)
		player:set_pos(P(0, 1, -4)); player:set_look_horizontal(0); player:set_look_vertical(0)
		local screens = {}
		for i, x in ipairs({ -3.3, 0, 3.3 }) do screens[i] = core.add_entity(P(x, 2.1, 1), "redalert_camprobe_shots:screen") end
		core.after(5, function()
			local eye, sizes = P(0, 5, 11), { 32, 64, 128 }
			for i, size in ipairs(sizes) do
				local tex, ray, enc, bytes
				local rays, encs = 0, 0
				for _ = 1, 5 do tex, ray, enc, bytes = render(eye, 0, math.rad(18), size); rays, encs = rays + ray, encs + enc end
				log(string.format("size %dx%d: rays %.1f ms, encode %.1f ms, texture %d bytes", size, size, rays / 5, encs / 5, bytes))
				screens[i]:set_properties({ textures = { tex, tex } })
			end
			core.after(4, function() core.log("action", "[REDALERT_SHOTS] SHOT_READY redalert_camprobe"); core.after(11, function() core.log("action", "[REDALERT_SHOTS] SHOTS_DONE"); core.request_shutdown("done") end) end)
		end)
	end)
end)
