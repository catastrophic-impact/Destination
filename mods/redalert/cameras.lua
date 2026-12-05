-- Red Alert security cameras. A monitor takes power from the network through its back; power wire on its other sides is a camera
-- line. A switched-on monitor costs 1 power per second, 1 more while it shows a camera. The picture is drawn on the server in a
-- background thread (camrender.lua, one ray per dot) and shown as a "[png:" texture on a flat object in front of the screen.
-- Stock Luanti keeps every such texture until the player leaves (our engine patch luanti/0002 frees them), so only changed
-- pictures are sent.
local S = core.get_translator("redalert")
local F = core.formspec_escape
local hash = core.hash_node_position

local CAMERA, MONITOR = "redalert:camera", "redalert:monitor"
local RANGE = 24                   -- how far a camera sees (nodes)
local REACH = 200                  -- how far from its monitor a camera line is followed (nodes)
local MAX_SIDE = 4                 -- monitors side by side join into screens up to this many blocks wide and high
local FOV = math.tan(math.rad(40)) -- half the picture width at distance 1
local FRAME_GAP = 0.24             -- seconds between the starts of two pictures of one screen (about 4 a second)
local function dots(n) return math.max(64, 32 * n) end -- picture width of a screen n blocks wide
local VIEW_DISTANCE = 32           -- nobody closer than this: the picture is not redrawn
local STEP, MIN_PITCH, MAX_PITCH = 15, -75, 75
local NOSIGNAL = "redalert_nosignal.png"

local function now() return core.get_us_time() / 1e6 end

---------------------------------------------------------------- the camera
local function aim(pos)
	local meta = core.get_meta(pos)
	return meta:get_int("yaw"), meta:get_int("pitch")
end

-- the head is an object, so that it can turn to any angle; it is not saved: placing and block loading make it again
local function head_at(pos)
	for obj in core.objects_inside_radius(pos, 0.3) do
		local e = obj:get_luaentity()
		if e and e.name == "redalert:camera_head" then return obj end
	end
end
local fed = {}    -- hash of a camera or wire on a fed line -> time until which it counts

-- leads: thin strips that draw the wire inside the camera's own block (down a step to it, or along the floor to its foot)
local hdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local function wanted_leads(pos)
	local out = {}
	local floor = core.wallmounted_to_dir(core.get_node(pos).param2).y < 0
	local function wire_at(p) return redalert.is_floor_wire(core.get_node(p).name) end
	for i, d in ipairs(hdirs) do
		local side = vector.add(pos, d)
		local above = wire_at(vector.offset(side, 0, 1, 0)) and redalert.step_clear(pos)
		local low = vector.offset(side, 0, -1, 0)
		if above then -- down the face towards the wire, to the floor or to the middle of the block
			local bottom = floor and -0.5 or -1 / 16
			local along = d.x ~= 0
			out["v" .. i .. (floor and "f" or "")] = { offset = vector.new(d.x * 15 / 32, (0.5 + bottom) / 2, d.z * 15 / 32),
				size = { x = along and 1 / 16 or 1 / 8, y = 0.5 - bottom, z = along and 1 / 8 or 1 / 16 } }
		end
		if floor and (above or wire_at(side) or (wire_at(low) and redalert.step_clear(low))) then
			local along = d.x ~= 0
			out["h" .. i] = { offset = vector.new(d.x * 5 / 16, -0.5 + 1 / 128, d.z * 5 / 16),
				size = { x = along and 3 / 8 or 1 / 8, y = 1 / 64, z = along and 1 / 8 or 3 / 8 } }
		end
	end
	return out
end
local function lead_texture(pos)
	local t = "[fill:1x1:" .. ((fed[hash(pos)] or 0) >= now() and "#e8791f" or "#6e451f")
	return { t, t, t, t, t, t }
end
local function sync_leads(pos)
	local want = wanted_leads(pos)
	local key = core.pos_to_string(pos)
	for obj in core.objects_inside_radius(pos, 0.9) do
		local e = obj:get_luaentity()
		if e and e.name == "redalert:camera_lead" and e.at == key then
			if want[e.id] then want[e.id] = nil; obj:set_properties({ textures = lead_texture(pos) }) else obj:remove() end
		end
	end
	for id, l in pairs(want) do
		local obj = core.add_entity(vector.add(pos, l.offset), "redalert:camera_lead", key .. ";" .. id)
		if obj then obj:set_properties({ visual_size = l.size, textures = lead_texture(pos) }) end
	end
