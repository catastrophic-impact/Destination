-- The monitor block, its power and feeding the camera lines.
local C = ...
local S, hash, CAMERA, MONITOR, BIG, NOSIGNAL, fed, scans, live, now =
	C.S, C.hash, C.CAMERA, C.MONITOR, C.MONITOR_BIG, C.NOSIGNAL, C.fed, C.scans, C.live, C.now
local PARTS, back_of, right_of, block_at, is_origin, screen_of, is_on, leader_of =
	C.PARTS, C.back_of, C.right_of, C.block_at, C.is_origin, C.screen_of, C.is_on, C.leader_of
local release, taken_by, claim, scan, screen_object, darken, show_screen =
	C.release, C.taken_by, C.claim, C.scan, C.screen_object, C.darken, C.show_screen

local function title_of(n) return n > 1 and S("Large Security Monitor") or S("Security Monitor") end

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
	local g = screen_of(pos)
	local h = hash(g.origin)
	local title = title_of(g.n)
	if not wants then
		if not is_on(g) then darken(h); show(title, S("Screen off")) else show(title, S("Part of a large screen")) end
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
		local obj = screen_object(g, NOSIGNAL)
		if not obj then return end
		m = { pos = vector.copy(g.origin), origin = g.origin, back = g.back, n = g.n, obj = obj, tex = NOSIGNAL, sent = 0, turn_at = 0 }
		live[h] = m
	end
	m.expires = now() + 2.5
	local cam = got > need and s.cam or nil
	m.cam = cam
	show_screen(m, now())
	show(title, (cam and S("Showing a camera")) or (s.cam and S("No signal: not enough power for the camera"))
		or (s.cams[1] and S("No camera chosen")) or S("No signal"))
end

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
		if m.expires < t or not is_origin(core.get_node(m.pos).name) then darken(h) -- no longer stepped: off the network
		else show_screen(m, t)
		end
	end
end)

-- for tests: the texture of a lit screen ("no signal" or the live camera) and how often it was changed
function redalert.monitor_picture(pos) local m = live[hash(screen_of(pos).origin)]; if m then return m.tex, m.sent end end
function redalert.monitor_objects(pos) local m = live[hash(screen_of(pos).origin)]; if m then return m.obj, m.view end end

-- switching a screen off also forgets its camera, which is then free for other screens
local function set_on(pos, on)
	local g = screen_of(pos)
	for _, p in ipairs(g.members) do
		core.get_meta(p):set_int("on", on and 1 or 0)
		core.get_meta(p):set_string("redalert_state", "")
	end
	if not on then release(g); scans[hash(g.origin)] = nil; darken(hash(g.origin)) end
end
redalert.monitor_set = set_on
-- show a camera on a screen; false if the screen is off, the camera is not on its lines or another screen has it
local function choose(pos, cam)
	local g = screen_of(pos)
	if not is_on(g) then return false end
	local listed = false
	for _, p in ipairs(scan(g).cams) do listed = listed or vector.equals(p, cam) end
	if not listed or taken_by(g, cam) then return false end
	claim(g, cam)
	scan(g)
	local m = live[hash(g.origin)]
	if m then m.cam = m.cam and cam end
	return true
end
redalert.monitor_choose = choose

