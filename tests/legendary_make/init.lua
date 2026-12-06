local function log(s) core.log("action", "[LEG_TEST] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.after(2, function()
	check("mending inert", not mcl_enchanting.item_supports_enchantment("mcl_tools:sword_iron", "mending") and not mcl_enchanting.has_enchantment(mcl_enchanting.enchant(ItemStack("mcl_tools:sword_iron"), "mending", 1), "mending"))
	local items = { "mcl_armor:helmet_leather", "mcl_armor:boots_netherite", "mcl_tools:sword_stone", "mcl_tools:pick_iron", "mcl_tools:axe_diamond",
		"mcl_bows:bow", "mcl_bows:crossbow", "mcl_tridents:trident", "mcl_tools:mace", "mcl_shields:shield", "mcl_tools:shovel_gold", "mcl_farming:hoe_copper" }
	for _, name in ipairs(items) do
		if not core.registered_items[name] then check(name .. " exists", false) else
			local classes = legendary.classes_of(name)
			local el = legendary.eligible_themes(name)
			local st, d = legendary.make(ItemStack(name), { theme = nil })
			check(name .. ": classes " .. table.concat(classes, ",") .. ", " .. #el .. " themes", #classes > 0 and #el > 0 and st ~= nil, tostring(d))
			if st then
				local en = mcl_enchanting.get_enchantments(st)
				local parts = {}
				for _, p in ipairs(d.props) do parts[#parts + 1] = p[1] .. " " .. p[2] .. " " .. p[3] end
				log("  " .. d.name .. " :: " .. table.concat(parts, "; "))
				check(name .. ": unbreaking applied (real enchant)", en.unbreaking ~= nil or not mcl_enchanting.item_supports_enchantment(name, "unbreaking"))
				check(name .. ": meta round trip", legendary.get(st).theme == d.theme)
			end
		end
	end
	-- stacking different protections on armor
	local st = legendary.make(ItemStack("mcl_armor:chestplate_iron"), { theme = "athena", rnd = function(a, b) return a end })
	if st then local en = mcl_enchanting.get_enchantments(st); log("  athena chest: " .. core.serialize(en)) end
	-- every enchant and effect named in the themes exists (a typo would silently drop the property)
	local bad, entries = {}, 0
	for id, th in pairs(legendary.themes) do
		for cls, list in pairs(th) do
			if type(list) == "table" then for _, p in ipairs(list) do
				entries = entries + 1
				if p[1] == "ench" then if not mcl_enchanting.enchantments[p[2]] then bad[#bad + 1] = id .. "/" .. cls .. " enchant " .. p[2] end
				elseif p[2] ~= "lightning" and not mcl_potions.registered_effects[p[2]] then bad[#bad + 1] = id .. "/" .. cls .. " effect " .. p[2] end
			end end
		end
	end
	check("every theme entry names a real enchant or effect", #bad == 0 and entries > 100, entries .. " entries; unknown: " .. table.concat(bad, "; "))
	log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
	log("SCENARIO_DONE"); core.request_shutdown("done")
end)
