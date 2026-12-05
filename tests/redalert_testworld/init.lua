-- Installed as a worldmod of the play-test world (tests/redalert_testworld/make.sh). Builds once, then only greets.
local storage = core.get_mod_storage()
local function log(s) core.log("action", "[TESTWORLD] " .. s) end
local G = 8 -- flat ground level; rails sit on G + 1
local CART = "mcl_minecarts:redalert_forester_minecart"
local function P(x, y, z) return vector.new(x, G + y, z) end
local function N(p, name, p2) core.set_node(p, { name = name, param2 = p2 or 0 }) end
local guide = {
	"RED ALERT TEST WORLD (type /guide to read this again, /hub to come back, /show for the display, /cameras for the screens)",
	"Supply chest: right here, next to where you start.",
	"NORTH: the forest loop. A Forester Cart charges on the Station Rail, then runs the loop, chops and replants. Its barrel is the open one in the ground just south of the station.",
	"NORTH-WEST of the loop: a log wall with no leaves. The cart must leave it alone.",
	"SOUTH: a back-and-forth line with a Station Rail at both ends; the east end unloads into a barrel. Put a cart on it facing the way it should go.",
	"WEST: a short practice line with one Station Rail: try placing carts facing different ways, and the screwdriver on a waiting cart.",
	"/show: one of every Red Alert block and cart, placed and named, with chests holding one of each.",
	"/cameras: LEFT-HAND single screen = camera over the forest loop + a far camera (about 130 blocks east, red house). 2x2 screen = animal pen from the side + from the front (this one swivels).",
	"Right-click a screen: switch it off/on, pick the camera, turn, tilt, swivel and change the view. Generators behind the screens are full of coal.",
}

local function line(x1, x2, z) for x = x1, x2 do N(P(x, 1, z), "mcl_minecarts:rail") end end
local function generator(p) N(p, "redalert:generator"); core.get_meta(p):get_inventory():set_stack("src", 1, ItemStack("mcl_core:coal_lump 64")) end
local function battery(p) N(p, "redalert:battery_0"); redalert.set_battery(p, 500, false) end
local function station(x, z, tube) -- station rail; with tube: a Power Hopper under it feeding a barrel flush with the ground
	N(P(x, 1, z), "redalert:station_rail")
	if tube then
		N(P(x, 0, z), "redalert:power_hopper_side", core.dir_to_facedir(tube))
		N(vector.add(P(x, 0, z), tube), "mcl_barrels:barrel_closed", 1)
		local p = vector.add(P(x, 0, z), tube)
		local def = core.registered_nodes["mcl_barrels:barrel_closed"]
		if def.on_construct then def.on_construct(p) end
	end
end
local function tree(x, z, kind)
	local p = P(x, 1, z)
	for _ = 1, 30 do
		N(p, "mcl_trees:sapling_" .. kind); mcl_trees.grow_tree(p, core.get_node(p))
		if core.get_node(p).name == "mcl_trees:tree_" .. kind then return end
	end
	log("tree did not grow at " .. core.pos_to_string(p))
end
local function cart(pos, dir, saplings)
	local obj = core.add_entity(pos, CART)
	local e = obj:get_luaentity()
	e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
	e._redalert_dir = dir
	if saplings then mcl_entity_invs.load_inv(e, 27):add_item("main", "mcl_trees:sapling_oak " .. saplings); mcl_entity_invs.save_inv(e) end
	return obj, e
end

