-- Scuba helmets (copper, iron, gold, diamond, netherite): powered helmets that also give air. They protect like the normal helmet
-- of their metal and follow the powered armour rules (poweredarmor.lua). While the head is underwater the wearer's breath stays
-- full and the battery pays 1 power per second. Made in the Power Station: a helmet of the metal with glass in the middle.
local S = core.get_translator("redalert")
local GLASS = "mcl_core:glass"
local gear, bases = redalert.powered.gear, redalert.powered.bases

local TIERS = {
	{ id = "copper", metal = "mcl_copper:copper_ingot", title = S("Copper Scuba Helmet") },
	{ id = "iron", metal = "mcl_core:iron_ingot", title = S("Iron Scuba Helmet") },
	{ id = "gold", metal = "mcl_core:gold_ingot", title = S("Golden Scuba Helmet") },
	{ id = "diamond", metal = "mcl_core:diamond", title = S("Diamond Scuba Helmet") },
	{ id = "netherite", metal = "mcl_nether:netherite_ingot", title = S("Netherite Scuba Helmet") },
}

for _, t in ipairs(TIERS) do
	local g = redalert.powered.register_armor({
		element = "head", tier = t.id, title = t.title, full = "redalert:scuba_" .. t.id,
		longdesc = S("A diving helmet with a built-in battery. While charged you never run out of air, and it protects like the normal helmet of its metal. It uses 1 power per second underwater and 1 per hit, never wears out and cannot be enchanted. Empty, it gives no air and no protection: recharge it in a Power Station. Holds @1 power.", redalert.cell_capacity("redalert:cell_" .. t.id)),
		overlay = "redalert_scuba_icon.png", worn = "redalert_scuba_worn.png",
	})
	local m = t.metal
	-- the helmet shape fits the grid in the upper or the lower two rows
	g.shape = { { m, m, m }, { m, GLASS, m }, { "", "", "" } }
	g.alt = { { { "", "", "" }, { m, m, m }, { m, GLASS, m } } }
	g.own, g.scuba = true, true
	bases["redalert:shape_scuba_" .. t.id] = g -- not an item: the key of the station shape
end

local function underwater(player)
	local eye = vector.offset(player:get_pos(), 0, player:get_properties().eye_height or 1.5, 0)
	local def = core.registered_nodes[core.get_node(vector.round(eye)).name]
	return def ~= nil and (def.drowning or 0) > 0
end

local HEAD = mcl_armor.elements.head.index
local used = {} -- player name -> seconds underwater not yet paid
core.register_globalstep(function(dtime)
	for _, player in ipairs(core.get_connected_players()) do
		local inv = mcl_util.get_inventory(player)
		local stack = inv and inv:get_stack("armor", HEAD)
		local g = stack and gear[stack:get_name()]
		if g and g.scuba and stack:get_name() == g.full and player:get_hp() > 0 and underwater(player) then
			local max = player:get_properties().breath_max
			if player:get_breath() < max then player:set_breath(max) end
			local name = player:get_player_name()
			if not core.is_creative_enabled(name) then
				local t = (used[name] or 0) + dtime
				if t >= 1 then
					t = t - 1
					stack = redalert.gear_set(stack, redalert.gear_charge(stack) - 1)
					inv:set_stack("armor", HEAD, stack)
					if stack:get_name() == g.empty then mcl_armor.update(player) end -- armour bar
				end
				used[name] = t
			end
		end
	end
end)
core.register_on_leaveplayer(function(player) used[player:get_player_name()] = nil end)
