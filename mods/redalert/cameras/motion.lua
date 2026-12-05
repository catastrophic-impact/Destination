-- Motion detection: while a screen shows a camera with detection on, the things the player ticked are watched for movement.
-- When one of them moves where the camera can see it, the screen gets an outline, which stays until HOLD seconds after the
-- movement stopped; the monitor gives a redstone signal for exactly as long. Movement is measured in the world, so a swivelling camera does not count as motion. Settings are kept on
-- the camera.
local C = ...
local hash, CAMERA, SIGHT, live =
	C.hash, C.CAMERA, C.SIGHT, C.live

local SAMPLE = 0.25    -- seconds between two looks for movement
local THRESHOLD = 0.04 -- nodes moved between two looks that count as motion
local HOLD = 4         -- seconds the outline stays after the movement stopped
local TEXTURE = "redalert_motion.png"

local KINDS = { "carts", "hostiles", "players", "others" }
local DEFAULT = { hostiles = true, players = true } -- ticked when detection is switched on the first time

---------------------------------------------------------------- settings
local function settings(campos)
	local meta = core.get_meta(campos)
	local out = { on = meta:get_int("motion") == 1, all = meta:get_int("motion_all") == 1 }
	for _, k in ipairs(KINDS) do out[k] = meta:get_int("motion_" .. k) == 1 end
	return out
end
local function set_setting(campos, key, value)
	local meta = core.get_meta(campos)
	if key == "on" then
		if value and meta:get_int("motion_set") == 0 then
			meta:set_int("motion_set", 1)
			for k in pairs(DEFAULT) do meta:set_int("motion_" .. k, 1) end
		end
		meta:set_int("motion", value and 1 or 0)
	else
		meta:set_int("motion_" .. key, value and 1 or 0)
	end
end
redalert.motion_settings, redalert.motion_set = settings, set_setting

---------------------------------------------------------------- what is there
-- the kind of an object, nil for things that never count (our own helper objects, hidden or attached decorations)
local function kind_of(obj)
	if obj:is_player() then return "players" end
	local e = obj:get_luaentity()
	if not e or e.name:find("^redalert:") then return nil end
	if e.name:find("^mcl_minecarts:") then return "carts" end
	if e.is_mob then return e.type == "monster" and "hostiles" or "others" end
	if obj:get_attach() then return nil end
	local props = obj:get_properties()
	if not props or props.is_visible == false then return nil end
	return "misc" -- dropped items, arrows and the rest: only under "all"
end

-- the picture the camera sends: its eye and the three directions of its view (as the engine builds them)
local function frame_of(view)
	local ry, rp = math.rad(view.yaw), math.rad(view.pitch)
	return { eye = view.pos, t = math.tan(math.rad(view.fov) / 2),
		f = vector.new(-math.sin(ry) * math.cos(rp), -math.sin(rp), math.cos(ry) * math.cos(rp)),
		r = vector.new(math.cos(ry), 0, math.sin(ry)),
		u = vector.new(-math.sin(ry) * math.sin(rp), math.cos(rp), math.cos(ry) * math.sin(rp)) }
end

local function bounds(obj)
	local p, props = obj:get_pos(), obj:get_properties()
	local b = props.collisionbox
	if not b or b[4] - b[1] < 0.1 then b = props.selectionbox or b end
	if not b or b[4] - b[1] < 0.1 then b = { -0.15, -0.15, -0.15, 0.15, 0.15, 0.15 } end
	return p, b
end

-- whether any part of an object is in the picture
local function on_picture(frame, obj)
	local p, b = bounds(obj)
	local u0, u1, v0, v1
	for _, x in ipairs({ b[1], b[4] }) do
		for _, y in ipairs({ b[2], b[5] }) do
			for _, z in ipairs({ b[3], b[6] }) do
				local d = vector.new(p.x + x - frame.eye.x, p.y + y - frame.eye.y, p.z + z - frame.eye.z)
				local depth = vector.dot(d, frame.f)
				if depth > 0.1 then
					local u, v = vector.dot(d, frame.r) / (depth * frame.t), vector.dot(d, frame.u) / (depth * frame.t)
					u0, u1 = math.min(u0 or u, u), math.max(u1 or u, u)
					v0, v1 = math.min(v0 or v, v), math.max(v1 or v, v)
				end
			end
		end
	end
	return u0 ~= nil and u0 < 1 and u1 > -1 and v0 < 1 and v1 > -1
end

