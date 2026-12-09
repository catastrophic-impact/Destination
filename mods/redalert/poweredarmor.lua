-- Powered armour: the iron, gold, diamond and netherite pieces that run on a built-in battery. Charged, a piece protects like the
-- normal one of its metal, never wears out and cannot be enchanted. Each hit that would wear normal armour costs 1. Empty, it swaps
-- to a "_empty" twin that can still be worn but protects nothing. Same gear table, battery and Power Station as the tools (powered.lua).
local S = core.get_translator("redalert")
local MARK = "^redalert_powered_mark.png"
local NETHERITE = "mcl_nether:netherite_ingot"
local gear, bases = redalert.powered.gear, redalert.powered.bases

local MATERIALS = { iron = "mcl_core:iron_ingot", gold = "mcl_core:gold_ingot", diamond = "mcl_core:diamond", netherite = NETHERITE }
local PIECES = {
	{ element = "head", names = { iron = S("Powered Iron Helmet"), gold = S("Powered Golden Helmet"), diamond = S("Powered Diamond Helmet"), netherite = S("Powered Netherite Helmet") } },
	{ element = "torso", names = { iron = S("Powered Iron Chestplate"), gold = S("Powered Golden Chestplate"), diamond = S("Powered Diamond Chestplate"), netherite = S("Powered Netherite Chestplate") } },
	{ element = "legs", names = { iron = S("Powered Iron Leggings"), gold = S("Powered Golden Leggings"), diamond = S("Powered Diamond Leggings"), netherite = S("Powered Netherite Leggings") } },
	{ element = "feet", names = { iron = S("Powered Iron Boots"), gold = S("Powered Golden Boots"), diamond = S("Powered Diamond Boots"), netherite = S("Powered Netherite Boots") } },
}

-- registers a powered twin (full and empty) of a normal armour piece; also used by the scuba helmets (scuba.lua).
-- d: element ("head" ...), tier, full (item name), title, and optionally longdesc, overlay (icon), worn (picture on top of the
-- worn one). Returns the gear info; the caller adds its Power Station shape and the key it is listed under.
function redalert.powered.register_armor(d)
	local element = mcl_armor.elements[d.element]
	local base_name = "mcl_armor:" .. element.name .. "_" .. d.tier
	local base = core.registered_tools[base_name]
	local cap = redalert.cell_capacity("redalert:cell_" .. d.tier)
	local g = { full = d.full, empty = d.full .. "_empty", cap = cap, tier = d.tier, type = element.name, title = d.title, base = base_name }
	gear[g.full], gear[g.empty] = g, g

	local groups = table.copy(base.groups)
	groups.enchantability, groups.mcl_armor_uses, groups.blast_furnace_smeltable = nil, nil, nil -- no uses: it never wears
	groups.disable_repair = 1
	-- empty: still wearable, but no armour points, toughness or netherite knockback resistance
	local dead = { armor = 1, ["armor_" .. d.element] = 1, golden = groups.golden, fire_immune = groups.fire_immune, disable_repair = 1, not_in_creative_inventory = 1 }
	local worn = base._mcl_armor_texture -- may look up the picture by item name, set below
	if d.worn then
		local under = worn
		worn = function(obj, stack)
			local t = under
			if type(t) == "function" then t = t(obj, stack) end
			return t and "(" .. t .. ")^" .. d.worn
		end
	end
	local shared = {
		_doc_items_longdesc = d.longdesc or S("Armour with a built-in battery. Charged, it protects like the normal piece of its metal, never wears out and cannot be enchanted. Each hit costs 1 power. Empty, it protects nothing: recharge it in a Power Station. Holds @1 power.", cap),
		_doc_items_usagehelp = mcl_armor.usage,
		inventory_image = base.inventory_image .. (d.overlay and "^" .. d.overlay or "") .. MARK,
		sounds = base.sounds,
		on_place = mcl_armor.equip_on_use,
		on_secondary_use = mcl_armor.equip_on_use,
		_mcl_armor_element = d.element,
		_mcl_armor_texture = worn,
	}
	core.register_tool(g.full, table.merge(shared, { description = g.title, _tt_help = S("Runs on its battery (@1 power), never breaks", cap), groups = groups }))
	core.register_tool(g.empty, table.merge(shared, { description = g.title, _tt_help = S("Empty: recharge it in a Power Station"), groups = dead, _doc_items_create_entry = false }))
	mcl_armor.trims.core_textures[g.full] = mcl_armor.trims.core_textures[base_name]
	mcl_armor.trims.core_textures[g.empty] = mcl_armor.trims.core_textures[base_name]
	return g
end

for _, p in ipairs(PIECES) do
	local element = mcl_armor.elements[p.element]
	for tier, material in pairs(MATERIALS) do
		local g = redalert.powered.register_armor({ element = p.element, tier = tier, title = p.names[tier], full = "redalert:powered_" .. element.name .. "_" .. tier })
		g.shape = element.craft(material)
		bases[g.base] = g
	end
end

-- takes 1 power from a worn piece; the new stack when it was a charged powered one
local function spend(stack)
	local g = gear[stack:get_name()]
	if g and stack:get_name() == g.full then return redalert.gear_set(stack, redalert.gear_charge(stack) - 1) end
end

-- runs right after Mineclonia's armour (priority 0), so the last unit still protects
mcl_damage.register_modifier(function(obj, damage, reason)
	if reason.flags.bypasses_armor then return damage end
	if obj:is_player() and core.is_creative_enabled(obj:get_player_name()) then return damage end
	local entity = obj:get_luaentity()
	local mob = entity and entity.is_mob and entity.armor_list
	local inv = not mob and mcl_util.get_inventory(obj)
	if not (mob or inv) then return damage end
	local emptied = false
	for name, element in pairs(mcl_armor.elements) do
		local stack
		if mob then stack = ItemStack(mob[name] or "") else stack = inv:get_stack("armor", element.index) end
		local out = spend(stack)
		if out then
			if mob then mob[name] = out:to_string() else inv:set_stack("armor", element.index, out) end
			emptied = emptied or gear[out:get_name()].empty == out:get_name()
		end
	end
	if emptied then mcl_armor.update(obj) end -- armour bar
	return damage
end, 1)