end
redalert.camera_leads = wanted_leads -- for tests
core.register_entity("redalert:camera_lead", {
	initial_properties = { visual = "cube", visual_size = { x = 0.1, y = 0.1, z = 0.1 }, textures = { "blank.png", "blank.png", "blank.png", "blank.png", "blank.png", "blank.png" },
		physical = false, pointable = false, static_save = false },
	on_activate = function(self, data)
		self.object:set_armor_groups({ immortal = 1 })
		self.at, self.id = (data or ""):match("^(.-);(.*)$")
	end,
	on_step = function(self)
		local pos = self.at and core.string_to_pos(self.at)
		if not pos or core.get_node(pos).name ~= CAMERA then self.object:remove() end
	end,
})

local function show_head(pos)
	sync_leads(pos)
	local obj = head_at(pos) or core.add_entity(pos, "redalert:camera_head")
	if not obj then return end
	local yaw, pitch = aim(pos)
	obj:set_rotation(vector.new(-math.rad(pitch), math.rad(yaw), 0))
end

core.register_entity("redalert:camera_head", {
	initial_properties = {
		visual = "cube", visual_size = { x = 0.375, y = 0.375, z = 0.375 },
		textures = { "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_front.png", "redalert_camera_side.png" },
		physical = false, pointable = false, static_save = false,
	},
	on_activate = function(self) self.object:set_armor_groups({ immortal = 1 }); self.wait = 0 end,
	on_step = function(self, dtime)
		self.wait = self.wait + dtime
		if self.wait < 0.5 then return end
		self.wait = 0
		local pos = self.object:get_pos()
		if core.get_node(vector.round(pos)).name ~= CAMERA then self.object:remove() else sync_leads(vector.round(pos)) end
	end,
})

local function turn(pos, dyaw, dpitch)
	local meta = core.get_meta(pos)
	local yaw, pitch = aim(pos)
	meta:set_int("yaw", (yaw + dyaw) % 360)
	meta:set_int("pitch", math.max(MIN_PITCH, math.min(MAX_PITCH, pitch + dpitch)))
	show_head(pos)
end
redalert.camera_turn = turn

local compass = { [0] = S("north"), S("northwest"), S("west"), S("southwest"), S("south"), S("southeast"), S("east"), S("northeast") }
local open_camera = {} -- player name -> pos
local function camera_form(player, pos)
	local yaw, pitch = aim(pos)
	local c = uikit.cols(0.4, 7.2, 0.15, 2)
	local tilt = (pitch > 0 and S("@1 degrees down", pitch)) or (pitch < 0 and S("@1 degrees up", -pitch)) or S("level")
	local name = player:get_player_name()
	open_camera[name] = pos
	core.show_formspec(name, "redalert:camera", table.concat({
		uikit.begin(player, 8, 5.3), uikit.title(8, S("Security Camera")),
		uikit.text(0.4, 1.0, 7.2, 0.5, S("Looks @1, @2", compass[math.floor(yaw / 45 + 0.5) % 8], tilt)),
		"button[", c[1].x, ",1.7;", c[1].w, ",0.75;left;", F(S("Turn left")), "]",
		"button[", c[2].x, ",1.7;", c[2].w, ",0.75;right;", F(S("Turn right")), "]",
		"button[", c[1].x, ",2.6;", c[1].w, ",0.75;up;", F(S("Tilt up")), "]",
		"button[", c[2].x, ",2.6;", c[2].w, ",0.75;down;", F(S("Tilt down")), "]",
		"button_exit[2.5,4.2;3,0.75;done;", F(S("Done")), "]",
	}))
end

