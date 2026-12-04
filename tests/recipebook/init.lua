local function log(s) core.log("action", "[RECIPEBOOK_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local last
local show = core.show_formspec
core.show_formspec = function(n, form, fs) if form == "mcl_craftguide" then last = fs end; return show(n, form, fs) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local function pages() return tonumber(last:match("1 / (%d+)")) or 0 end
		local function send(fields) core.run_callbacks(core.registered_on_player_receive_fields, 5, player, "mcl_craftguide", fields) end
		local inv = player:get_inventory()
		inv:set_list("main", {}); inv:set_size("main", 36)
		local function lists(item) return last:find(";" .. item .. ";" .. item .. "_inv;", 1, true) ~= nil end
		local function find(text) send({ clear = "x" }); send({ search = "x", filter = text }) end
		mcl_craftguide.show("tester")
		local many = pages()
		check("opens on all recipes with an empty inventory", last:find("All recipes", 1, true) and many > 5, "pages " .. many)
		find("diamond pickaxe")
		check("all: a never collected item is found", lists("mcl_tools:pick_diamond"))
		send({ ["mcl_tools:pick_diamond_inv"] = "x" })
		check("all: its recipe is shown", last:find("mcl_core$$$diamond", 1, true) ~= nil)
		send({ clear = "x" }); send({ luanti_fixes_recipes = "x" })
		check("can craft: nothing with an empty inventory", last:find("Can craft", 1, true) and not last:find("_inv;", 1, true))
		inv:add_item("main", "mcl_core:stick 2"); inv:add_item("main", "mcl_core:diamond 2"); inv:add_item("main", "mcl_trees:wood_oak 3")
		core.after(0.5, function()
			mcl_craftguide.show("tester"); find("diamond")
			check("2 diamonds + stick: sword yes, pickaxe no", lists("mcl_tools:sword_diamond") and not lists("mcl_tools:pick_diamond"))
			check("an ingredient you hold is not listed", not lists("mcl_core:diamond"))
			find("crafting table")
			check("3 planks: no crafting table", not lists("mcl_crafting_table:crafting_table"))
			inv:add_item("main", "mcl_core:diamond 1"); inv:add_item("main", "mcl_trees:wood_birch 1")
			core.after(0.5, function()
				mcl_craftguide.show("tester"); find("diamond pickaxe")
				check("3 diamonds + sticks: pickaxe", lists("mcl_tools:pick_diamond"))
				find("crafting table")
				check("mixed planks count as a group", lists("mcl_crafting_table:crafting_table"))
				send({ clear = "x" }); send({ luanti_fixes_recipes = "x" })
				check("back to all recipes", last:find("All recipes", 1, true) and pages() == many, tostring(pages()))
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
		end)
	end)
end)