-- solid blocks and leaves hide what is behind them; glass, fences and plants do not
local HIDES = { normal = true, allfaces = true, allfaces_optional = true }
local function clear(from, to)
	for hit in core.raycast(from, to, false, false) do
		if hit.type == "node" then
			local def = core.registered_nodes[core.get_node(hit.under).name]
			if def and def.walkable and HIDES[def.drawtype] then return false end
		end
	end
	return true
end
local function in_view(frame, obj)
	if not on_picture(frame, obj) then return false end
	local p, b = bounds(obj)
	if vector.distance(frame.eye, p) > SIGHT then return false end
	return clear(frame.eye, vector.offset(p, 0, (b[2] + b[5]) / 2, 0)) or clear(frame.eye, vector.offset(p, 0, b[5] * 0.9, 0))
end

---------------------------------------------------------------- watching
local states = {} -- screen origin hash -> { cam, seen = { [object] = position }, until_t = motion counts until, box = outline }

local function unmark(st)
	if st.box and st.box.object:get_pos() then st.box.object:remove() end
	st.box = nil
end
-- switch every block of a screen between its quiet and its signal node (blocks that are gone or not loaded are left alone)
local function signal(st, on)
	for _, p in ipairs(st.members) do
		local node = core.get_node(p)
		local part = C.PARTS[node.name]
		local name = part and (on and part.on or part.off)
		if name and name ~= node.name then mcl_redstone.swap_node(p, { name = name, param2 = node.param2 }) end
	end
end
local function forget(h)
	if states[h] then unmark(states[h]); signal(states[h], false); states[h] = nil end
end

local function sample(h, m, t)
	local set = m.cam and core.get_node(m.cam).name == CAMERA and settings(m.cam)
	if not (set and set.on and m.angle) then forget(h) return end
	local st = states[h]
	if st and not vector.equals(st.cam, m.cam) then forget(h); st = nil end
	if not st then st = { cam = vector.copy(m.cam), members = C.screen_of(m.origin).members, seen = {}, until_t = 0 }; states[h] = st end
	local frame, seen, found = frame_of(m.angle), {}, false
	for obj in core.objects_inside_radius(m.cam, SIGHT) do
		local kind = kind_of(obj)
		if kind and (set.all or set[kind]) then
			local p, before = obj:get_pos(), st.seen[obj]
			seen[obj] = p
			-- one mover in sight is enough: the rest are only remembered
			if not found and before and vector.distance(before, p) > THRESHOLD and in_view(frame, obj) then found = true; st.cause = obj:is_player() and "player" or obj:get_luaentity().name end
		end
	end
	st.seen = seen
	if found then st.until_t = t + HOLD end
end

-- put the outline on the screen and the signal on its blocks while motion counts, take both off afterwards
local function mark(h, st, t)
	local m = live[h]
	if not (m and m.cam and vector.equals(m.cam, st.cam) and m.obj:get_pos()) then forget(h) return end
	signal(st, st.until_t > t)
	if st.until_t <= t then unmark(st) return end
	local box = st.box
	if not (box and box.object:get_pos()) then
		local o = core.add_entity(vector.subtract(m.obj:get_pos(), vector.multiply(m.back, 0.005)), "redalert:motion_box")
		box = o and o:get_luaentity()
		if not box then return end
		o:set_yaw(core.dir_to_yaw(vector.multiply(m.back, -1)))
		o:set_properties({ visual_size = { x = m.n - 0.125, y = m.n - 0.125 } })
		st.box = box
	end
	box.keep = 1
	if box.who ~= m.who then box.who = m.who; box.object:set_observers(m.yes) end -- only for those who see the live picture
end

core.register_entity("redalert:motion_box", {
	initial_properties = { visual = "upright_sprite", visual_size = { x = 0.875, y = 0.875 }, textures = { TEXTURE, "blank.png" },
		physical = false, pointable = false, static_save = false, glow = 14 },
	on_activate = function(self) self.object:set_armor_groups({ immortal = 1 }); self.keep = 1 end,
	on_step = function(self, dtime)
		self.keep = self.keep - dtime -- nobody updates it any more: gone
		if self.keep < 0 then self.object:remove() end
	end,
})

local wait = 0
core.register_globalstep(function(dtime)
	wait = wait + dtime
	if wait < SAMPLE then return end
	wait = 0
	local t = C.now()
	for h, m in pairs(live) do sample(h, m, t) end
	for h, st in pairs(states) do mark(h, st, t) end
end)

-- for tests: the outline on a screen (or nil), and what moved last
function redalert.motion_box(pos)
	local st = states[hash(C.screen_of(pos).origin)]
	if st and st.box and st.box.object:get_pos() then return st.box.object, st.cause end
end

C.motion_settings, C.motion_set, C.MOTION_KINDS =
	settings, set_setting, KINDS