core.register_node(CAMERA, {
	description = S("Security Camera"),
	_tt_help = S("Wire it to a Security Monitor. Right-click to aim."),
	_doc_items_longdesc = S("A camera for floors, walls and ceilings. Run power wire from it to the side, top or bottom of a Security Monitor: the monitor powers it and shows its picture. Floor wire also reaches a camera one block step up or down. Right-click the camera to turn and tilt it. A camera line is followed up to 200 blocks from the monitor, and the watched place stays loaded while someone is at the screen. In the dark it switches to a grey night-vision picture."),
	drawtype = "nodebox",
	paramtype = "light",
	paramtype2 = "wallmounted",
	node_box = { type = "wallmounted",
		wall_bottom = { -2 / 16, -0.5, -2 / 16, 2 / 16, -2 / 16, 2 / 16 },
		wall_top = { -2 / 16, 2 / 16, -2 / 16, 2 / 16, 0.5, 2 / 16 },
		wall_side = { -0.5, -2 / 16, -2 / 16, -2 / 16, 2 / 16, 2 / 16 } },
	selection_box = { type = "fixed", fixed = { -5 / 16, -5 / 16, -5 / 16, 5 / 16, 5 / 16, 5 / 16 } },
	tiles = { "redalert_monitor_side.png" },
	inventory_image = "redalert_camera_item.png",
	wield_image = "redalert_camera_item.png",
	sunlight_propagates = true,
	walkable = false,
	is_ground_content = false,
	groups = { handy = 1, pickaxey = 1, attached_node = 1, dig_by_piston = 1, unsticky = 1 },
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 0.5,
	_redalert = "camera",
	on_construct = function(pos) show_head(pos); redalert_update_wires_around(pos) end,
	after_destruct = function(pos)
		local obj = head_at(pos); if obj and core.get_node(pos).name ~= CAMERA then obj:remove() end
		redalert_update_wires_around(pos)
	end,
	-- a new camera looks away from its wall (tilted down) or from the ceiling towards the placer; on a floor it faces the placer
	after_place_node = function(pos, placer)
		local to = core.wallmounted_to_dir(core.get_node(pos).param2)
		local yaw, pitch = 0, 0
		if to.y == 0 then yaw, pitch = math.deg(core.dir_to_yaw(vector.multiply(to, -1))), 30
		else
			if placer and placer.get_look_horizontal then yaw = math.deg(placer:get_look_horizontal() or 0) + 180 end
			if to.y > 0 then pitch = 45 end
		end
		local meta = core.get_meta(pos)
		meta:set_int("yaw", math.floor(yaw / STEP + 0.5) * STEP % 360)
		meta:set_int("pitch", pitch)
		show_head(pos)
	end,
	on_rightclick = function(pos, node, clicker)
		if clicker and clicker:is_player() then camera_form(clicker, pos) end
	end,
})
core.register_lbm({ label = "Red Alert: camera heads", name = "redalert:camera_heads", nodenames = { CAMERA }, run_at_every_load = true, action = function(pos) show_head(pos); redalert_update_wires_around(pos) end })

---------------------------------------------------------------- the picture (drawn by camrender.lua)
local here = core.get_modpath("redalert")
for _, file in ipairs({ "/camcolours.lua", "/camrender.lua" }) do
	dofile(here .. file)
	core.register_async_dofile(here .. file)
end
core.register_on_mods_loaded(function()
	local names = {}
	for name in pairs(core.registered_nodes) do names[core.get_content_id(name)] = name end
	core.ipc_set("redalert:camnames", names)
	core.ipc_set("redalert:camshapes", {})
end)

