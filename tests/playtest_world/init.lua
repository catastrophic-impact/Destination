-- Installed as a worldmod of the play-test world (tests/redalert_testworld/make.sh). Builds once, then only greets.
local storage = core.get_mod_storage()
local function log(s) core.log("action", "[TESTWORLD] " .. s) end
local G = 8 -- flat ground level; rails sit on G + 1
local CART = "mcl_minecarts:redalert_bot_minecart"
local function P(x, y, z) return vector.new(x, G + y, z) end
local function N(p, name, p2) core.set_node(p, { name = name, param2 = p2 or 0 }) end
local guide = {
	"PLAYTEST: a Creative world (you can fly), always daytime, damage on. Signs say TEST 1 to TEST 13. /t 1 ... /t 13 takes you to a test, /tests lists what to look for, /hub = start.",
	"Gear and bots only use power for real in Survival (HQ > Game mode). Supply chest: next to where you start. /husk gives a target.",
}

local function line(x1, x2, z) for x = x1, x2 do N(P(x, 1, z), "mcl_minecarts:rail") end end
local function generator(p) N(p, "redalert:generator"); core.get_meta(p):get_inventory():set_stack("src", 1, ItemStack("mcl_core:coal_lump 64")) end
local function battery(p) N(p, "redalert:battery_0"); redalert.set_battery(p, 500, false) end
local function station(x, z, tube, selffuel) -- station rail; with tube: a Power Hopper under it feeding a barrel flush with the ground; selffuel: a redstone furnace + hopper + generator instead (logs > charcoal > power)
	N(P(x, 1, z), "redalert:station_rail")
	if tube and selffuel then
		N(P(x, 0, z), "redalert:power_hopper_side", core.dir_to_facedir(tube))
		local f = vector.add(P(x, 0, z), tube)
		N(f, "redalert:rsfurnace"); N(vector.offset(f, 0, -1, 0), "mcl_hoppers:hopper"); N(vector.offset(f, 0, -2, 0), "redalert:generator")
		for dy = 0, -2, -1 do N(vector.offset(f, 1, dy, 0), "redalert:battery_0") end
		redalert.set_battery(vector.offset(f, 1, -1, 0), 400, false)
		local hinv = core.get_meta(P(x, 0, z)):get_inventory() -- the hopper takes only logs from the bot: spare saplings and leaf drops would jam the furnace
		hinv:set_stack("filter", 1, ItemStack("mcl_trees:tree_oak")); hinv:set_stack("filter", 2, ItemStack("mcl_trees:tree_birch"))
		if selffuel == "net" then -- two more batteries tie the rail itself to the chain's network (the only power here)
			local r = P(x, 1, z)
			N(vector.offset(r, 0, 0, 1), "redalert:battery_0"); N(vector.offset(r, 0, -1, 1), "redalert:battery_0")
		end
	elseif tube then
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
local function items()
	local list = {}
	for name, def in pairs(core.registered_items) do
		if name:sub(1, 9) == "redalert:" and not redalert.powered.gear[name] and core.get_item_group(name, "not_in_creative_inventory") == 0 and def.description ~= "" then list[#list + 1] = name end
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
		if item:sub(1, 5) == "text:" then self.object:set_properties({ nametag = item:sub(6) }) return end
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
	N(P(40, 2, 2), "redalert:monitor", 0)
	for _, b in ipairs({ { "", 56, 2 }, { "_10", 57, 2 }, { "_01", 56, 3 }, { "_11", 57, 3 } }) do N(P(b[2], b[3], 2), "redalert:monitor_big" .. b[1], 0) end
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
	redalert.monitor_choose(P(40, 2, 2), P(19, 4, 11))
	redalert.monitor_choose(P(56, 2, 2), P(64, 3, 6))
end
local function check_cameras()
	for _, m in ipairs({ P(40, 2, 2), P(56, 2, 2) }) do
		local g, cams = redalert.monitor_group(m), redalert.monitor_cameras(m)
		local at = {}
		for _, c in ipairs(cams) do at[#at + 1] = core.pos_to_string(c) end
		log("screen " .. g.n .. "x" .. g.n .. " at " .. core.pos_to_string(m) .. ": " .. #cams .. " cameras " .. table.concat(at, " "))
	end
end

---------------------------------------------------------------- the test yard (west of the start): one station per thing to test
local function chest(x, y, z, list)
	local p = P(x, y, z)
	N(p, "mcl_chests:chest_small", 0)
	local inv = core.get_meta(p):get_inventory()
	inv:set_size("main", 27)
	for _, item in ipairs(list) do
		local stack = ItemStack(item)
		if core.registered_items[stack:get_name()] then inv:add_item("main", stack) else log("unknown item " .. stack:get_name()) end
	end
	return inv
end
local function sign(x, y, z, text) core.add_entity(P(x, y, z), "redalert_testworld:label", "text:" .. text) end
local function power(x, z) battery(P(x, 1, z)); generator(P(x, 1, z + 1)) end
local function cell(tier, charge) return redalert.cell_set(ItemStack("redalert:cell_" .. tier), charge or redalert.cell_capacity("redalert:cell_" .. tier)) end
local function gear(name, charge)
	local s = ItemStack("redalert:powered_" .. name)
	return redalert.gear_set(s, charge or redalert.powered.gear[s:get_name()].cap)
end
local TIERS, TOOLS, ARMOUR = { "iron", "gold", "diamond", "netherite" }, { "pick", "axe", "shovel", "hoe", "sword" }, { "helmet", "chestplate", "leggings", "boots" }
local tool_cart
local function yard_cart(id, pos, dir, tools)
	local o = core.add_entity(pos, "mcl_minecarts:redalert_" .. id .. "_minecart")
	local e = o:get_luaentity()
	e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
	e._redalert_dir = dir
	redalert.cart_give_battery(e, "iron")
	for list, item in pairs(tools) do redalert.cart_give_tool(e, list, item) end
	return { obj = o, e = e }
end
local carts = {}

local function gear_station()
	local x, z = -46, -10
	sign(x, 3, z, "GEAR: Power Station")
	N(P(x, 1, z), "redalert:power_station"); power(x - 1, z); N(P(x - 1, 1, z + 2), "redalert:solar")
	local mats = { "mcl_core:iron_ingot 64", "mcl_core:gold_ingot 64", "mcl_core:diamond 64", "mcl_nether:netherite_ingot 32", "mcl_core:stick 32", cell("iron", 0), cell("gold", 0), cell("copper") }
	for _, t in ipairs(TIERS) do mats[#mats + 1] = cell(t) end
	for _, s in ipairs({ "mcl_farming:bread 64", "mcl_core:coal_lump 64", "mcl_crafting_table:crafting_table", "mcl_torches:torch 32" }) do mats[#mats + 1] = s end
	chest(x + 2, 1, z, mats); sign(x + 2, 2.2, z, "materials + food")
	local tools, armour = {}, {}
	for _, t in ipairs(TIERS) do
		for _, k in ipairs(TOOLS) do tools[#tools + 1] = gear(k .. "_" .. t) end
		for _, k in ipairs(ARMOUR) do armour[#armour + 1] = gear(k .. "_" .. t) end
	end
	chest(x + 4, 1, z, tools); sign(x + 4, 2.6, z, "full tools")
	chest(x + 6, 1, z, armour); sign(x + 6, 2.2, z, "full armour")
	local low = { gear("pick_iron", 3), gear("sword_iron", 3), gear("hoe_iron", 2), cell("iron", 30) }
	for _, k in ipairs(ARMOUR) do low[#low + 1] = gear(k .. "_iron", 3) end
	chest(x + 8, 1, z, low); sign(x + 8, 2.6, z, "nearly empty")
	-- things to dig, till and bump into
	for dx = -9, -6 do for y = 1, 3 do N(P(x + dx, y, z + 1), "mcl_core:stone") N(P(x + dx, y, z + 2), y == 1 and "mcl_core:dirt" or "mcl_trees:tree_oak") end end
	for dx = -9, -6 do N(P(x + dx, 0, z - 2), "mcl_core:dirt") end
	N(P(x + 11, 0, z), "mcl_core:sand"); N(P(x + 11, 1, z), "mcl_core:cactus"); sign(x + 11, 2.4, z, "cactus: a safe hit")
end

local function grind_station()
	local x, z = -46, 4
	sign(x, 3, z, "GRINDER")
	N(P(x, 1, z), "redalert:grinder"); power(x - 1, z)
	chest(x + 2, 1, z, { "mcl_farming:wheat_item 16", "mcl_core:cobble 16", "mcl_core:gravel 16", "mcl_core:sandstone 8", "mcl_core:reeds 8", "mcl_mobitems:bone 8", "mcl_mobitems:blaze_rod 4",
		"mcl_nether:quartz_block 4", "mcl_flowers:poppy 8", "mcl_flowers:dandelion 8", "mcl_flowers:sunflower 4", "mcl_wool:white 8", "mcl_wool:red 8",
		"mcl_raw_ores:raw_iron 8", "mcl_raw_ores:raw_gold 8", "mcl_copper:raw_copper 8" })
	sign(x + 2, 2.2, z, "things to grind")
end

local function sort_station()
	local x, z = -58, 4
	sign(x, 4, z, "SORTING: set samples first, then fill the top chest")
	N(P(x, 0, z), "mcl_barrels:barrel_closed", 1); N(P(x, 1, z), "redalert:power_hopper"); chest(x, 2, z, {}); power(x - 1, z)
	chest(x + 3, 1, z, { "mcl_core:cobble 32", "mcl_core:dirt 32", "mcl_core:iron_ingot 16", "mcl_core:coal_lump 16", "mcl_farming:wheat_item 16", "mcl_wool:red 8", "mcl_wool:white 8", "mcl_tools:pick_iron" })
	sign(x + 3, 2.2, z, "mixed items")
end

local function farm_station()
	local z = 18
	sign(-45, 4, z, "FARM BOT: waits for your punch (west)")
	line(-62, -45, z)
	station(-44, z); power(-43, z)
	station(-63, z); power(-64, z)
	for x = -60, -50 do
		for _, dz in ipairs({ -4, 3 }) do N(P(x, 0, z + dz), "mcl_core:water_source") end
		for _, dz in ipairs({ -2, -1, 1 }) do N(P(x, 0, z + dz), "mcl_farming:soil_wet"); N(P(x, 1, z + dz), "mcl_farming:wheat") end
	end
	sign(-55, 2.4, z - 2, "this row is 2 from the track: must stay")
	N(P(-47, 0, z + 1), "mcl_core:sand"); N(P(-47, 1, z + 1), "mcl_core:cactus"); sign(-47, 2.6, z + 1, "bot must drive past")
	-- nether wart on soul sand (one ripe, one young) and sweet berry bushes (one ripe, one not), both touching the track
	N(P(-49, 0, z + 1), "mcl_nether:soul_sand"); N(P(-49, 1, z + 1), "mcl_nether:nether_wart", 3)
	N(P(-48, 0, z + 1), "mcl_nether:soul_sand"); N(P(-48, 1, z + 1), "mcl_nether:nether_wart_1", 3)
	N(P(-49, 1, z - 1), "mcl_farming:sweet_berry_bush_3", 3); N(P(-48, 1, z - 1), "mcl_farming:sweet_berry_bush_2", 3)
	sign(-48.5, 2.6, z - 1, "wart + berries: ripe ones taken, young ones left")
	carts.farm = yard_cart("bot", P(-44, 1, z), vector.new(-1, 0, 0), { tool = "mcl_farming:hoe_iron" })
end

local function bots_station()
	local x, z = -30, 26
	sign(x, 4, z, "BOTS: Bot Station and supply chest; bots ride rails; /husk gives a target")
	for dx = -4, 4 do for dz = -2, 3 do N(P(x + dx, 0, z + dz), "mcl_core:stonebrick") end end
	N(P(x, 1, z), "redalert:bot_station", 0); battery(P(x, 1, z + 1)); generator(P(x + 1, 1, z + 1))
	chest(x + 3, 1, z, { "redalert:bot", "redalert:bot", "redalert:bot", "redalert:bot", "redalert:bot", "redalert:cell_iron 4", "redalert:cell_diamond",
		"mcl_core:iron_ingot 32", "mcl_redstone:redstone 32", "redalert:wire 8", "mcl_core:diamond 8", "mcl_minecarts:rail 64", "mcl_tools:axe_iron", "mcl_farming:hoe_iron", "mcl_tools:pick_iron", "mcl_bows:bow", "redalert:bot_station" })
	sign(x + 3, 2.2, z, "bots, parts, tools, rails")
end

local function mine_station()
	local z = 28
	sign(-60, 4, z, "MINING BOT: waits for your punch (west)")
	for x = -90, -71 do for dz = -3, 3 do for y = 1, 5 do N(P(x, y, z + dz), "mcl_core:stone") end end end
	for _, o in ipairs({ { -72, 1, 0, "mcl_core:stone_with_coal" }, { -72, 2, 1, "mcl_core:stone_with_coal" }, { -73, 1, -1, "mcl_core:stone_with_iron" }, { -74, 2, 0, "mcl_core:stone_with_diamond" },
		{ -75, 1, 1, "mcl_core:stone_with_redstone" }, { -76, 2, -1, "mcl_core:stone_with_coal" }, { -77, 1, 0, "mcl_core:stone_with_lapis" } }) do N(P(o[1], o[2], z + o[3]), o[4]) end
	line(-70, -61, z)
	station(-60, z); power(-59, z)
	carts.mine = yard_cart("bot", P(-60, 1, z), vector.new(-1, 0, 0), { tool = "mcl_tools:pick_iron", track = "mcl_minecarts:rail 64" })
end

local function wire_station()
	local x, z = -80, -12
	sign(x + 3, 7, z, "WIRES: floor, up the wall, onto the ceiling")
	for dz = -2, 2 do
		for y = 1, 5 do N(P(x, y, z + dz), STONE) end
		for dx = 1, 4 do N(P(x + dx, 5, z + dz), STONE) end
	end
	battery(P(x + 5, 1, z)); generator(P(x + 6, 1, z))
	for dx = 1, 4 do N(P(x + dx, 1, z), WIRE) end
	for y = 2, 4 do N(P(x + 1, y, z), "redalert:wire_face_xn") end
	for dx = 2, 3 do N(P(x + dx, 4, z), "redalert:wire_face_up") end
	N(P(x + 4, 4, z), "mcl_redstone_lamp:lamp_off"); N(P(x + 4, 3, z), "mcl_redstone_torch:redstoneblock")
end

local function camera_lamps()
	-- a lamp on top of each screen shows the motion signal; its power comes from a wire on the battery behind
	N(P(40, 3, 3), WIRE); N(P(40, 3, 2), "mcl_redstone_lamp:lamp_off")
	battery(P(56, 3, 3)); N(P(56, 4, 3), WIRE); N(P(56, 4, 2), "mcl_redstone_lamp:lamp_off")
end

---------------------------------------------------------------- 1.0.3 play-test stations (south of the yard, z >= 40)
local function pad(x1, x2, z1, z2) for x = x1, x2 do for z = z1, z2 do N(P(x, 0, z), "mcl_core:stonebrick") end end end
local function sentry_station()
	local z = 50
	pad(-42, -14, 38, 60)
	sign(-28, 5, 44, "SENTRY BOTS: bow, crossbow, and one set Friendly. Bolts: bow 4 damage, crossbow 6")
	line(-38, -16, z); station(-38, z); power(-39, z)
	local bars = core.registered_nodes["mcl_panes:bar_flat"] and "mcl_panes:bar_flat" or "mcl_core:glass"
	for _, hx in ipairs({ -32, -22 }) do -- two husks in bar pens (bolts fly through bars), 5 blocks south of the line
		for dx = -1, 1 do for dz = -1, 1 do
			if math.abs(dx) == 1 or math.abs(dz) == 1 then N(P(hx + dx, 1, z + 6 + dz), bars); N(P(hx + dx, 2, z + 6 + dz), bars) end
		end end
		core.add_entity(P(hx, 1, z + 6), "mobs_mc:husk")
	end
	local function bot(x, tool, opts)
		local c = yard_cart("bot", P(x, 1, z), vector.new(1, 0, 0), { tool = tool })
		c.e._redalert_opts = opts
		return c
	end
	bot(-36, "mcl_bows:bow", {}); bot(-34, "mcl_bows:crossbow", {})
	bot(-30, "mcl_bows:bow", { friendly = true })
	sign(-30, 2.6, z, "this one: Friendly to all players")
	chest(-18, 1, 46, { "redalert:bot 4", "redalert:cell_iron 4", "mcl_bows:bow", "mcl_bows:crossbow", "mcl_bows:arrow 64", "mcl_tools:axe_iron", "mcl_farming:hoe_iron", "mcl_tools:pick_iron", "mcl_minecarts:rail 64", "redalert:station_rail 4", "redalert:battery_0 2", "redalert:generator 2", "redalert:wire 16", "mcl_core:coal_lump 64" })
	sign(-18, 2.4, 46, "spare bots, cells, items, rails")
	-- grip: idle bots (no battery) holding the items; compare the way each is held
	line(-30, -24, 41)
	for i, tool in ipairs({ "mcl_tools:axe_iron", "mcl_farming:hoe_iron", "mcl_tools:pick_iron", "mcl_bows:bow", "mcl_bows:crossbow" }) do
		local o = core.add_entity(P(-31 + i * 2 - 1, 1, 41), "mcl_minecarts:redalert_bot_minecart")
		local e = o:get_luaentity()
		e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
		redalert.cart_give_tool(e, "tool", tool)
	end
	line(-31, -20, 41)
	sign(-26, 3, 41, "GRIP: axe, hoe, pickaxe, bow, crossbow held by idle bots. Look from the side")
end

local function gear_rack()
	local x, z = -8, 44
	pad(x - 2, x + 8, z - 2, z + 2)
	sign(x + 3, 3.2, z, "POWER BOWS + CROSSBOWS (all 5 metals, full) and cells")
	local list = {}
	for _, t in ipairs({ "copper", "iron", "gold", "diamond", "netherite" }) do
		for _, k in ipairs({ "bow", "crossbow" }) do
			local name = "redalert:power_" .. k .. "_" .. t
			if core.registered_items[name] then list[#list + 1] = redalert.gear_set(ItemStack(name), redalert.powered.gear[name].cap) else log("no " .. name) end
		end
	end
	list[#list + 1] = "mcl_bows:arrow 64"
	chest(x + 3, 1, z, list)
	N(P(x + 6, 1, z), "mcl_core:cactus"); sign(x + 6, 2.6, z, "target: cactus")
end

local function dark_room()
	local x0, z0 = 6, 40
	sign(x0 + 6, 8, z0 - 2, "DARK ROOM: flashlights + spotlight. Go in, aim up/down/level")
	for x = x0, x0 + 14 do for z = z0, z0 + 14 do
		N(P(x, 0, z), "mcl_core:stonebrick")
		for y = 1, 5 do
			local wall = x == x0 or x == x0 + 14 or z == z0 or z == z0 + 14
			if y == 5 or (wall and not (z == z0 and x >= x0 + 6 and x <= x0 + 7 and y <= 2)) then N(P(x, y, z), "mcl_core:stonebrick") else N(P(x, y, z), "air") end
		end
	end end
	for dx = 3, 11, 4 do N(P(x0 + dx, 1, z0 + 9), "mcl_core:stonebrick"); N(P(x0 + dx, 2, z0 + 9), "mcl_core:stonebrick") end -- pillars to light up
	local l = { "mcl_core:coal_lump 16", "redalert:spotlight 2", "redalert:battery_0 2", "redalert:wire 16", "redalert:generator 2", "redalert:solar 2" }
	for _, t in ipairs({ "copper", "iron", "gold", "diamond", "netherite" }) do
		local n = "redalert:flashlight_" .. t
		if core.registered_items[n] then table.insert(l, 1, redalert.gear_set(ItemStack(n), redalert.powered.gear[n].cap)) else log("no " .. n) end
	end
	chest(x0 + 6, 1, z0 - 1, l); sign(x0 + 6, 2.4, z0 - 1, "flashlights, spotlight, power")
end

local function capes_station()
	local x, z = 28, 44
	pad(x - 2, x + 24, z - 3, z + 3)
	sign(x + 2, 4, z, "CAPES: /skindependence, then F7 (third person). Run, jump, stop; look from the side and behind")
	for dx = 0, 22 do N(P(x + dx, 1, z - 3), "mcl_core:stonebrick") end
	N(P(x + 1, 1, z + 2), "mcl_armor_stand:armor_stand", 0)
	N(P(x + 3, 1, z + 2), "mcl_armor_stand:armor_stand", 0)
	local l = {}
	for _, n in ipairs({ "diamond", "netherite", "iron", "gold", "leather", "chain" }) do
		for _, k in ipairs({ "helmet", "chestplate", "leggings", "boots" }) do l[#l + 1] = "mcl_armor:" .. k .. "_" .. n end
	end
	chest(x + 5, 1, z + 2, l); sign(x + 5, 2.4, z + 2, "armour: wear a chestplate, does the cape clear it?")
end

local function menus_station()
	local x, z = 28, 56
	pad(x - 2, x + 8, z - 2, z + 2)
	sign(x, 3.4, z, "/hq : cards on the left, Mods / Your shortcuts tabs on the right. Also the inventory buttons")
	sign(x + 3, 2.4, z, "/wm : play a song, press Favorite at once, check the two cards")
	sign(x + 6, 3.4, z, "/skindependence : skin + cape screen")
end

local function village_pen()
	local x0, z0 = 44, 40
	for x = x0, x0 + 24 do for z = z0, z0 + 20 do
		local edge = x == x0 or x == x0 + 24 or z == z0 or z == z0 + 20
		if edge then for y = 1, 3 do N(P(x, y, z), "mcl_core:stonebrick") end end
	end end
	sign(x0 + 12, 5, z0 - 1, "VILLAGERS (16): turn dynamic shadows on in Settings, walk the wall, report stutter")
	for i = 0, 15 do core.add_entity(P(x0 + 4 + (i % 4) * 5, 1, z0 + 4 + math.floor(i / 4) * 4), "mobs_mc:villager") end
	for _, d in ipairs({ { 8, 8 }, { 16, 8 }, { 8, 14 }, { 16, 14 } }) do -- small houses to cast shadows
		for dx = 0, 3 do for dz = 0, 3 do for y = 1, 3 do
			if y == 3 or dx == 0 or dx == 3 or dz == 0 or dz == 3 then N(P(x0 + d[1] + dx, y, z0 + d[2] + dz), "mcl_core:wood") end
		end end end
	end
end

local function tsign(n, x, z, y) sign(x, y or 5.6, z, "TEST " .. n) end

local function charge_station() -- TEST 1: Charging Rail
	local z = 72
	line(-58, -34, z)
	N(P(-46, 1, z), "redalert:charge_rail"); power(-46, z + 1)
	local function low(c, frac) redalert.cart_set_charge(c.e, c.e._redalert_cap * frac); return c end
	low(yard_cart("bot", P(-54, 1, z), vector.new(1, 0, 0), {}), 0.12)
	low(yard_cart("chest", P(-42, 1, z), vector.new(1, 0, 0), {}), 0.12)
	yard_cart("bot", P(-38, 1, z), vector.new(-1, 0, 0), {})
	sign(-46, 3.4, z, "Charging Rail")
	sign(-46, 2.6, z - 2, "low bot charges and rolls on; punch the red cart (low) toward the rail; the full bot rolls over")
	chest(-50, 1, z - 2, { "redalert:charge_rail 4", "redalert:bot 2", "redalert:chest_cart", "redalert:cell_iron 4", "mcl_minecarts:rail 32", "redalert:battery_0 2", "redalert:generator", "redalert:wire 16", "mcl_core:coal_lump 32" })
	tsign(1, -46, z)
end

local function chain_station() -- TEST 2: a forester whose wood powers its own rail (logs > furnace > charcoal > generator)
	local z = 76
	line(-14, 14, z); line(-14, 14, z + 12)
	for dz = 1, 11 do N(P(-14, 1, z + dz), "mcl_minecarts:rail"); N(P(14, 1, z + dz), "mcl_minecarts:rail") end
	station(0, z, vector.new(0, 0, -1), "net") -- the only power here is the chain: no coal, no solar
	tree(-10, z + 13, "oak"); tree(-3, z + 13, "birch"); tree(4, z + 13, "oak"); tree(11, z + 13, "birch"); tree(-7, z + 11, "oak"); tree(7, z + 11, "oak")
	local o, e = cart(P(0, 1, z), vector.new(1, 0, 0), 12)
	carts.chain = { obj = o, e = e } -- only the verify run punches it
	redalert.cart_give_battery(e, "iron"); redalert.cart_give_tool(e, "tool", "mcl_tools:axe_iron")
	sign(0, 3.4, z, "Self-powered forester: punch the bot")
	sign(0, 2.4, z - 3, "logs > furnace > charcoal > generator > this rail")
	tsign(2, 0, z, 6.4)
end

local function tag_tests()
	tsign(3, -45, 18, 6.2); tsign(4, 0, 8, 6.2); tsign(5, -60, 28, 6.2); tsign(6, -28, 44, 6.6); tsign(7, -5, 44, 4.6); tsign(8, 19, 38, 6.6)
	tsign(9, 30, 44, 5.4); tsign(10, 28, 56, 4.6); tsign(11, 56, 39, 6.4); tsign(12, -30, 26, 5.2)
	tsign(13, -46, -10, 4.4); tsign(13, -46, 4, 4.4); tsign(13, -58, 4, 5.4); tsign(13, -77, -12, 8); tsign(13, 40, 2, 4.2)
end

local function yard()
	for x = -74, -36 do N(P(x, 0, -4), "mcl_core:stonebrick") end
	gear_station(); grind_station(); sort_station(); farm_station(); bots_station(); mine_station(); wire_station(); camera_lamps()
	sentry_station(); gear_rack(); dark_room(); capes_station(); menus_station(); village_pen(); charge_station(); chain_station(); tag_tests()
end

local function build()
	for x = -94, 185 do for z = -22, 120 do
		if x <= 72 or (z >= -8 and z <= 8) then
		for y = -4, -1 do N(P(x, y, z), "mcl_core:dirt") end
		N(P(x, 0, z), "mcl_core:dirt_with_grass")
		for y = 1, 22 do N(P(x, y, z), "air") end
		end
	end end
	-- forest loop
	line(-14, 14, 8); line(-14, 14, 20)
	for z = 9, 19 do N(P(-14, 1, z), "mcl_minecarts:rail"); N(P(14, 1, z), "mcl_minecarts:rail") end
	station(0, 8, vector.new(0, 0, -1), true)
	battery(P(0, 1, 9)); generator(P(1, 1, 9)); N(P(-1, 1, 9), "redalert:solar")
	tree(-8, 21, "oak"); tree(-8, 19, "oak"); tree(0, 21, "birch"); tree(8, 19, "birch"); tree(15, 14, "oak")
	for z = 12, 16 do for y = 1, 3 do N(P(-15, y, z), "mcl_trees:tree_oak") end end
	for y = 1, 6 do N(P(4, y, 21), "mcl_trees:tree_jungle") end -- a jungle trunk with cocoa pods: the forester picks them first
	for _, d in ipairs({ { 1, 0, 3, 3 }, { -1, 0, 4, 2 }, { 0, 1, 5, 1 } }) do
		N(P(4 + d[1], d[3], 21 + d[2]), "mcl_cocoas:cocoa_" .. d[4], core.dir_to_facedir(vector.new(-d[1], 0, -d[2])))
	end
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
	for _, item in ipairs({ "redalert:bot", "redalert:bot", "redalert:cell_iron 4", "redalert:chest_cart", "mcl_minecarts:minecart", "mcl_minecarts:chest_minecart", "mcl_minecarts:hopper_minecart",
		"screwdriver:screwdriver", "mcl_tools:axe_iron", "mcl_core:coal_lump 64", "mcl_trees:sapling_oak 32", "mcl_trees:sapling_birch 32", "mcl_bone_meal:bone_meal 64",
		"mcl_minecarts:rail 64", "mcl_minecarts:golden_rail 16", "redalert:station_rail 16", "redalert:battery_0 8", "redalert:wire 64", "redalert:generator 4",
		"redalert:solar 8", "redalert:power_hopper 8", "mcl_hoppers:hopper 4", "mcl_chests:chest 16", "mcl_redstone_torch:redstone_torch_on 16" }) do
		if core.registered_items[ItemStack(item):get_name()] then inv:add_item("main", item) else log("unknown item " .. item) end
	end
	display()
	screens()
	yard()
	local o, e = cart(P(0, 1, 8), vector.new(1, 0, 0), 4)
	redalert.cart_give_battery(e, "iron"); redalert.cart_give_tool(e, "tool", "mcl_tools:axe_iron")
	return o, e
end

local function count_logs(a, b) return #core.find_nodes_in_area(a, b, { "group:tree" }) end
local function barrel_items(p) local t = {}; for _, s in ipairs(core.get_meta(p):get_inventory():get_list("main") or {}) do if not s:is_empty() then t[#t + 1] = s:to_string() end end return table.concat(t, ", ") end

if storage:get_int("built") == 0 then
	core.after(1, function()
		local lo, hi = vector.new(-96, G - 8, -32), vector.new(187, G + 32, 125)
		local started = false
		core.emerge_area(lo, hi, function(_, _, left)
			if left > 0 or started then return end
			started = true
			core.after(2, function()
				for x = -96, 176, 16 do for z = -32, 125, 16 do for y = 0, 16, 16 do core.forceload_block(vector.new(x, y, z), true, -1) end end end
				core.after(2, function()
					local obj, e = build()
					storage:set_int("built", 1)
					core.after(1, check_cameras)
					core.set_timeofday(0.35)
					log("built; forest loop logs " .. count_logs(P(-14, 1, 9), P(15, 12, 24)))
					if not core.settings:get_bool("testworld_verify") then
						core.after(3, function()
							for x = -96, 176, 16 do for z = -32, 125, 16 do for y = 0, 16, 16 do core.forceload_free_block(vector.new(x, y, z), true) end end end
							local n = {}
							for _, o in ipairs(core.get_objects_inside_radius(vector.new(20, G, 40), 120)) do local e = o:get_luaentity(); if e then n[e.name] = (n[e.name] or 0) + 1 end end
							for k, v in pairs(n) do if not k:find("label") then log("entity " .. k .. " x" .. v) end end
							log("DONE"); core.request_shutdown()
						end)
						return
					end
					core.after(8, function() -- the bots corner: the station on a powered network
						local bs = P(-30, 1, 26)
						local charge, alive = redalert.charge_at(bs)
						log("bots: station " .. core.get_node(bs).name .. " in network " .. tostring(redalert.in_network(bs)) .. ", charge " .. tostring(charge) .. " alive " .. tostring(alive))
					end)
					-- trial run: a second cart on the back-and-forth line, then watch
					local o2, e2
					core.after(1, function() o2, e2 = cart(P(-14, 1, -10), vector.new(1, 0, 0)) end)
					redalert.motion_set(P(64, 3, 6), "on", true); redalert.motion_set(P(64, 3, 6), "others", true)
					core.after(30, function() -- stands in for the player's punch
						for id, c in pairs(carts) do
							log("punch " .. id .. " found=" .. tostring(c.e._redalert_found) .. " charge " .. tostring(c.e._redalert_charge))
							c.e._redalert_dir = vector.new(-1, 0, 0); c.obj:set_velocity(vector.new(-3, 0, 0))
						end
					end)
					for i = 1, 24 do core.after(i * 15, function()
						for n, c in ipairs({ { obj, e }, { o2, e2 } }) do
							local p = c[1]:get_pos()
							log(string.format("t=%d cart%d %s charge %d speed %.1f job %s", i * 15, n, p and core.pos_to_string(vector.round(p)) or "gone", c[2]._redalert_charge,
								p and vector.length(c[1]:get_velocity()) or 0, tostring(c[2]._redalert_job ~= nil)))
						end
						local fi, gi = core.get_meta(P(0, 0, 7)):get_inventory(), core.get_meta(P(0, -2, 7)):get_inventory()
						log("loop chain: furnace src " .. fi:get_stack("src", 1):to_string() .. " dst " .. fi:get_stack("dst", 1):to_string() .. " generator " .. gi:get_stack("src", 1):to_string() .. " | line barrel: " .. barrel_items(P(14, 0, -11)))
						do
							local rail = P(0, 1, 76)
							local fi, gi = core.get_meta(P(0, 0, 75)):get_inventory(), core.get_meta(P(0, -2, 75)):get_inventory()
							local ch, alive = redalert.charge_at(rail)
							log("chain2: net " .. tostring(ch) .. " alive " .. tostring(alive) .. " furnace src " .. fi:get_stack("src", 1):to_string() .. " dst " .. fi:get_stack("dst", 1):to_string() .. " generator " .. gi:get_stack("src", 1):to_string())
							local ob = core.get_objects_inside_radius(P(0, 1, 82), 20)
							for _, o in ipairs(ob) do local l = o:get_luaentity(); if l and l.name == CART then log("chain2 bot at " .. core.pos_to_string(vector.round(o:get_pos())) .. " charge " .. tostring(l._redalert_charge) .. " logs " .. tostring(#core.find_nodes_in_area(P(-16, 1, 76), P(16, 12, 92), "group:tree"))) end end
							local cp = P(-46, 1, 72)
							for _, o in ipairs(core.get_objects_inside_radius(P(-46, 1, 72), 14)) do local l = o:get_luaentity(); if l and l._redalert_charge then log("charge2 " .. l.name:gsub("^.*redalert_", "") .. " x=" .. string.format("%.1f", o:get_pos().x) .. " charge " .. l._redalert_charge .. " held " .. tostring(redalert.station_holds(l))) end end
						end
						for id, c in pairs(carts) do local p = c.obj:get_pos(); log(id .. " at " .. (p and core.pos_to_string(vector.round(p)) or "gone") .. " charge " .. tostring(c.e._redalert_charge)) end
						local function name(x, y, z) return core.get_node(P(x, y, z)).name:gsub("^[^:]+:", "") end
						log("lamps: wires " .. name(-76, 4, -12) .. " screen " .. name(40, 3, 2) .. " large " .. name(56, 4, 2) .. " wire " .. name(-78, 4, -12) .. " p2 " .. core.get_node(P(-78, 4, -12)).param2)
						log("farm wheat row near " .. #core.find_nodes_in_area(P(-60, 1, 17), P(-50, 1, 17), "mcl_farming:wheat") .. " far " .. #core.find_nodes_in_area(P(-60, 1, 16), P(-50, 1, 16), "mcl_farming:wheat") .. " cactus " .. name(-47, 1, 19))
						log("station " .. name(-46, 1, -10) .. " hopper " .. name(-58, 1, 4) .. " gear cactus " .. name(-35, 1, -10) .. " mine front " .. name(-71, 1, 28) .. " " .. name(-72, 1, 28))
						log("wall logs " .. count_logs(P(-15, 1, 12), P(-15, 3, 16)))
						if i == 24 then log("DONE"); core.request_shutdown() end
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
local TESTS = {
	"1. Charging Rail: the low bot and low red cart stop on the rail, charge (light turns green) and roll on; the full bot rolls over without stopping. Status line in the bot window?",
	"2. Self-powered forester: punch the bot. It chops, unloads logs at the rail, the furnace makes charcoal, the generator burns it, the rail charges the bot. Watch the battery fill.",
	"3. Farm bot: punch it. Ripe nether wart (replanted) and ripe berries taken, young ones and far rows left, drives past the cactus.",
	"4. Forest loop: the bot chops and replants; the jungle trunk's cocoa pods are picked before the log goes. Chop sound and particles?",
	"5. Mining bot: punch it. It lays rail, looks, pauses, rolls on. Open it: 1-slot rail list, Pick up track. Does it come back and wait?",
	"6. Sentry bots: bow, crossbow, one Friendly. Punch to set direction, they shoot the husks. Idle bots show the grip of axe, hoe, pickaxe, bow, crossbow.",
	"7. Power Bows + Crossbows: draw time, look, cost 2 / 3, shoot the cactus.",
	"8. Dark room: flashlights (5 metals) and spotlight, aim level / up / down.",
	"9. Capes: /skindependence, F7, run and stop. Swing and settle without snapping? Wear a chestplate. Armour stands.",
	"10. HQ and Wave Matrix: /hq (cards left, tabs right, inventory buttons), /wm (song, Favorite at once).",
	"11. Villagers: dynamic shadows ON, walk the wall for a minute: stutter? Then OFF.",
	"12. Bot Station: build bots, a chest beside a powered Station Rail (unloads), loot bot (no item).",
	"13. Older items: gear (Power Station), grinder, sorter, wires, cameras and screens (/cameras, /gear ...).",
}
core.register_chatcommand("tests", { description = "Showcase: what to test", func = function(name) for _, l in ipairs(TESTS) do core.chat_send_player(name, l) end return true end })
local TP = { { -46, 68 }, { 0, 72 }, { -43, 15 }, { 0, 4 }, { -62, 24 }, { -28, 56, 180 }, { -5, 47, 180 }, { 13, 38 }, { 30, 47, 270 }, { 30, 53 }, { 56, 37 }, { -30, 22 }, { -42, -14 } }
core.register_chatcommand("t", { params = "<1-13>", description = "Go to test number N", func = function(name, param)
	local t = TP[tonumber(param) or 0]
	if not t then return false, "usage: /t 1 ... /t " .. #TP end
	return go(name, P(t[1], 1.5, t[2]), t[3] or 0)
end })
for cmd, t in pairs({ gear = { -42, -14 }, grind = { -45, 0 }, sort = { -57, 0 }, farm = { -43, 15 }, bots = { -30, 22, 0 }, mine = { -62, 24 }, wires = { -73, -17, 45 }, sentry = { -28, 56, 180 }, bows = { -5, 47, 180 }, dark = { 13, 38, 0 }, capes = { 30, 47, 270 }, menus = { 30, 53, 0 }, village = { 56, 37, 0 } }) do
	core.register_chatcommand(cmd, { description = "Showcase: go to the " .. cmd .. " test", func = function(name) return go(name, P(t[1], 1.5, t[2]), t[3] or 0) end })
end
core.register_chatcommand("husk", { description = "Showcase: a husk in front of you (it attacks in Survival)", func = function(name)
	local p = core.get_player_by_name(name)
	if p then local d = core.yaw_to_dir(p:get_look_horizontal()); core.add_entity(vector.add(p:get_pos(), vector.new(d.x * 4, 0.5, d.z * 4)), "mobs_mc:husk") end
	return true
end })
local clock = 0
core.register_globalstep(function(dt) -- always day: solar panels work and no night mobs
	clock = clock + dt
	if clock > 10 then clock = 0; core.set_timeofday(0.4) end
end)
core.register_on_joinplayer(function(player)
	local name, meta = player:get_player_name(), player:get_meta()
	core.after(4, function()
		local p = core.get_player_by_name(name)
		if not p then return end
		if p:get_meta():get_int("testworld_seen") == 0 then hub(p); p:get_meta():set_int("testworld_seen", 1) end
		tell(name)
	end)
end)
