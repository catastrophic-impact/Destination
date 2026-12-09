-- Flashlights (copper, iron, gold, diamond, netherite): powered gear that lights where you look while it is in the hand or the
-- off-hand (beams.lua). 1 power per 2 seconds of light. Made in the Power Station: glass over two pieces of the metal.
local S = core.get_translator("redalert")
local GLASS = "mcl_core:glass"
local SECONDS_PER_POWER = 2
local LIFE = 0.5
local gear, bases = redalert.powered.gear, redalert.powered.bases

local TIERS = {
	{ id = "copper", metal = "mcl_copper:copper_ingot", title = S("Copper Flashlight") },
	{ id = "iron", metal = "mcl_core:iron_ingot", title = S("Iron Flashlight") },
	{ id = "gold", metal = "mcl_core:gold_ingot", title = S("Golden Flashlight") },
	{ id = "diamond", metal = "mcl_core:diamond", title = S("Diamond Flashlight") },
	{ id = "netherite", metal = "mcl_nether:netherite_ingot", title = S("Netherite Flashlight") },
}

for _, t in ipairs(TIERS) do
	local cap = redalert.cell_capacity("redalert:cell_" .. t.id)
	local full = "redalert:flashlight_" .. t.id
	local g = { full = full, empty = full .. "_empty", cap = cap, tier = t.id, type = "flashlight", title = t.title, own = true, flashlight = true, no_use = true }
	local m = t.metal
	local function column(x)
		local shape = { { "", "", "" }, { "", "", "" }, { "", "", "" } }
		shape[1][x], shape[2][x], shape[3][x] = GLASS, m, m
		return shape
	end
	g.shape, g.alt = column(2), { column(1), column(3) }
	gear[g.full], gear[g.empty], bases["redalert:shape_flashlight_" .. t.id] = g, g, g -- the key is not an item
	-- the turned image would hang lens-down on the body: others see this hidden item with the image as drawn (lens ahead)
	local body = full .. "_body"
	core.register_craftitem(body, { description = t.title, inventory_image = "redalert_flashlight_" .. t.id .. ".png", groups = { not_in_creative_inventory = 1 }, _doc_items_create_entry = false })
	local shared = {
		_mcl_wieldview_item = body,
		description = t.title,
		stack_max = 1,
		inventory_image = "redalert_flashlight_" .. t.id .. ".png",
		wield_image = "redalert_flashlight_" .. t.id .. ".png^[transformR90", -- turned: the lens points ahead, not at the sky
		_mcl_toollike_wield = true,
		_doc_items_longdesc = S("Lights what you look at, up to 24 blocks away, while you hold it or carry it in the off-hand. Uses 1 power every 2 seconds. Empty, it stays dark: recharge it in a Power Station. Holds @1 power.", cap),
	}
	core.register_tool(g.full, table.merge(shared, {
		_tt_help = S("Lights where you look (@1 power)", cap),
		groups = { offhand_item = 1, disable_repair = 1 },
	}))
	core.register_tool(g.empty, table.merge(shared, {
		_tt_help = S("Empty: recharge it in a Power Station"),
		groups = { offhand_item = 1, disable_repair = 1, not_in_creative_inventory = 1 },
		_doc_items_create_entry = false,
	}))
end

-- the charged flashlight a player holds: the stack and how to write it back
local function held(player)
	local stack = player:get_wielded_item()
	local g = gear[stack:get_name()]
	if g and g.flashlight and stack:get_name() == g.full then
		return stack, function(s) player:set_wielded_item(s, true) end
	end
	local inv = player:get_inventory()
	stack = inv:get_stack("offhand", 1)
	g = gear[stack:get_name()]
	if g and g.flashlight and stack:get_name() == g.full then
		return stack, function(s) inv:set_stack("offhand", 1, s) end
	end
end

local used = {} -- player name -> seconds of light not yet paid
local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 0.1 then return end
	local passed = timer
	timer = 0
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		local key = "flashlight:" .. name
		local stack, write = held(player)
		if stack and player:get_hp() > 0 then
			local eye = vector.offset(player:get_pos(), 0, player:get_properties().eye_height or 1.5, 0)
			redalert.beams.set(key, redalert.beams.trace(eye, player:get_look_dir()), LIFE)
			if not core.is_creative_enabled(name) then
				local t = (used[name] or 0) + passed
				if t >= SECONDS_PER_POWER then
					t = t - SECONDS_PER_POWER
					write(redalert.gear_set(stack, redalert.gear_charge(stack) - 1))
				end
				used[name] = t
			end
		else
			redalert.beams.clear(key)
		end
	end
end)
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	used[name] = nil
	redalert.beams.clear("flashlight:" .. name)
end)
