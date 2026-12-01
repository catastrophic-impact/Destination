local function log(s) core.log("action", "[FOOD_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_mods_loaded(function()
	core.after(1, function()
		local missing = {}
		for name, list in pairs(tameful.FOODS) do
			check(name .. " is a registered mob", core.registered_entities[name] ~= nil)
			for _, e in ipairs(list) do
				if e:sub(1, 6) ~= "group:" and not core.registered_items[e] then missing[#missing + 1] = name .. " -> " .. e end
			end
		end
		check("every food item exists", #missing == 0, table.concat(missing, "; "))
		local uncovered = {}
		for name, def in pairs(mcl_mobs.registered_mobs) do
			if def.type == "animal" and not tameful.EXCLUDED[name] and not tameful.FOODS[name] then uncovered[#uncovered + 1] = name end
		end
		table.sort(uncovered)
		check("every tameable animal has foods", #uncovered == 0, table.concat(uncovered, ","))
		check("wheat feeds a cow, not a wolf", tameful.is_food("mobs_mc:cow", "mcl_farming:wheat_item") and not tameful.is_food("mobs_mc:wolf", "mcl_farming:wheat_item"))
		check("bone no longer feeds a wolf", not tameful.is_food("mobs_mc:wolf", "mcl_mobitems:bone"))
		check("any flower feeds a bee", tameful.is_food("bees:bee", "mcl_flowers:dandelion") or tameful.is_food("bees:bee", "mcl_flowers:poppy"))
		check("the setting exists and defaults to immersive", tameful.cfg.get("immersive_taming") == true)
		log("SCENARIO_DONE"); core.request_shutdown()
	end)
end)
