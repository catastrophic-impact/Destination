-- Powered tools: the iron, gold, diamond and netherite tools that run on a built-in battery. They behave like the normal tool of
-- their tier, never wear out and cannot be enchanted. The charge is meta "charge" (the wear bar only shows it). Every block dug,
-- block worked (till, path, strip) and hit costs 1. Empty, the item swaps to a "_empty" twin that is no better than a bare hand.
-- Made and charged in the Power Station (powerstation.lua).
local S = core.get_translator("redalert")
local C = core.colorize
local MARK = "^redalert_powered_mark.png"

local gear = {} -- item name (full or empty) -> info
local bases = {} -- normal item name -> info
redalert.powered = { gear = gear, bases = bases }

local TIERS = { iron = true, gold = true, diamond = true, netherite = true }
local TYPES = {
	{ type = "pick", base = "mcl_tools:pick_", names = { iron = S("Powered Iron Pickaxe"), gold = S("Powered Golden Pickaxe"), diamond = S("Powered Diamond Pickaxe"), netherite = S("Powered Netherite Pickaxe") } },
	{ type = "axe", base = "mcl_tools:axe_", names = { iron = S("Powered Iron Axe"), gold = S("Powered Golden Axe"), diamond = S("Powered Diamond Axe"), netherite = S("Powered Netherite Axe") } },
	{ type = "shovel", base = "mcl_tools:shovel_", names = { iron = S("Powered Iron Shovel"), gold = S("Powered Golden Shovel"), diamond = S("Powered Diamond Shovel"), netherite = S("Powered Netherite Shovel") } },
	{ type = "hoe", base = "mcl_farming:hoe_", names = { iron = S("Powered Iron Hoe"), gold = S("Powered Golden Hoe"), diamond = S("Powered Diamond Hoe"), netherite = S("Powered Netherite Hoe") } },
	{ type = "sword", base = "mcl_tools:sword_", names = { iron = S("Powered Iron Sword"), gold = S("Powered Golden Sword"), diamond = S("Powered Diamond Sword"), netherite = S("Powered Netherite Sword") } },
}

function redalert.gear_charge(stack)
	local g = gear[stack:get_name()]
	if not g then return 0 end
	local m = stack:get_meta()
	if not m:contains("charge") then return stack:get_name() == g.empty and 0 or g.cap end -- never charged = taken from the creative menu: full
	return math.min(m:get_int("charge"), g.cap)
end
-- writes the charge into the stack: meta, full or empty item, wear bar, description
function redalert.gear_set(stack, charge)
	local g = gear[stack:get_name()]
	if not g then return stack end
	charge = math.max(0, math.min(g.cap, math.floor(charge)))
	local want = charge > 0 and g.full or g.empty
	if stack:get_name() ~= want then stack:set_name(want) end
	local m = stack:get_meta()
	m:set_int("charge", charge)
	local title = m:get_string("name") ~= "" and m:get_string("name") or g.title
	m:set_string("description", title .. "\n" .. C("#bbb", S("Charge: @1 / @2", charge, g.cap)))
	stack:set_wear(math.min(65534, 65535 - math.floor(65535 * charge / g.cap)))
	return stack
end
local function use(stack) return redalert.gear_set(stack, redalert.gear_charge(stack) - 1) end

-- the wielded powered tool pays for one use
local function pay(player)
	if not (player and player:is_player()) or core.is_creative_enabled(player:get_player_name()) then return end
	local stack = player:get_wielded_item()
	local g = gear[stack:get_name()]
	if g and stack:get_name() == g.full and not g.no_use then player:set_wielded_item(use(stack)) end
end
core.register_on_dignode(function(_, _, digger) pay(digger) end)
local function on_hit(_, _, reason) if reason and reason.type == "player" then pay(reason.direct) end end
mcl_damage.register_on_damage(on_hit)
mcl_damage.register_on_death(function(obj, reason) on_hit(obj, 0, reason) end)

-- tilling, path making, stripping: the normal tool's own right-click, with the wear it adds turned into 1 power
local function on_place_of(base)
	return function(stack, placer, pointed)
		stack:set_wear(0) -- the added wear must not break an item whose bar is nearly empty
		local out = base(stack, placer, pointed)
		if not out then return nil end
		local g = gear[out:get_name()]
		if g then redalert.gear_set(out, redalert.gear_charge(out) - (out:get_wear() > 0 and 1 or 0)) end
		return out
	end
end

for _, t in ipairs(TYPES) do
	for tier in pairs(TIERS) do
		local base = core.registered_tools[t.base .. tier]
		local cap = redalert.cell_capacity("redalert:cell_" .. tier)
		local full = "redalert:powered_" .. t.type .. "_" .. tier
		local shape = {} -- the normal crafting shape, with item names ("" = blank)
		for y, line in ipairs(mcl_tools.commondefs[t.type].craft_shapes[1]) do
			shape[y] = {}
			for x, tag in ipairs(line) do shape[y][x] = tag == "material" and mcl_tools.sets[tier].material or tag end
		end
		local g = { full = full, empty = full .. "_empty", cap = cap, tier = tier, type = t.type, title = t.names[tier], base = t.base .. tier, shape = shape }
		gear[g.full], gear[g.empty], bases[g.base] = g, g, g

		local groups = table.copy(base.groups)
		groups.enchantability, groups.blast_furnace_smeltable = nil, nil
		groups.disable_repair = 1 -- no repairing in the crafting grid
		local caps = table.copy(base.tool_capabilities)
		caps.punch_attack_uses = 0
		local shared = {
			stack_max = 1, wield_scale = base.wield_scale, _mcl_toollike_wield = true,
			_doc_items_longdesc = S("A tool with a built-in battery. It works like the normal tool of its metal, never wears out and cannot be enchanted. Each block dug or worked and each hit costs 1 power. Empty, it is no better than a bare hand: recharge it in a Power Station. Holds @1 power.", cap),
		}
		core.register_tool(g.full, table.merge(shared, {
			description = g.title,
			_tt_help = S("Runs on its battery (@1 power), never breaks", cap),
			inventory_image = base.inventory_image .. MARK,
			groups = groups,
			tool_capabilities = caps,
			_mcl_diggroups = table.copy(base._mcl_diggroups),
			_placement_def = base._placement_def,
			on_place = base.on_place and on_place_of(base.on_place),
		}))
		core.register_tool(g.empty, table.merge(shared, {
			description = g.title,
			_tt_help = S("Empty: recharge it in a Power Station"),
			inventory_image = base.inventory_image .. MARK,
			groups = { disable_repair = 1, offhand_item = 1, not_in_creative_inventory = 1 },
			_doc_items_create_entry = false,
		}))
	end
end

-- digging without wear: the same speeds, with no uses counted
core.register_on_mods_loaded(function()
	for name, g in pairs(gear) do
		if name == g.full and core.registered_tools[name].tool_capabilities then -- tools only, armour has none
			local caps = table.copy(core.registered_tools[name].tool_capabilities)
			caps.groupcaps = mcl_autogroup.get_groupcaps(name)
			for _, c in pairs(caps.groupcaps) do c.uses = 0 end
			core.override_item(name, { tool_capabilities = caps })
		end
	end
end)
