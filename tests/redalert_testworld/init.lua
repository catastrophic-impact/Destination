-- Installed as a worldmod of the play-test world (tests/redalert_testworld/make.sh). Builds once, then only greets.
local storage = core.get_mod_storage()
local function log(s) core.log("action", "[TESTWORLD] " .. s) end
local G = 8 -- flat ground level; rails sit on G + 1
local CART = "mcl_minecarts:redalert_forester_minecart"
local function P(x, y, z) return vector.new(x, G + y, z) end
local function N(p, name, p2) core.set_node(p, { name = name, param2 = p2 or 0 }) end
local guide = {
	"RED ALERT TEST WORLD (type /guide to read this again, /hub to come back)",
	"Supply chest: right here, next to where you start.",
	"NORTH: the forest loop. A Forester Cart charges on the Station Rail, then runs the loop, chops and replants. Its barrel is the open one in the ground just south of the station.",
	"NORTH-WEST of the loop: a log wall with no leaves. The cart must leave it alone.",
	"SOUTH: a back-and-forth line with a Station Rail at both ends; the east end unloads into a barrel. Put a cart on it facing the way it should go.",
	"WEST: a short practice line with one Station Rail: try placing carts facing different ways, and the screwdriver on a waiting cart.",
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

local function build()
	for x = -30, 30 do for z = -22, 32 do
		for y = -4, -1 do N(P(x, y, z), "mcl_core:dirt") end
		N(P(x, 0, z), "mcl_core:dirt_with_grass")
		for y = 1, 22 do N(P(x, y, z), "air") end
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
	return cart(P(0, 1, 8), vector.new(1, 0, 0), 4)
end

local function count_logs(a, b) return #core.find_nodes_in_area(a, b, { "group:tree" }) end
local function barrel_items(p) local t = {}; for _, s in ipairs(core.get_meta(p):get_inventory():get_list("main") or {}) do if not s:is_empty() then t[#t + 1] = s:to_string() end end return table.concat(t, ", ") end

if storage:get_int("built") == 0 then
	core.after(1, function()
		local lo, hi = vector.new(-32, G - 8, -32), vector.new(32, G + 32, 40)
		local started = false
		core.emerge_area(lo, hi, function(_, _, left)
			if left > 0 or started then return end
			started = true
			core.after(2, function()
				for x = -32, 32, 16 do for z = -32, 40, 16 do for y = 0, 16, 16 do core.forceload_block(vector.new(x, y, z), true, -1) end end end
				core.after(2, function()
					local obj, e = build()
					storage:set_int("built", 1)
					core.set_timeofday(0.35)
					log("built; forest loop logs " .. count_logs(P(-14, 1, 9), P(15, 12, 24)))
					if not core.settings:get_bool("testworld_verify") then
						core.after(1, function()
							for x = -32, 32, 16 do for z = -32, 40, 16 do for y = 0, 16, 16 do core.forceload_free_block(vector.new(x, y, z), true) end end end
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
