-- The camera block, its turning head and wire leads.
local C = ...
local S, hash, CAMERA, STEP, MIN_PITCH, MAX_PITCH, SWINGS, SWEEP, PAUSE, VIEWS, view_angle, fed, now =
	C.S, C.hash, C.CAMERA, C.STEP, C.MIN_PITCH, C.MAX_PITCH, C.SWINGS, C.SWEEP, C.PAUSE, C.VIEWS, C.view_angle, C.fed, C.now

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
local function swing_of(pos) return core.get_meta(pos):get_int("swing") end
local function view_of(pos)
	local v = core.get_meta(pos):get_string("view")
	return view_angle[v] and v or "normal"
end
local function half_width(pos) return math.tan(math.rad(view_angle[view_of(pos)] / 2)) end -- at distance 1

-- where a swivelling camera is in its sweep at time t, in degrees from where it was aimed
local function sweep(swing, t)
	local half = SWEEP + PAUSE
	local k = (t + SWEEP / 2) % (2 * half) -- t = 0: in the middle
	local back = k >= half
	if back then k = k - half end
	local a = swing * (2 * math.min(1, k / SWEEP) - 1)
	return back and -a or a
end
redalert.camera_sweep = sweep
-- the direction the camera looks right now: it only swivels while a monitor feeds it
local function look_yaw(pos)
	local yaw, swing = core.get_meta(pos):get_int("yaw"), swing_of(pos)
	if swing > 0 and (fed[hash(pos)] or 0) >= now() then yaw = yaw + sweep(swing, now()) end
	return yaw % 360
end
redalert.camera_look = look_yaw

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
	local _, pitch = aim(pos)
	obj:set_rotation(vector.new(-math.rad(pitch), math.rad(look_yaw(pos)), 0))
end

core.register_entity("redalert:camera_head", {
	initial_properties = {
		visual = "cube", visual_size = { x = 0.375, y = 0.375, z = 0.375 },
		textures = { "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_side.png", "redalert_camera_front.png", "redalert_camera_side.png" },
		physical = false, pointable = false, static_save = false,
	},
	on_activate = function(self) self.object:set_armor_groups({ immortal = 1 }); self.wait = 0 end,
	on_step = function(self, dtime)
		local pos = vector.round(self.object:get_pos())
		if core.get_node(pos).name ~= CAMERA then self.object:remove() return end
		local _, pitch = aim(pos)
		local yaw = look_yaw(pos)
		if yaw ~= self.yaw or pitch ~= self.pitch then
			self.yaw, self.pitch = yaw, pitch
			self.object:set_rotation(vector.new(-math.rad(pitch), math.rad(yaw), 0))
		end
		self.wait = self.wait + dtime
		if self.wait < 0.5 then return end
		self.wait = 0
		sync_leads(pos)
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

local function name_of(pos) return core.get_meta(pos):get_string("name") end
local function rename(pos, text)
	text = (text or ""):gsub("%c", ""):trim()
	local out, n = {}, 0 -- cut by characters, not bytes
	for ch in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > C.NAME_MAX then break end
		out[n] = ch
	end
	core.get_meta(pos):set_string("name", table.concat(out))
end
redalert.camera_name, redalert.camera_rename = name_of, rename

local function next_of(list, value)
	for i, v in ipairs(list) do if v == value then return list[i % #list + 1] end end
	return list[1]
end
local function cycle_swing(pos) core.get_meta(pos):set_int("swing", next_of(SWINGS, swing_of(pos))); show_head(pos) end
local function cycle_view(pos) core.get_meta(pos):set_string("view", next_of(VIEWS, view_of(pos))) end
redalert.camera_cycle_swing, redalert.camera_cycle_view = cycle_swing, cycle_view

core.register_node(CAMERA, {
	description = S("Security Camera"),
	_tt_help = S("Wire it to a Security Monitor. Right-click to aim."),
	_doc_items_longdesc = S("A camera for floors, walls and ceilings. Run power wire from it to the side, top or bottom of a Security Monitor: the monitor powers it and shows its picture. Floor wire also reaches a camera one block step up or down. Right-click the camera to turn and tilt it. The monitor window can also aim it, make it swivel from side to side (30, 45, 60 or 90 degrees each way, no extra power) and set its view to normal, wide or zoomed. It sees 48 blocks far. A camera line is followed up to 200 blocks from the monitor, and the watched place stays loaded while someone is at the screen. The live picture needs the engine that comes with this game."),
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
		if clicker and clicker:is_player() then C.camera_form(clicker, pos) end
	end,
})
core.register_lbm({ label = "Red Alert: camera heads", name = "redalert:camera_heads", nodenames = { CAMERA }, run_at_every_load = true, action = function(pos) show_head(pos); redalert_update_wires_around(pos) end })

C.aim, C.swing_of, C.view_of, C.half_width, C.look_yaw, C.turn, C.cycle_swing, C.cycle_view =
	aim, swing_of, view_of, half_width, look_yaw, turn, cycle_swing, cycle_view
C.name_of, C.rename = name_of, rename