---------------------------------------------------------------- one of everything, and the camera setups (east of the start)
local CARTS = { ["redalert:forester_cart"] = true }
local function items()
	local list = {}
	for name, def in pairs(core.registered_items) do
		if name:sub(1, 9) == "redalert:" and core.get_item_group(name, "not_in_creative_inventory") == 0 and def.description ~= "" then list[#list + 1] = name end
	end
	table.sort(list)
	return list
end
core.register_entity(":redalert_testworld:label", {
	initial_properties = { visual = "sprite", visual_size = { x = 0.4, y = 0.4 }, textures = { "blank.png" }, physical = false, pointable = false, static_save = true },
	on_activate = function(self, data)
		self.data = data or ""
		local item = self.data
		self.object:set_armor_groups({ immortal = 1 })
		if item == "" then return end
		local def = core.registered_items[item]
		local props = { nametag = ItemStack(item):get_short_description() }
		if def and not core.registered_nodes[item] then props.visual, props.wield_item, props.textures = "wielditem", item, { item } end
		self.object:set_properties(props)
	end,
	get_staticdata = function(self) return self.data end,
})
local function display()
	local list = items()
	log("display: " .. #list .. " items: " .. table.concat(list, " "))
	for i, name in ipairs(list) do
		local row, col = math.floor((i - 1) / 9), (i - 1) % 9
		local x, z = 34 + col * 4, -13 - row * 4
		N(P(x, 0, z), "mcl_core:stonebrick")
		local cartkind = name:match("^redalert:(.-)_cart$") or name:match("^mcl_minecarts:redalert_(.-)_minecart$")
		if cartkind then
			N(P(x, 1, z), "mcl_minecarts:rail")
			local ent = "mcl_minecarts:redalert_" .. cartkind .. "_minecart"
			if core.registered_entities[ent] then core.add_entity(P(x, 1, z), ent) else log("no cart entity for " .. name) end
		elseif core.registered_nodes[name] then
			N(P(x, 1, z), name, name == "redalert:camera" and 1 or 0)
		end
		core.add_entity(P(x, (core.registered_nodes[name] and 2.1 or 1.4) + col % 2 * 0.6, z), "redalert_testworld:label", name)
	end
	for c = 1, math.ceil(#list / 27) do
		local p = P(44 + c * 2, 1, -10)
		N(p, "mcl_chests:chest_small", 2)
		local inv = core.get_meta(p):get_inventory()
		inv:set_size("main", 27)
		for i = (c - 1) * 27 + 1, math.min(#list, c * 27) do inv:add_item("main", list[i]) end
	end
end

local WIRE, STONE = "redalert:wire", "mcl_core:stonebrick"
local function wire(x, y, z) if y > 1 then for h = 1, y - 1 do N(P(x, h, z), STONE) end end N(P(x, y, z), WIRE) end
local function run_wire(x1, z1, x2, z2) for x = math.min(x1, x2), math.max(x1, x2) do for z = math.min(z1, z2), math.max(z1, z2) do wire(x, 1, z) end end end
local function camera(x, y, z, yaw, pitch, swing)
	for h = 1, y - 1 do N(P(x, h, z), STONE) end
	local p = P(x, y, z)
	N(p, "redalert:camera", 1)
	local m = core.get_meta(p); m:set_int("yaw", yaw); m:set_int("pitch", pitch); m:set_int("swing", swing or 0)
	redalert.camera_turn(p, 0, 0)
end
local function screens()
	-- single screen at x 40, 2x2 at x 56..57; both face south, battery and generator behind
	for _, x in ipairs({ 39, 40, 41, 55, 56, 57, 58 }) do N(P(x, 1, 2), STONE) end
	for _, m in ipairs({ P(40, 2, 2), P(56, 2, 2), P(57, 2, 2), P(56, 3, 2), P(57, 3, 2) }) do N(m, "redalert:monitor", 0) end
	for _, x in ipairs({ 40, 56, 57 }) do
		N(P(x, 1, 3), STONE); N(P(x, 1, 4), STONE)
		battery(P(x, 2, 3)); generator(P(x, 2, 4))
	end
	-- single, camera 1: west side, along the ground to a three step post beside the forest loop, looking west
	wire(39, 2, 2); run_wire(38, 2, 22, 2); run_wire(22, 3, 22, 11); wire(21, 2, 11); wire(20, 3, 11)
	camera(19, 4, 11, 90, 15)
	-- single, camera 2: east side, a long line to the far house
	wire(41, 2, 2); run_wire(42, 2, 42, -1); run_wire(43, -1, 165, -1); wire(166, 2, -1)
	camera(167, 3, -1, 270, 15)
	for z = -5, 3 do for y = 1, 4 do N(P(178, y, z), (z == -5 or z == 3) and "mcl_core:brick_block" or "mcl_wool:red") end end
	N(P(178, 1, -1), "air"); N(P(178, 2, -1), "air"); N(P(178, 2, 1), "mcl_core:glass"); N(P(178, 2, -3), "mcl_core:glass")
	for z = -6, 4 do N(P(178, 5, z), "mcl_stairs:slab_wood") end
	tree(174, 3, "oak"); tree(174, -5, "birch")
	-- the animal pen
	for x = 59, 69 do for z = 9, 19 do if x == 59 or x == 69 or z == 9 or z == 19 then N(P(x, 1, z), "mcl_fences:fence") end end end
	for _, a in ipairs({ { "cow", 62, 12 }, { "cow", 66, 16 }, { "pig", 64, 14 }, { "sheep", 62, 17 }, { "sheep", 66, 12 }, { "chicken", 64, 11 }, { "chicken", 67, 14 } }) do
		local o = core.add_entity(P(a[2], 1, a[3]), "mobs_mc:" .. a[1])
		local e = o and o:get_luaentity()
		if e then e.persistent = true end
	end
	-- 2x2, camera 1: west side, up two steps, looking east into the pen
	wire(55, 2, 2); run_wire(54, 2, 54, 14); wire(55, 2, 14)
	camera(56, 3, 14, 270, 20)
	-- 2x2, camera 2: east side, looking north into the pen, swivelling
	wire(58, 2, 2); run_wire(59, 2, 64, 2); run_wire(64, 3, 64, 4); wire(64, 2, 5)
	camera(64, 3, 6, 0, 20, 45)
end
local function check_cameras()
	for _, m in ipairs({ P(40, 2, 2), P(56, 2, 2) }) do
		local g, cams = redalert.monitor_group(m), redalert.monitor_cameras(m)
		local at = {}
		for _, c in ipairs(cams) do at[#at + 1] = core.pos_to_string(c) end
		log("screen " .. g.n .. "x" .. g.n .. " at " .. core.pos_to_string(m) .. ": " .. #cams .. " cameras " .. table.concat(at, " "))
	end
end

local function build()
	for x = -30, 185 do for z = -22, 32 do
		if x <= 72 or (z >= -8 and z <= 8) then
		for y = -4, -1 do N(P(x, y, z), "mcl_core:dirt") end
		N(P(x, 0, z), "mcl_core:dirt_with_grass")
		for y = 1, 22 do N(P(x, y, z), "air") end
		end
	end end
	-- forest loop
	line(-14, 14, 8); line(-14, 14, 20)
	for z = 9, 19 do N(P(-14, 1, z), "mcl_minecarts:rail"); N(P(14, 1, z), "mcl_minecarts:rail") end
	station(0, 8, vector.new(0, 0, -1))
	battery(P(0, 1, 9)); generator(P(1, 1, 9)); N(P(-1, 1, 9), "redalert:solar")
	tree(-8, 21, "oak"); tree(-8, 19, "oak"); tree(0, 21, "birch"); tree(8, 19, "birch"); tree(15, 14, "oak")
	for z = 12, 16 do for y = 1, 3 do N(P(-15, y, z), "mcl_trees:tree_oak") end end
	-- back-and-forth line
	line(-13, 13, -10)
	station(-14, -10); battery(P(-15, 1, -10)); generator(P(-15, 1, -11))
	station(14, -10, vector.new(0, 0, -1)); battery(P(15, 1, -10)); generator(P(15, 1, -11))
	tree(-5, -9, "oak"); tree(-5, -11, "oak"); tree(5, -9, "birch")
	-- practice line
	line(-24, -8, 0); station(-16, 0); battery(P(-16, 1, 1)); N(P(-15, 1, 1), "redalert:solar")
	-- supplies
	local chest = P(2, 1, 1)
	N(chest, "mcl_chests:chest_small", 0)
	local inv = core.get_meta(chest):get_inventory()
	inv:set_size("main", 27)
	local charged = ItemStack("redalert:forester_cart"); charged:get_meta():set_int("charge", 200)
	inv:add_item("main", charged)
	for _, item in ipairs({ "redalert:forester_cart", "redalert:forester_cart", "mcl_minecarts:minecart", "mcl_minecarts:chest_minecart", "mcl_minecarts:hopper_minecart",
		"screwdriver:screwdriver", "mcl_tools:axe_iron", "mcl_core:coal_lump 64", "mcl_trees:sapling_oak 32", "mcl_trees:sapling_birch 32", "mcl_bone_meal:bone_meal 64",
		"mcl_minecarts:rail 64", "mcl_minecarts:golden_rail 16", "redalert:station_rail 16", "redalert:battery_0 8", "redalert:wire 64", "redalert:generator 4",
		"redalert:solar 8", "redalert:power_hopper 8", "mcl_hoppers:hopper 4", "mcl_chests:chest 16", "mcl_redstone_torch:redstone_torch_on 16" }) do
		if core.registered_items[ItemStack(item):get_name()] then inv:add_item("main", item) else log("unknown item " .. item) end
	end
	display()
	screens()
	return cart(P(0, 1, 8), vector.new(1, 0, 0), 4)
end

local function count_logs(a, b) return #core.find_nodes_in_area(a, b, { "group:tree" }) end
local function barrel_items(p) local t = {}; for _, s in ipairs(core.get_meta(p):get_inventory():get_list("main") or {}) do if not s:is_empty() then t[#t + 1] = s:to_string() end end return table.concat(t, ", ") end

if storage:get_int("built") == 0 then
	core.after(1, function()
		local lo, hi = vector.new(-32, G - 8, -32), vector.new(187, G + 32, 40)
		local started = false
		core.emerge_area(lo, hi, function(_, _, left)
			if left > 0 or started then return end
			started = true
			core.after(2, function()
				for x = -32, 176, 16 do for z = -32, 40, 16 do for y = 0, 16, 16 do core.forceload_block(vector.new(x, y, z), true, -1) end end end
				core.after(2, function()
					local obj, e = build()
					storage:set_int("built", 1)
					core.after(1, check_cameras)
					core.set_timeofday(0.35)
					log("built; forest loop logs " .. count_logs(P(-14, 1, 9), P(15, 12, 24)))
					if not core.settings:get_bool("testworld_verify") then
						core.after(3, function()
							for x = -32, 176, 16 do for z = -32, 40, 16 do for y = 0, 16, 16 do core.forceload_free_block(vector.new(x, y, z), true) end end end
							log("DONE"); core.request_shutdown()
						end)
						return
					end
					-- trial run: a second cart on the back-and-forth line, then watch
					local o2, e2
					core.after(1, function() o2, e2 = cart(P(-14, 1, -10), vector.new(1, 0, 0)) end)
					for i = 1, 12 do core.after(i * 15, function()
						for n, c in ipairs({ { obj, e }, { o2, e2 } }) do
							local p = c[1]:get_pos()
							log(string.format("t=%d cart%d %s charge %d speed %.1f job %s", i * 15, n, p and core.pos_to_string(vector.round(p)) or "gone", c[2]._redalert_charge,
								p and vector.length(c[1]:get_velocity()) or 0, tostring(c[2]._redalert_job ~= nil)))
						end
						log("loop barrel: " .. barrel_items(P(0, 0, 7)) .. " | line barrel: " .. barrel_items(P(14, 0, -11)))
						log("wall logs " .. count_logs(P(-15, 1, 12), P(-15, 3, 16)))
						if i == 12 then log("DONE"); core.request_shutdown() end
					end) end
				end)
			end)
		end)
	end)
end

local function hub(player) player:set_pos(vector.new(0, G + 1.5, -1)); player:set_look_horizontal(0) end
local function tell(name) for _, l in ipairs(guide) do core.chat_send_player(name, l) end end
local function go(name, pos, yaw) local p = core.get_player_by_name(name); if p then p:set_pos(pos); p:set_look_horizontal(math.rad(yaw)); p:set_look_vertical(0) end return true end
core.register_chatcommand("show", { description = "Test world: the display of every Red Alert block", func = function(name) return go(name, P(47, 1.5, -7), 180) end })
core.register_chatcommand("cameras", { description = "Test world: the camera screens", func = function(name) return go(name, P(48, 1.5, -9), 0) end })
core.register_chatcommand("guide", { description = "Test world guide", func = function(name) tell(name); return true end })
core.register_chatcommand("hub", { description = "Back to the test world start", func = function(name) local p = core.get_player_by_name(name); if p then hub(p) end return true end })
core.register_on_joinplayer(function(player)
	local name, meta = player:get_player_name(), player:get_meta()
	core.after(4, function()
		local p = core.get_player_by_name(name)
		if not p then return end
		if p:get_meta():get_int("testworld_seen") == 0 then hub(p); p:get_meta():set_int("testworld_seen", 1) end
		tell(name)
	end)
end)