-- the four blocks of a large monitor go up in one placement, to the right of and above the pointed spot, facing the placer
local function place_big(itemstack, placer, pointed)
	local rc = mcl_util.call_on_rightclick(itemstack, placer, pointed)
	if rc then return rc end
	if pointed.type ~= "node" or not (placer and placer:is_player()) then return itemstack end
	local function buildable(p)
		local def = core.registered_nodes[core.get_node(p).name]
		return def ~= nil and def.buildable_to
	end
	local pos = buildable(pointed.under) and pointed.under or pointed.above
	local param2 = core.dir_to_facedir(placer:get_look_dir())
	local back = core.facedir_to_dir(param2)
	local name = placer:get_player_name()
	local blocks = {}
	for node, p in pairs(PARTS) do
		if p.n == 2 and not p.signal then
			local q = block_at(pos, back, p.col, p.row)
			if core.is_protected(q, name) then core.record_protection_violation(q, name); return itemstack end
			if not buildable(q) then return itemstack end
			blocks[#blocks + 1] = { pos = q, name = node }
		end
	end
	for _, b in ipairs(blocks) do core.set_node(b.pos, { name = b.name, param2 = param2 }) end
	core.sound_play(core.registered_nodes[BIG].sounds.place, { pos = pos }, true)
	if not core.is_creative_enabled(name) then itemstack:take_item() end
	return itemstack
end

local function after_destruct(pos, oldnode)
	local now_there = core.get_node(pos).name
	if now_there == oldnode.name then return end
	local g = screen_of(pos, oldnode)
	darken(hash(g.origin)); scans[hash(g.origin)] = nil
	-- the rest of a large monitor goes with it (the dug block drops the one item)
	for _, q in ipairs(g.members) do
		local p = PARTS[core.get_node(q).name]
		if not vector.equals(q, pos) and p and p.n == g.n and vector.equals(screen_of(q).origin, g.origin) then core.remove_node(q) end
	end
end

local LONG = S("Shows the picture of a Security Camera. Power wire on its back (the plug; the orange edges point to it) brings power from your network; power wire on its sides, top or bottom leads to cameras. Right-click to switch it on and to pick one of the wired cameras. A camera can be on only one screen at a time; switching a screen off frees its camera. With Motion Detection on, the screen is outlined while something moves where the camera can see it, and the monitor gives a redstone signal on every side but the screen: tick carts, monsters, players, animals and villagers, or everything. A switched-on screen uses 1 power per second for each of its blocks, and 1 more while it shows a camera. The Large Security Monitor is one screen of 2x2 blocks, and power may come in at the back of any of them.")
-- one quarter of the monitor front, so that a large monitor looks like one screen when it is off
local function quarter(col, row)
	return ("[combine:16x16:%d,%d=redalert_monitor_front.png\\^[resize\\:32x32"):format(-16 * col, -16 * (1 - row))
end
-- the redstone side of the block: dust connects to every side but the screen; the signal twin powers whatever touches those
-- sides, without powering through solid blocks
local function redstone_of(signal)
	local function wired(node, dir) return not vector.equals(dir, vector.multiply(back_of(node), -1)) end
	if not signal then return { connects_to = wired } end
	return {
		connects_to = wired,
		get_power = function(node, dir) return wired(node, dir) and 15 or 0, false end,
		-- after placing or loading nothing has been seen yet; motion.lua turns the signal on again if there is motion
		init = function(_, node) return { name = PARTS[node.name].off, param2 = node.param2 } end,
	}
end

for name, part in pairs(PARTS) do
	local big = part.n > 1
	local item = big and BIG or MONITOR
	core.register_node(name, {
		description = title_of(part.n),
		_tt_help = S("Power in at the back, cameras on the other sides"),
		_doc_items_longdesc = name == item and LONG or nil,
		_doc_items_create_entry = name == item,
		paramtype2 = "facedir",
		drawtype = "nodebox",
		paramtype = "light",
		node_box = { type = "fixed", fixed = { { -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 }, { -3 / 16, -3 / 16, 0.5, 3 / 16, 3 / 16, 9 / 16 } } }, -- cube + plug
		selection_box = { type = "regular" },
		collision_box = { type = "regular" },
		-- the orange edge of the top, bottom and sides points to the back, where power goes in
		tiles = { "redalert_monitor_edge.png", "redalert_monitor_edge.png^[transformR180", "redalert_monitor_edge.png^[transformR270", "redalert_monitor_edge.png^[transformR90",
			"redalert_monitor_back.png", big and quarter(part.col, part.row) or "redalert_monitor_front.png" },
		drop = item,
		groups = { pickaxey = 1, unmovable_by_piston = 1, not_in_creative_inventory = name ~= item and 1 or nil },
		is_ground_content = false,
		sounds = mcl_sounds.node_sound_metal_defaults(),
		_mcl_hardness = 2,
		_mcl_redstone = redstone_of(part.signal),
		_redalert = "machine",
		_redalert_port = back_of,
		_redalert_wants = function(pos)
			local g = screen_of(pos)
			if not is_on(g) or not vector.equals(leader_of(g), pos) then return false end
			scan(g)
			return true
		end,
		_redalert_units = function(pos)
			local g = screen_of(pos)
			local s = scans[hash(g.origin)]
			return g.n * g.n + (s and s.cam and 1 or 0)
		end,
		_redalert_step = monitor_step,
		on_place = name == BIG and place_big or nil,
		on_rotate = big and false or (rawget(_G, "screwdriver") and screwdriver.rotate_simple or nil),
		on_construct = function(pos) core.get_meta(pos):set_int("on", 1) end,
		after_destruct = after_destruct,
		on_rightclick = function(pos, node, clicker)
			if clicker and clicker:is_player() then C.monitor_form(clicker, pos) end
		end,
	})
end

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

local I, R, G = "mcl_core:iron_ingot", "mcl_redstone:redstone", "mcl_core:glass"
for _, lens in ipairs({ G, "mcl_panes:pane_natural_flat" }) do
	core.register_craft({ output = CAMERA, recipe = { { I, I, I }, { G, lens, R }, { I, I, I } } })
end
core.register_craft({ output = MONITOR, recipe = { { I, I, I }, { G, "mcl_redstone_lamp:lamp_off", G }, { I, R, I } } })
core.register_craft({ output = BIG, recipe = { { MONITOR, MONITOR }, { MONITOR, MONITOR } } })

C.set_on, C.choose =
	set_on, choose
