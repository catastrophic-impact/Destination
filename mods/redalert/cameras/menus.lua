-- The camera and monitor windows.
local C = ...
local S, CAMERA, STEP, aim, swing_of, view_of, turn, cycle_swing, cycle_view =
	C.S, C.CAMERA, C.STEP, C.aim, C.swing_of, C.view_of, C.turn, C.cycle_swing, C.cycle_view
local name_of, rename, is_origin, screen_of, is_on, leader_of, taken_by, scan, set_on, choose =
	C.name_of, C.rename, C.is_origin, C.screen_of, C.is_on, C.leader_of, C.taken_by, C.scan, C.set_on, C.choose
local motion_settings, motion_set =
	C.motion_settings, C.motion_set
local F = core.formspec_escape

local compass = { [0] = S("north"), S("northwest"), S("west"), S("southwest"), S("south"), S("southeast"), S("east"), S("northeast") }
local function looks(pos)
	local yaw, pitch = aim(pos)
	local tilt = (pitch > 0 and S("@1 degrees down", pitch)) or (pitch < 0 and S("@1 degrees up", -pitch)) or S("level")
	return S("Looks @1, @2", compass[math.floor(yaw / 45 + 0.5) % 8], tilt)
end
local function where(from, p)
	local d, out = vector.subtract(p, from), {}
	if d.x ~= 0 then out[#out + 1] = d.x > 0 and S("@1 east", d.x) or S("@1 west", -d.x) end
	if d.z ~= 0 then out[#out + 1] = d.z > 0 and S("@1 north", d.z) or S("@1 south", -d.z) end
	if d.y ~= 0 then out[#out + 1] = d.y > 0 and S("@1 up", d.y) or S("@1 down", -d.y) end
	return table.concat(out, ", ")
end
local function name_row(cam, x, y, w)
	return uikit.field(x, y, w - 2.35, 0.7, "camname", name_of(cam), false) ..
		"button[" .. (x + w - 2.2) .. "," .. y .. ";2.2,0.7;rename;" .. F(S("Set name")) .. "]"
end

local open_camera = {} -- player name -> pos
local function camera_form(player, pos)
	local c = uikit.cols(0.4, 7.2, 0.15, 2)
	local name = player:get_player_name()
	open_camera[name] = pos
	core.show_formspec(name, "redalert:camera", table.concat({
		uikit.begin(player, 8, 6.4), uikit.title(8, S("Security Camera")),
		uikit.text(0.4, 1.0, 7.2, 0.5, looks(pos)),
		"button[", c[1].x, ",1.7;", c[1].w, ",0.75;left;", F(S("Turn left")), "]",
		"button[", c[2].x, ",1.7;", c[2].w, ",0.75;right;", F(S("Turn right")), "]",
		"button[", c[1].x, ",2.6;", c[1].w, ",0.75;up;", F(S("Tilt up")), "]",
		"button[", c[2].x, ",2.6;", c[2].w, ",0.75;down;", F(S("Tilt down")), "]",
		name_row(pos, 0.4, 3.8, 7.2),
		"button_exit[2.5,5.3;3,0.75;done;", F(S("Done")), "]",
	}))
end

local open_monitor = {} -- player name -> { pos, cams, cam }
local MOTION = { { "carts", S("Carts") }, { "hostiles", S("Monsters") }, { "players", S("Players") }, { "others", S("Animals and villagers") }, { "all", S("Everything that moves") } }
-- the motion detection page of the monitor window, for the camera on the screen
local function motion_form(player, pos)
	local g = screen_of(pos)
	local cam = scan(g).cam
	if not (cam and is_on(g)) then return C.monitor_form(player, pos) end
	local name = player:get_player_name()
	open_monitor[name] = { pos = g.origin, cam = cam, motion = true }
	local set = motion_settings(cam)
	local w, h = 6, 8.2
	local fs = { uikit.begin(player, w, h, "bgcolor[#00000000;true;#00000000]", "position[0.02,0.5]anchor[0,0.5]"),
		uikit.panel(0, 0, w, h), uikit.title(w, S("Motion Detection")),
		uikit.toggle(0.3, 0.9, 5.4, 0.7, "m_on", S("Detection"), set.on),
		uikit.text(0.3, 1.75, 5.4, 0.5, S("Outline the screen when these move:")) }
	for i, e in ipairs(MOTION) do
		fs[#fs + 1] = uikit.toggle(0.3, 2.35 + (i - 1) * 0.8, 5.4, 0.7, "m_" .. e[1], e[2], set[e[1]])
	end
	fs[#fs + 1] = "button[1.5,7.15;3,0.7;m_back;" .. F(S("Back")) .. "]"
	core.show_formspec(name, "redalert:monitor", table.concat(fs))
end
local function monitor_form(player, pos, notice)
	local g = screen_of(pos)
	local on = is_on(g)
	local s = scan(g)
	local rows, sel = {}, 0
	for i, p in ipairs(s.cams) do
		local label = name_of(p)
		if label == "" then label = S("Camera @1: @2", i, where(g.origin, p)) end
		if taken_by(g, p) then label = S("@1 (in use)", label) end
		rows[i] = F(label)
		if s.cam and vector.equals(p, s.cam) then sel = i end
	end
	local name = player:get_player_name()
	open_monitor[name] = { pos = g.origin, cams = s.cams, cam = s.cam }
	local leader = leader_of(g)
	local state = core.get_meta(leader):get_string("redalert_state")
	if notice then state = notice
	elseif not redalert.in_network(leader) then state = S("Not on a powered network (power comes in at the back)")
	elseif not on then state = S("Screen off")
	elseif state == "" then state = S("Starting") end
	local title = g.n > 1 and S("Large Security Monitor") or S("Security Monitor")
	-- the window stands at the left edge and leaves the world undimmed: the monitor itself is the preview while aiming
	local w, h = 6, 10.7
	local fs = { uikit.begin(player, w, h, "bgcolor[#00000000;true;#00000000]", "position[0.02,0.5]anchor[0,0.5]"),
		uikit.panel(0, 0, w, h), uikit.title(w, title),
		uikit.toggle(0.3, 0.9, 5.4, 0.7, "on", S("Screen"), on),
		uikit.text(0.3, 1.75, 5.4, 0.8, state) }
	if not on then fs[#fs + 1] = uikit.text(0.3, 2.8, 5.4, 2.4, S("Switch the screen on to pick a camera."))
	elseif #rows > 0 then fs[#fs + 1] = "textlist[0.3,2.65;5.4,2.6;cams;" .. table.concat(rows, ",") .. ";" .. sel .. ";false]"
	else fs[#fs + 1] = uikit.text(0.3, 2.8, 5.4, 2.4, S("No cameras. Run power wire from a camera to a side, the top or the bottom of this monitor.")) end
	if on and s.cam then
		local c = uikit.cols(0.3, 5.4, 0.15, 2)
		local function button(col, y, id, label) fs[#fs + 1] = "button[" .. c[col].x .. "," .. y .. ";" .. c[col].w .. ",0.7;" .. id .. ";" .. F(label) .. "]" end
		local swing, view = swing_of(s.cam), view_of(s.cam)
		fs[#fs + 1] = uikit.text(0.3, 5.4, 5.4, 0.8, looks(s.cam))
		button(1, 6.25, "left", S("Turn left")); button(2, 6.25, "right", S("Turn right"))
		button(1, 7.05, "up", S("Tilt up")); button(2, 7.05, "down", S("Tilt down"))
		button(1, 7.85, "swing", swing > 0 and S("Swivel: @1", swing) or S("Swivel: Off"))
		button(2, 7.85, "view", (view == "wide" and S("View: Wide")) or (view == "zoom" and S("View: Zoom")) or S("View: Normal"))
		fs[#fs + 1] = name_row(s.cam, 0.3, 8.75, 5.4)
	end
	if on and s.cam then
		local c = uikit.cols(0.3, 5.4, 0.15, 2)
		fs[#fs + 1] = "button[" .. c[1].x .. ",9.75;" .. c[1].w .. ",0.7;motion;" .. F(motion_settings(s.cam).on and S("Motion: On") or S("Motion: Off")) .. "]"
		fs[#fs + 1] = "button_exit[" .. c[2].x .. ",9.75;" .. c[2].w .. ",0.7;done;" .. F(S("Done")) .. "]"
	else
		fs[#fs + 1] = "button_exit[1.5,9.75;3,0.7;done;" .. F(S("Done")) .. "]"
	end
	core.show_formspec(name, "redalert:monitor", table.concat(fs))
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "redalert:camera" and formname ~= "redalert:monitor" then return end
	local name = player:get_player_name()
	local naming = fields.rename or fields.key_enter_field == "camname"
	if formname == "redalert:camera" then
		local pos = open_camera[name]
		if not pos or core.get_node(pos).name ~= CAMERA or core.is_protected(pos, name) then return true end
		if naming then rename(pos, fields.camname)
		elseif fields.left then turn(pos, STEP, 0) elseif fields.right then turn(pos, -STEP, 0)
		elseif fields.up then turn(pos, 0, -STEP) elseif fields.down then turn(pos, 0, STEP)
		else return true end
		camera_form(player, pos)
		return true
	end
	local open = open_monitor[name]
	if not open or not is_origin(core.get_node(open.pos).name) or core.is_protected(open.pos, name) then return true end
	if open.motion then
		local cam = open.cam
		if fields.m_back then monitor_form(player, open.pos) return true end
		if not cam or core.get_node(cam).name ~= CAMERA or core.is_protected(cam, name) then return true end
		local set = motion_settings(cam)
		if fields.m_on then motion_set(cam, "on", not set.on)
		else
			local hit
			for _, e in ipairs(MOTION) do if fields["m_" .. e[1]] then hit = e[1] end end
			if not hit then return true end
			motion_set(cam, hit, not set[hit])
		end
		motion_form(player, open.pos)
	elseif fields.motion then
		motion_form(player, open.pos)
	elseif fields.on then
		set_on(open.pos, not is_on(screen_of(open.pos)))
		monitor_form(player, open.pos)
	elseif naming or fields.left or fields.right or fields.up or fields.down or fields.swing or fields.view then
		local cam = open.cam
		if not cam or core.get_node(cam).name ~= CAMERA or core.is_protected(cam, name) then return true end
		if naming then rename(cam, fields.camname)
		elseif fields.left then turn(cam, STEP, 0) elseif fields.right then turn(cam, -STEP, 0)
		elseif fields.up then turn(cam, 0, -STEP) elseif fields.down then turn(cam, 0, STEP)
		elseif fields.swing then cycle_swing(cam)
		else cycle_view(cam) end
		monitor_form(player, open.pos)
	elseif fields.cams then
		local ev = core.explode_textlist_event(fields.cams)
		if (ev.type == "CHG" or ev.type == "DCL") and open.cams[ev.index] then
			local ok = choose(open.pos, open.cams[ev.index])
			monitor_form(player, open.pos, not ok and S("That camera is on another screen. Switch that screen off to free it.") or nil)
		end
	end
	return true
end)

core.register_on_leaveplayer(function(player) local n = player:get_player_name(); open_camera[n], open_monitor[n] = nil, nil end)

C.camera_form, C.monitor_form =
	camera_form, monitor_form
