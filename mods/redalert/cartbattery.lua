-- Cart batteries: items (not blocks) that sit in the battery slot of a red cart. The charge lives in the item (meta "charge", the wear bar
-- shows it); the cart works from it and a powered Station Rail refills it. The placed Redstone Battery block is a different thing (init.lua).
local S = core.get_translator("redalert")
local C = core.colorize

redalert.cells = {
	{ id = "copper", name = S("Copper Cart Battery"), cap = 200, ingot = "mcl_copper:copper_ingot" },
	{ id = "iron", name = S("Iron Cart Battery"), cap = 300, ingot = "mcl_core:iron_ingot" },
	{ id = "gold", name = S("Gold Cart Battery"), cap = 500, ingot = "mcl_core:gold_ingot" },
	{ id = "diamond", name = S("Diamond Cart Battery"), cap = 750, ingot = "mcl_core:diamond" },
	{ id = "netherite", name = S("Netherite Cart Battery"), cap = 1000, ingot = "mcl_nether:netherite_ingot" },
}
local by_item = {}
for _, t in ipairs(redalert.cells) do by_item["redalert:cell_" .. t.id] = t end

-- capacity of a cart battery item, nil when it is none
function redalert.cell_capacity(name) local t = by_item[name]; return t and t.cap end
function redalert.cell_charge(stack) return math.min(stack:get_meta():get_int("charge"), redalert.cell_capacity(stack:get_name()) or 0) end

-- writes the charge into the stack (meta, wear bar, name line)
function redalert.cell_set(stack, charge)
	local t = by_item[stack:get_name()]
	if not t then return stack end
	charge = math.max(0, math.min(t.cap, math.floor(charge)))
	local m = stack:get_meta()
	m:set_int("charge", charge)
	m:set_string("description", t.name .. "\n" .. C("#bbb", S("Charge: @1 / @2", charge, t.cap)))
	stack:set_wear(65535 - math.floor(65535 * charge / t.cap))
	return stack
end

for _, t in ipairs(redalert.cells) do
	local name = "redalert:cell_" .. t.id
	core.register_craftitem(name, {
		description = t.name,
		_tt_help = S("Goes into the battery slot of a red cart. Stores @1 power.", t.cap),
		_doc_items_longdesc = S("A battery for red carts. Put it into the battery slot of a Forester, Mining, Harvest or Chest Cart: the cart works from its charge and a powered Station Rail refills it. It keeps its charge when you take it out. It cannot be placed; the Redstone Battery block is the one that stores power for a network. This one stores @1 power.", t.cap),
		inventory_image = "redalert_cell_" .. t.id .. ".png",
		stack_max = 1,
		groups = { redalert_cell = 1 },
		on_secondary_use = nil,
	})
	core.register_craft({
		output = name,
		recipe = {
			{ "", t.ingot, "" },
			{ t.ingot, "mcl_redstone:redstone", t.ingot },
			{ "", t.ingot, "" },
		},
	})
end
