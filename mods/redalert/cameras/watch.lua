-- What players watch: engine views, and keeping watched places loaded.
local C = ...
local hash, CAMERA, SIGHT, VIEW_DISTANCE, MAX_VIEWS, live, aim, swing_of, half_width, can_draw, view_from =
	C.hash, C.CAMERA, C.SIGHT, C.VIEW_DISTANCE, C.MAX_VIEWS, C.live, C.aim, C.swing_of, C.half_width, C.can_draw, C.view_from

---------------------------------------------------------------- watched places stay loaded
-- While somebody is near a screen that shows a camera, the map blocks the camera stands in and looks over are kept active
-- (forceload, not saved over a restart), so that a far camera shows what happens there.
local held = {} -- block hash -> a position in it that is forceloaded
local function view_blocks(campos, out)
	core.load_area(campos)
	if core.get_node(campos).name ~= CAMERA then return end
	local base, pitch = aim(campos)
	pitch = math.rad(pitch)
	local FOV, swing = half_width(campos), swing_of(campos)
	local lo, hi = vector.copy(campos), vector.copy(campos)
	for step = -2, 2 do -- the whole sweep of a swivelling camera
		local yaw = math.rad(base + swing * step / 2)
		local f = vector.new(-math.sin(yaw) * math.cos(pitch), -math.sin(pitch), math.cos(yaw) * math.cos(pitch))
		local r = vector.new(math.cos(yaw), 0, math.sin(yaw))
		for _, side in ipairs({ -FOV, 0, FOV }) do
			local q = vector.add(campos, vector.multiply(vector.normalize(vector.add(f, vector.multiply(r, side))), SIGHT))
			lo = vector.new(math.min(lo.x, q.x), math.min(lo.y, q.y), math.min(lo.z, q.z))
			hi = vector.new(math.max(hi.x, q.x), math.max(hi.y, q.y), math.max(hi.z, q.z))
		end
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
local function watched_by(m, player) return can_draw(player) and vector.distance(player:get_pos(), m.pos) <= VIEW_DISTANCE end
local function watched_near(m)
	for _, p in ipairs(core.get_connected_players()) do if watched_by(m, p) then return true end end
	return false
end
-- tell the engine which cameras each player watches, so that the blocks and objects there are sent to them (nearest screens first)
local watching = {} -- player name -> the views last set
local function watch()
	for _, player in ipairs(core.get_connected_players()) do
		local near = {}
		for _, m in pairs(live) do
			if m.cam and core.get_node(m.cam).name == CAMERA and watched_by(m, player) then
				near[#near + 1] = { d = vector.distance(player:get_pos(), m.pos), cam = m.cam }
			end
		end
		table.sort(near, function(a, b) return a.d < b.d end)
		local views, seen = {}, {}
		for _, n in ipairs(near) do
			local h = hash(n.cam)
			if not seen[h] and #views < MAX_VIEWS then seen[h] = true; views[#views + 1] = view_from(n.cam) end
		end
		local name = player:get_player_name()
		if views[1] or watching[name] then player:set_camera_views(views) end
		watching[name] = views[1] and views or nil
	end
end
redalert.camera_watching = function(name) return watching[name] end -- for tests
core.register_on_leaveplayer(function(player) watching[player:get_player_name()] = nil end)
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
	if hold_wait >= 0.5 then hold_wait = 0; hold(); watch() end
end)