-- an object has the colour of its first visible texture (a dropped item: of the item's picture)
local function object_colour(obj, props)
	local textures = props.textures or {}
	if props.visual == "wielditem" or props.visual == "item" then
		local def = core.registered_items[ItemStack(props.wield_item ~= "" and props.wield_item or textures[1] or ""):get_name()]
		local image = def and (def.inventory_image ~= "" and def.inventory_image or def.tiles and def.tiles[1])
		textures = { type(image) == "table" and image.name or image }
	elseif not obj:is_player() and not obj:get_luaentity() then return nil end
	for _, t in ipairs(textures) do
		local c = redalert_camcolour(t)
		if c then return c end
	end
	return obj:is_player() and { 230, 180, 140 } or { 150, 130, 120 }
end

local DARK = 7 -- light at the camera below this: grey night vision
local function dark(campos) return (core.get_node_light(campos) or 15) < DARK end
redalert.camera_dark = dark

-- shapes of blocks that are not full cubes, as the background thread asks for them
local shapes, shape_count, version = {}, 0, 0
local connected = {} -- key -> the request, for shapes that change with the neighbours
local function boxes_of(m)
	return core.get_node_boxes("selection_box", vector.new(m.x, m.y, m.z), { name = m.name, param2 = m.param2 }) or {}
end
local function publish() version = version + 1; core.ipc_set("redalert:camshapes", shapes) end
local function learn(missing)
	if shape_count > 4000 then shapes, shape_count, connected = {}, 0, {} end
	for _, m in ipairs(missing) do
		if not shapes[m.key] then shape_count = shape_count + 1 end
		shapes[m.key] = boxes_of(m)
		if m.connected then connected[m.key] = m end
	end
	publish()
end
local since = 0
core.register_globalstep(function(dtime) -- fences, panes and the like: look again every few seconds
	since = since + dtime
	if since < 3 or not next(connected) then return end
	since = 0
	local changed = false
	for key, m in pairs(connected) do
		local node = core.get_node(vector.new(m.x, m.y, m.z))
		if node.name ~= m.name or node.param2 ~= m.param2 then
			connected[key], shapes[key], shape_count, changed = nil, nil, shape_count - 1, true
		else
			local b = boxes_of(m)
			if core.serialize(b) ~= core.serialize(shapes[key]) then shapes[key], changed = b, true end
		end
	end
	if changed then publish() end
end)

-- everything a picture needs, gathered on the main thread: a copy of the map the camera can see, and the objects in it
local function prepare(campos, size)
	local yaw, pitch = aim(campos)
	yaw, pitch = math.rad(yaw), math.rad(pitch)
	local f = vector.new(-math.sin(yaw) * math.cos(pitch), -math.sin(pitch), math.cos(yaw) * math.cos(pitch))
	local r = vector.new(math.cos(yaw), 0, math.sin(yaw))
	local u = vector.cross(f, r)
	if u.y < 0 then u = vector.multiply(u, -1) end
	local lo, hi = vector.copy(campos), vector.copy(campos)
	local function grow(d)
		local q = vector.add(campos, vector.multiply(vector.normalize(d), RANGE))
		lo = vector.new(math.min(lo.x, q.x), math.min(lo.y, q.y), math.min(lo.z, q.z))
		hi = vector.new(math.max(hi.x, q.x), math.max(hi.y, q.y), math.max(hi.z, q.z))
	end
	grow(f)
	for _, a in ipairs({ -FOV, FOV }) do
		grow(vector.add(f, vector.multiply(r, a))); grow(vector.add(f, vector.multiply(u, a)))
		for _, b in ipairs({ -FOV, FOV }) do grow(vector.add(f, vector.add(vector.multiply(r, a), vector.multiply(u, b)))) end
	end
	local vm = core.get_voxel_manip()
	vm:read_from_map(vector.round(vector.offset(lo, -1, -1, -1)), vector.round(vector.offset(hi, 1, 1, 1)))
	local mobs = {}
	for obj in core.objects_inside_radius(campos, RANGE) do
		local props = obj:get_properties()
		local box, colour = props and props.pointable ~= false and props.selectionbox, nil
		if box then colour = object_colour(obj, props) end
		if colour then
			local p = obj:get_pos()
			mobs[#mobs + 1] = { p.x + box[1], p.y + box[2], p.z + box[3], p.x + box[4], p.y + box[5], p.z + box[6], colour }
		end
	end
	local time = core.get_timeofday()
	return vm, { eye = campos, f = f, r = r, u = u, size = size, fov = FOV, range = RANGE, mobs = mobs, version = version,
		night = dark(campos), evening = time < 0.21 or time > 0.79 }
end

-- draw in the background; done(texture) is called on the main thread
local function draw(campos, size, done, tries)
	local vm, p = prepare(campos, size)
	core.handle_async(function(v, q) return redalert_camrender(v, q) end, function(tex, missing)
		if missing then
			learn(missing)
			if (tries or 0) < 3 then return draw(campos, size, done, (tries or 0) + 1) end
		end
		done(tex)
	end, vm, p)
end

---------------------------------------------------------------- the monitor
local function back_of(node) return core.facedir_to_dir(node.param2) end
local sixdirs = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }

---------------------------------------------------------------- joined screens
-- Monitors standing side by side in one wall, facing the same way, join into squares of 2x2 up to 4x4 (biggest squares first,
-- from the bottom). A screen = { n = blocks per side, origin = its bottom corner with the lowest x or z, members, back }.
local function group_at(pos)
	pos = vector.round(pos)
	local node = core.get_node(pos)
	local back = back_of(node)
	local single = { n = 1, origin = pos, members = { pos }, back = back }
	if node.name ~= MONITOR or back.y ~= 0 then return single end
	local a = back.x == 0 and "x" or "z"
	local found, queue, i = { [hash(pos)] = pos }, { pos }, 1
	while queue[i] and #queue <= 100 do
		local p = queue[i]; i = i + 1
		for _, d in ipairs({ { a, 1 }, { a, -1 }, { "y", 1 }, { "y", -1 } }) do
			local q = vector.copy(p); q[d[1]] = q[d[1]] + d[2]
			local n = core.get_node_or_nil(q)
			if not found[hash(q)] and n and n.name == MONITOR and n.param2 == node.param2 then found[hash(q)] = q; queue[#queue + 1] = q end
		end
	end
	if #queue < 4 then return single end
	table.sort(queue, function(p, q) if p.y ~= q.y then return p.y < q.y end return p[a] < q[a] end)
	local claimed = {}
	for n = MAX_SIDE, 2, -1 do
		for _, o in ipairs(queue) do
			local members = {}
			for dy = 0, n - 1 do
				for da = 0, n - 1 do
					local q = vector.copy(o); q.y = q.y + dy; q[a] = q[a] + da
					local h = hash(q)
					if found[h] and not claimed[h] then members[#members + 1] = q end
				end
			end
			if #members == n * n then
				local mine = false
				for _, q in ipairs(members) do claimed[hash(q)] = true; mine = mine or vector.equals(q, pos) end
				if mine then return { n = n, origin = o, members = members, back = back } end
			end
		end
	end
	return single
end
redalert.monitor_group = group_at

local function is_on(g) return core.get_meta(g.origin):get_int("on") == 1 end

-- one block of a screen asks for all its power: it stays the same while its back network has enough, else the block whose
-- network has the most takes over (backs on different networks are not added together)
local leaders = {} -- screen origin hash -> member
local function leader_of(g)
	if g.n == 1 then return g.origin end
	local function has(p)
		if not redalert.in_network(p) then return -1 end
		local st = redalert.net_at(p).stats
		return st and st.supply + st.charge or 0
	end
	local h = hash(g.origin)
	local old = leaders[h]
	local mine = false
	for _, p in ipairs(g.members) do mine = mine or (old ~= nil and vector.equals(p, old)) end
	if mine and has(old) >= g.n * g.n + 1 then return old end
	local best, most = g.origin, -1
	for _, p in ipairs(g.members) do
		local v = has(p)
		if v > most then best, most = p, v end
	end
	leaders[h] = best
	return best
end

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
redalert.monitor_cameras = function(pos) return (lines_of(group_at(pos))) end

local function chosen(g)
	for _, p in ipairs(g.members) do
		local c = core.string_to_pos(core.get_meta(p):get_string("cam"))
		if c then return c end
	end
end
local function remember(g, cam)
	for _, p in ipairs(g.members) do core.get_meta(p):set_string("cam", core.pos_to_string(cam)) end
end

local scans = {}  -- screen origin hash -> { cams, wires, cam = the chosen camera if it is on a line }
local live = {}   -- screen origin hash -> lit screen

local function scan(g)
	local cams, wires = lines_of(g)
	local want = chosen(g)
	if not want and cams[1] then want = cams[1]; remember(g, want) end
	local cam
	for _, p in ipairs(cams) do if want and vector.equals(p, want) then cam = p end end
	local s = { cams = cams, wires = wires, cam = cam }
	scans[hash(g.origin)] = s
	return s
end

local function screen_object(g)
	local a = g.back.x == 0 and "x" or "z"
	local at = vector.subtract(g.origin, vector.multiply(g.back, 0.505))
	at.y = at.y + (g.n - 1) / 2; at[a] = at[a] + (g.n - 1) / 2
	local obj = core.add_entity(at, "redalert:screen", core.pos_to_string(g.origin))
	if obj then
		obj:set_properties({ visual_size = { x = g.n - 0.125, y = g.n - 0.125 } })
		obj:set_yaw(core.dir_to_yaw(vector.multiply(g.back, -1))) -- the first picture of the sprite faces the viewer
	end
	return obj
end
local function set_picture(m, tex)
	if m.tex == tex then return end
	m.tex = tex
	m.sent = (m.sent or 0) + 1
	m.obj:set_properties({ textures = { tex, "blank.png" } })
end
local function darken(h)
	local m = live[h]
	if m and m.obj:get_pos() then m.obj:remove() end
	live[h] = nil
end

core.register_entity("redalert:screen", {
	initial_properties = { visual = "upright_sprite", visual_size = { x = 0.875, y = 0.875 }, textures = { NOSIGNAL, "blank.png" },
		physical = false, pointable = false, static_save = false, glow = 14 },
	on_activate = function(self, data) self.object:set_armor_groups({ immortal = 1 }); self.at = core.string_to_pos(data or "") end,
	on_step = function(self)
		local m = self.at and live[hash(self.at)]
		if not m or m.obj ~= self.object or core.get_node(self.at).name ~= MONITOR then self.object:remove() end
	end,
})

local function paint(wires, idx)
	for _, p in pairs(wires) do
		local n = core.get_node_or_nil(p)
		if n and n.param2 ~= idx and core.get_item_group(n.name, "redalert_wire") > 0 then core.swap_node(p, { name = n.name, param2 = idx }) end
	end
end

local painted = {} -- hash -> wire painted by a monitor
local function feed(s)
	local until_t = now() + 2.5
	for h, p in pairs(s.wires) do fed[h] = until_t; painted[h] = p end
	for _, p in ipairs(s.cams) do fed[hash(p)] = until_t end
	paint(s.wires, 1)
end

local function monitor_step(pos, powered, wants, show, got)
	local g = group_at(pos)
	local h = hash(g.origin)
	local title = g.n > 1 and S("Security Monitor (@1x@2)", g.n, g.n) or S("Security Monitor")
	if not wants then
		if not is_on(g) then darken(h); show(title, S("Screen off")) else show(title, S("Part of a joined screen")) end
		return
	end
	local need = g.n * g.n
	if got < need then
		darken(h)
		show(title, g.n > 1 and S("Not enough power: needs @1 per second, @2 with a camera", need, need + 1) or S("Waiting for power"))
		return
	end
	local s = scans[h] or scan(g)
	feed(s)
	local m = live[h]
	if not (m and m.n == g.n and m.obj:get_pos()) then
		darken(h)
		local obj = screen_object(g)
		if not obj then return end
		m = { pos = vector.copy(g.origin), n = g.n, obj = obj, tex = NOSIGNAL, started = 0 }
		live[h] = m
	end
	m.expires = now() + 2.5
	local cam = got > need and s.cam or nil
	if not cam or not (m.cam and vector.equals(m.cam, cam)) then m.job = nil end
	m.cam = cam
	if not cam then set_picture(m, NOSIGNAL) end
	show(title, (cam and S("Showing a camera")) or (s.cam and S("No signal: not enough power for the camera")) or S("No signal"))
end

-- a monitor was placed or removed: screens that are no longer the same shape go dark (they light again at the next step)
local function regroup()
	for h, m in pairs(live) do
		local g = group_at(m.pos)
		if g.n ~= m.n or not vector.equals(g.origin, m.pos) or core.get_node(m.pos).name ~= MONITOR then darken(h); scans[h] = nil end
	end
end

---------------------------------------------------------------- watched places stay loaded
-- While somebody is near a screen that shows a camera, the map blocks the camera stands in and looks over are kept active
-- (forceload, not saved over a restart), so that a far camera shows what happens there.
local held = {} -- block hash -> a position in it that is forceloaded
local function view_blocks(campos, out)
	core.load_area(campos)
	if core.get_node(campos).name ~= CAMERA then return end
	local yaw, pitch = aim(campos)
	yaw, pitch = math.rad(yaw), math.rad(pitch)
	local f = vector.new(-math.sin(yaw) * math.cos(pitch), -math.sin(pitch), math.cos(yaw) * math.cos(pitch))
	local r = vector.new(math.cos(yaw), 0, math.sin(yaw))
	local lo, hi = vector.copy(campos), vector.copy(campos)
	for _, side in ipairs({ -FOV, 0, FOV }) do
		local q = vector.add(campos, vector.multiply(vector.normalize(vector.add(f, vector.multiply(r, side))), RANGE))
		lo = vector.new(math.min(lo.x, q.x), math.min(lo.y, q.y), math.min(lo.z, q.z))
		hi = vector.new(math.max(hi.x, q.x), math.max(hi.y, q.y), math.max(hi.z, q.z))
	end
	for x = math.floor(lo.x / 16), math.floor(hi.x / 16) do
		for y = math.floor(lo.y / 16), math.floor(hi.y / 16) do
			for z = math.floor(lo.z / 16), math.floor(hi.z / 16) do
				local p = vector.new(x * 16, y * 16, z * 16)
				out[hash(p)] = p
			end
		end
	end
end
local function watched_near(m)
	for _, p in ipairs(core.get_connected_players()) do if vector.distance(p:get_pos(), m.pos) <= VIEW_DISTANCE then return true end end
	return false
end
local function hold()
	local want = {}
	for _, m in pairs(live) do
		if m.cam and watched_near(m) then view_blocks(m.cam, want) end
	end
	for h, p in pairs(held) do
		if not want[h] then core.forceload_free_block(p, true); held[h] = nil end
	end
	for h, p in pairs(want) do
		if not held[h] and core.forceload_block(p, true, -1) then held[h] = p end
	end
end
redalert.camera_held = function() local n = 0; for _ in pairs(held) do n = n + 1 end; return n end -- for tests
local hold_wait = 0
core.register_globalstep(function(dtime)
	hold_wait = hold_wait + dtime
	if hold_wait >= 0.5 then hold_wait = 0; hold() end
end)

core.register_globalstep(function()
	local t = now()
	for h, until_t in pairs(fed) do
		if until_t < t then
			fed[h] = nil
			local p = painted[h]
			if p then painted[h] = nil; if not redalert.in_network(p) then paint({ p }, 0) end end
		end
	end
	for h, m in pairs(live) do
		if m.expires < t or core.get_node(m.pos).name ~= MONITOR then darken(h) -- no longer stepped: off the network
		elseif m.cam and not m.job and t - m.started >= FRAME_GAP then
			if watched_near(m) and core.get_node(m.cam).name == CAMERA then
				local job = {} -- a screen that changes camera or shape meanwhile drops this picture
				m.job, m.started = job, t
				draw(m.cam, dots(m.n), function(tex)
					if live[h] ~= m or m.job ~= job or not m.obj:get_pos() then return end
					m.job, m.took = nil, now() - m.started
					set_picture(m, tex)
				end)
			end
		end
	end
end)

-- for tests: the picture a monitor shows now, and how many pictures it has sent
function redalert.monitor_picture(pos) local m = live[hash(group_at(pos).origin)]; if m then return m.tex, m.sent or 0, m.took end end

-- for tests: draw one whole picture at once on the main thread
function redalert.draw_now(campos, size)
	local tex, missing
	for _ = 1, 4 do
		tex, missing = redalert_camrender(prepare(campos, size))
		if not missing then break end
		learn(missing)
	end
	return tex
end

local open_monitor = {} -- player name -> pos
local function where(from, p)
	local d, out = vector.subtract(p, from), {}
	if d.x ~= 0 then out[#out + 1] = d.x > 0 and S("@1 east", d.x) or S("@1 west", -d.x) end
	if d.z ~= 0 then out[#out + 1] = d.z > 0 and S("@1 north", d.z) or S("@1 south", -d.z) end
	if d.y ~= 0 then out[#out + 1] = d.y > 0 and S("@1 up", d.y) or S("@1 down", -d.y) end
	return table.concat(out, ", ")
end
local function monitor_form(player, pos)
	local g = group_at(pos)
	local s = scan(g)
	local rows, sel = {}, 0
	for i, p in ipairs(s.cams) do
		rows[i] = F(S("Camera @1: @2", i, where(g.origin, p)))
		if s.cam and vector.equals(p, s.cam) then sel = i end
	end
	local name = player:get_player_name()
	open_monitor[name] = { pos = g.origin, cams = s.cams }
	local leader = leader_of(g)
	local state = core.get_meta(leader):get_string("redalert_state")
	if not redalert.in_network(leader) then state = S("Not on a powered network (power comes in at the back)")
	elseif not is_on(g) then state = S("Screen off")
	elseif state == "" then state = S("Starting") end
	local title = g.n > 1 and S("Security Monitor (@1x@2)", g.n, g.n) or S("Security Monitor")
	local fs = { uikit.begin(player, 9, 8.4), uikit.title(9, title),
		uikit.toggle(0.4, 1.0, 8.2, 0.75, "on", S("Screen"), is_on(g)),
		uikit.text(0.4, 1.95, 8.2, 0.5, state) }
	if #rows > 0 then fs[#fs + 1] = "textlist[0.4,2.6;8.2,4.4;cams;" .. table.concat(rows, ",") .. ";" .. sel .. ";false]"
	else fs[#fs + 1] = uikit.text(0.4, 2.8, 8.2, 2, S("No cameras. Run power wire from a camera to a side, the top or the bottom of this monitor.")) end
	fs[#fs + 1] = "button_exit[3,7.3;3,0.75;done;" .. F(S("Done")) .. "]"
	core.show_formspec(name, "redalert:monitor", table.concat(fs))
end

local function set_on(pos, on)
	local g = group_at(pos)
	for _, p in ipairs(g.members) do
		core.get_meta(p):set_int("on", on and 1 or 0)
		core.get_meta(p):set_string("redalert_state", "")
	end
	if not on then darken(hash(g.origin)) end
end
redalert.monitor_set = set_on
local function choose(pos, cam)
	local g = group_at(pos)
	remember(g, cam)
	scan(g)
	local m = live[hash(g.origin)]
	if m then m.job = nil; m.cam = m.cam and cam end
end
redalert.monitor_choose = choose

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "redalert:camera" and formname ~= "redalert:monitor" then return end
	local name = player:get_player_name()
	if formname == "redalert:camera" then
		local pos = open_camera[name]
		if not pos or core.get_node(pos).name ~= CAMERA or core.is_protected(pos, name) then return true end
		if fields.left then turn(pos, STEP, 0) elseif fields.right then turn(pos, -STEP, 0)
		elseif fields.up then turn(pos, 0, -STEP) elseif fields.down then turn(pos, 0, STEP)
		else return true end
		camera_form(player, pos)
		return true
	end
	local open = open_monitor[name]
	if not open or core.get_node(open.pos).name ~= MONITOR or core.is_protected(open.pos, name) then return true end
	if fields.on then
		set_on(open.pos, not is_on(group_at(open.pos)))
		monitor_form(player, open.pos)
	elseif fields.cams then
		local ev = core.explode_textlist_event(fields.cams)
		if (ev.type == "CHG" or ev.type == "DCL") and open.cams[ev.index] then choose(open.pos, open.cams[ev.index]) end
	end
	return true
end)

core.register_node(MONITOR, {
	description = S("Security Monitor"),
	_tt_help = S("Power in at the back, cameras on the other sides"),
	_doc_items_longdesc = S("Shows the picture of a Security Camera. Power wire on its back (the plug; the orange edges point to it) brings power from your network; power wire on its sides, top or bottom leads to cameras. Monitors side by side in a wall, facing the same way, join into one big screen of 2x2, 3x3 or 4x4 blocks; 3x3 and 4x4 have a sharper picture. A switched-on screen uses 1 power per second for each of its blocks, and 1 more while it shows a camera. Power may come in at the back of any block."),
	paramtype2 = "facedir",
	drawtype = "nodebox",
	paramtype = "light",
	node_box = { type = "fixed", fixed = { { -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 }, { -3 / 16, -3 / 16, 0.5, 3 / 16, 3 / 16, 9 / 16 } } }, -- cube + plug
	selection_box = { type = "regular" },
	collision_box = { type = "regular" },
	-- the orange edge of the top, bottom and sides points to the back, where power goes in
	tiles = { "redalert_monitor_edge.png", "redalert_monitor_edge.png^[transformR180", "redalert_monitor_edge.png^[transformR270", "redalert_monitor_edge.png^[transformR90",
		"redalert_monitor_back.png", "redalert_monitor_front.png" },
	groups = { pickaxey = 1, unmovable_by_piston = 1 },
	is_ground_content = false,
	sounds = mcl_sounds.node_sound_metal_defaults(),
	_mcl_hardness = 2,
	_redalert = "machine",
	_redalert_port = back_of,
	_redalert_wants = function(pos)
		local g = group_at(pos)
		if not is_on(g) or not vector.equals(leader_of(g), pos) then return false end
		scan(g)
		return true
	end,
	_redalert_units = function(pos)
		local g = group_at(pos)
		local s = scans[hash(g.origin)]
		return g.n * g.n + (s and s.cam and 1 or 0)
	end,
	_redalert_step = monitor_step,
	on_rotate = rawget(_G, "screwdriver") and screwdriver.rotate_simple or nil,
	on_construct = function(pos) core.get_meta(pos):set_int("on", 1); regroup() end,
	after_destruct = function(pos) if core.get_node(pos).name ~= MONITOR then darken(hash(pos)); scans[hash(pos)] = nil; regroup() end end,
	on_rightclick = function(pos, node, clicker)
		if clicker and clicker:is_player() then monitor_form(clicker, pos) end
	end,
})

-- cameras and wires on a camera line are not a power network of their own: say so when pointed at
local describe = redalert.describe
redalert.describe = function(pos)
	pos = vector.round(pos)
	local name = core.get_node(pos).name
	local is_fed = (fed[hash(pos)] or 0) >= now()
	if name ~= CAMERA and not (is_fed and not redalert.in_network(pos)) then return describe(pos) end
	return { { text = S("Camera line"), color = 0xFF8C0A },
		is_fed and { text = S("Fed by a monitor"), color = 0x55FF55 } or { text = S("No monitor is feeding it"), color = 0xFF5555 } }
end

core.register_on_leaveplayer(function(player) local n = player:get_player_name(); open_camera[n], open_monitor[n] = nil, nil end)

local I, R, G = "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:glass"
for _, lens in ipairs({ G, "mcl_panes:pane_natural_flat" }) do
	core.register_craft({ output = CAMERA, recipe = { { I, I, I }, { G, lens, R }, { I, I, I } } })
end
core.register_craft({ output = MONITOR, recipe = { { I, I, I }, { G, "mcl_redstone_lamp:lamp_off", G }, { I, R, I } } })
