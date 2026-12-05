-- The live picture and the objects that show it.
local C = ...
local hash, CAMERA, is_origin, NOSIGNAL, PIXELS, RATE, SIGHT, TURN_GAP, view_angle, live, aim, look_yaw, view_of =
	C.hash, C.CAMERA, C.is_origin, C.NOSIGNAL, C.PIXELS, C.RATE, C.SIGHT, C.TURN_GAP, C.view_angle, C.live, C.aim, C.look_yaw, C.view_of

---------------------------------------------------------------- the picture (drawn by each player's own game)
-- only our engine can draw it, and says so in its version text
local function can_draw(player)
	local info = core.get_player_information(player:get_player_name())
	return player.set_camera_views ~= nil and info ~= nil and (info.version_string or ""):find("livecam", 1, true) ~= nil
end
redalert.camera_can_draw = can_draw

-- The eye sits a little in front of the camera's middle, so the camera's own post and head are behind it (the engine does not draw
-- anything closer than a few hundredths of a block to the eye, and a wide view looks steeply down at its own mount).
local EYE_FORWARD = 0.25
local function view_from(campos)
	local _, pitch = aim(campos)
	local yaw = look_yaw(campos)
	local ry, rp = math.rad(yaw), math.rad(pitch) -- same direction as the engine: yaw, pitch down
	local eye = vector.add(campos, vector.multiply(vector.new(-math.sin(ry) * math.cos(rp), -math.sin(rp), math.cos(ry) * math.cos(rp)), EYE_FORWARD))
	return { pos = eye, yaw = yaw, pitch = pitch, fov = view_angle[view_of(campos)], range = SIGHT }
end
local function picture_of(campos)
	local v = view_from(campos)
	return ("[livecam:%.2f,%.2f,%.2f:%.1f:%d:%d:%d:%d:%d"):format(v.pos.x, v.pos.y, v.pos.z, v.yaw, v.pitch, v.fov, PIXELS, RATE, SIGHT), v
end

local function screen_object(g, tex)
	local at = vector.subtract(g.origin, vector.multiply(g.back, 0.505))
	at = vector.add(at, vector.multiply(C.right_of(g.back), (g.n - 1) / 2))
	at.y = at.y + (g.n - 1) / 2
	local obj = core.add_entity(at, "redalert:screen", core.pos_to_string(g.origin))
	if obj then
		obj:set_properties({ visual_size = { x = g.n - 0.125, y = g.n - 0.125 }, textures = { tex, "blank.png" } })
		obj:set_yaw(core.dir_to_yaw(vector.multiply(g.back, -1))) -- the first picture of the sprite faces the viewer
	end
	return obj
end
local function drop_view(m)
	if not m.view then return end
	if m.view:get_pos() then m.view:remove() end
	m.view, m.who, m.tex = nil, nil, NOSIGNAL
	if m.obj:get_pos() then m.obj:set_observers(nil) end
end
local function darken(h)
	local m = live[h]
	if m then
		drop_view(m)
		if m.obj:get_pos() then m.obj:remove() end
	end
	live[h] = nil
end
-- A screen showing a camera is two objects in the same place: the live one, seen by the players whose game can draw it, and
-- the "no signal" one, seen by everybody else.
local function show_screen(m, t)
	if not (m.cam and core.get_node(m.cam).name == CAMERA) then drop_view(m) return end
	if m.view and not m.view:get_pos() then m.view, m.who = nil, nil end
	local tex = m.tex
	if not m.view or not (m.shown and vector.equals(m.shown, m.cam)) or t >= m.turn_at then
		tex, m.angle = picture_of(m.cam)
		m.shown, m.turn_at = vector.copy(m.cam), t + TURN_GAP
	end
	if not m.view then
		m.view = screen_object(m, tex)
		if not m.view then return end
		m.tex, m.sent = tex, m.sent + 1
	elseif tex ~= m.tex then
		m.tex, m.sent = tex, m.sent + 1
		m.view:set_properties({ textures = { tex, "blank.png" } })
	end
	local yes, no, who = {}, {}, {}
	for _, p in ipairs(core.get_connected_players()) do
		local name, can = p:get_player_name(), can_draw(p)
		if can then yes[name] = true else no[name] = true end
		who[#who + 1] = (can and "+" or "-") .. name
	end
	who = table.concat(who, " ")
	m.yes = yes
	if who ~= m.who then
		m.who = who
		m.view:set_observers(yes)
		m.obj:set_observers(no)
	end
end

core.register_entity("redalert:screen", {
	initial_properties = { visual = "upright_sprite", visual_size = { x = 0.875, y = 0.875 }, textures = { NOSIGNAL, "blank.png" },
		physical = false, pointable = false, static_save = false, glow = 14 },
	on_activate = function(self, data) self.object:set_armor_groups({ immortal = 1 }); self.at = core.string_to_pos(data or "") end,
	on_step = function(self)
		local m = self.at and live[hash(self.at)]
		if not m or (m.obj ~= self.object and m.view ~= self.object) or not is_origin(core.get_node(self.at).name) then self.object:remove() end
	end,
})

C.can_draw, C.view_from, C.screen_object, C.darken, C.show_screen =
	can_draw, view_from, screen_object, darken, show_screen
