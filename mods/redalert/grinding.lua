-- What the grinder makes besides ore dusts, and the flour. Loaded by machines.lua with its recipe table:
-- grind[input item] = { out = output itemstring with count, secs = seconds of work }.
local grind, S = ...
local SECS = 2

core.register_craftitem("redalert:flour", {
	description = S("Flour"),
	_doc_items_longdesc = S("Ground wheat. Craft 2 flour side by side into bread."),
	inventory_image = "redalert_flour.png",
	groups = { craftitem = 1 },
})
core.register_craft({ output = "mcl_farming:bread", recipe = { { "redalert:flour", "redalert:flour" } } })

for input, out in pairs({
	["mcl_farming:wheat_item"] = "redalert:flour",
	["mcl_core:gravel"] = "mcl_core:flint",
	["mcl_core:cobble"] = "mcl_core:gravel",
	["mcl_core:sandstone"] = "mcl_core:sand 4",
	["mcl_core:reeds"] = "mcl_core:sugar 2",
	["mcl_mobitems:bone"] = "mcl_bone_meal:bone_meal 4",
	["mcl_mobitems:blaze_rod"] = "mcl_mobitems:blaze_powder 3",
	["mcl_nether:quartz_block"] = "mcl_nether:quartz 4",
}) do
	grind[input] = { out = out, secs = SECS }
end

-- flowers give twice the dye that crafting them gives, wool of any colour gives string; read once every item exists
core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_items) do
		local out
		if core.get_item_group(name, "flower") > 0 then
			local single = def._mcl_crafting_output and def._mcl_crafting_output.single
			local dye, n = ((single and single.output) or ""):match("^(mcl_dyes:[%w_]+)%s*(%d*)$")
			if dye then out = dye .. " " .. 2 * (tonumber(n) or 1) end
		elseif core.get_item_group(name, "wool") > 0 then
			out = "mcl_mobitems:string 3"
		end
		if out then grind[name] = { out = out, secs = SECS }; redalert.grinder_book(name, out) end
	end
end)
for input, g in pairs(grind) do redalert.grinder_book(input, g.out) end
