local function log(s) core.log("action", "[DG_LOOT] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end

core.after(2, function()
	-- 1. gear pools per tier
	local exp_armor = { 4, 4, 8, 4, 4, 4 }
	for t = 1, 6 do
		local a, w = dungeoneer.gear_names("armor", { t }, t), dungeoneer.gear_names("weapon", { t }, t)
		local na = 0; for _, n in ipairs(a) do na = na + 1 end
		check("tier " .. t .. ": " .. na .. " armor names (expect " .. exp_armor[t] .. "), " .. #w .. " weapon/tool names", na == exp_armor[t] and #w >= 5, table.concat(w, ","))
	end
	check("bow/crossbow/shield from tier 1, trident+mace only from 4", #dungeoneer.gear_names("weapon", { 1 }, 1) == 14 + 3 and #dungeoneer.gear_names("weapon", { 4 }, 4) == 14 + 5)
	-- 2. boss chest loot for 3 players, tier 4 and 6
	for _, tier in ipairs({ 4, 6 }) do
		local inv = core.create_detached_inventory("dgl" .. tier, {})
		inv:set_size("main", 27)
		dungeoneer.award_loot({ tier = tier, seed = 12345 + tier }, inv, 3)
		local gear, books, bars, legend, with_prop, wrong_mat = 0, 0, 0, 0, 0, 0
		local mat = ({ [4] = "iron", [6] = "netherite" })[tier]
		for _, st in ipairs(inv:get_list("main")) do
			local n = st:get_name()
			if n:find("enchanted") and n:find("book") then books = books + 1
			elseif n:find(mat) and (n:find("ingot") or n == "mcl_core:diamond") then bars = bars + st:get_count()
			elseif n ~= "" then
				gear = gear + 1
				if not n:find(mat) and not n:find("bow") and not n:find("shield") and not n:find("trident") and not n:find("mace") then wrong_mat = wrong_mat + 1 end
				local d = legendary.get(st)
				if d then with_prop = with_prop + 1; if d.theme then legend = legend + 1 end end
			end
		end
		check("tier " .. tier .. " chest, 3 players: 6 gear + 3 books + 3-30 bars", gear == 6 and books == 3 and bars >= 3 and bars <= 30, ("gear %d books %d bars %d"):format(gear, books, bars))
		check("tier " .. tier .. " chest: gear is material " .. mat, wrong_mat == 0)
		log("  gear with property/legendary: " .. with_prop .. "/" .. legend)
	end
	-- 3. alter rates over many rolls (legendary 10% at the boss, property otherwise)
	local legends, props, plain, n = 0, 0, 0, 400
	for i = 1, n do
		local inv = core.create_detached_inventory("dgr" .. i, {}); inv:set_size("main", 27)
		dungeoneer.award_loot({ tier = 5, seed = i }, inv, 1)
		for _, st in ipairs(inv:get_list("main")) do
			local nm = st:get_name()
			if nm:find("diamond") and not nm:find("book") and nm ~= "mcl_core:diamond" then
				local d = legendary.get(st)
				if d and d.theme then legends = legends + 1 elseif d then props = props + 1 else plain = plain + 1 end
			end
		end
	end
	check("boss pieces: ~10% legendary, rest with a property, never plain", plain == 0 and legends > 30 and legends < 130, ("legend %d prop %d plain %d of %d"):format(legends, props, plain, legends + props + plain))
	-- 4. mob drops (fake run, rates forced to 100%)
	local real_runs = dungeoneer.runs
	dungeoneer.runs = function() return { ["99"] = { tier = 3 } } end
	local P = dungeoneer.loot_pct
	P.drop, P.ingot, P.mob_legend, P.mob_property = 100, 100, 0, 100
	local pos = vector.new(0, 9, 0)
	core.emerge_area(vector.subtract(pos, 20), vector.add(pos, 20), function(_, _, rem)
		if rem > 0 then return end
		local obj = core.add_entity(pos, "mobs_mc:zombie")
		local ent = obj:get_luaentity(); ent._dg_run = 99
		ent:item_drop(false, 3, nil)
		local items = {}
		for _, o in ipairs(core.get_objects_inside_radius(pos, 4)) do
			local le = o:get_luaentity()
			if le and le.name == "__builtin:item" then items[#items + 1] = ItemStack(le.itemstring) end
		end
		local gear_with_prop, ingots = 0, 0
		for _, st in ipairs(items) do
			if legendary.get(st) then gear_with_prop = gear_with_prop + 1 end
			if st:get_name():find("ingot") or st:get_name():find("leather") then ingots = ingots + 1 end
		end
		check("dungeon mob drop: one gear piece with a property + ingots", gear_with_prop == 1 and ingots >= 1, #items .. " items")
		-- a helper does not drop loot
		P.drop, P.ingot = 100, 100
		local h = core.add_entity(vector.new(5, 9, 5), "mobs_mc:zombie"); local he = h:get_luaentity(); he._dg_run = 99; he._dg_helper_of = 99
		local before = #core.get_objects_inside_radius(vector.new(5, 9, 5), 4)
		he:item_drop(false, 0, nil)
		local after = 0
		for _, o in ipairs(core.get_objects_inside_radius(vector.new(5, 9, 5), 4)) do local le = o:get_luaentity(); if le and le.name == "__builtin:item" and ItemStack(le.itemstring):get_name() ~= "mcl_mobitems:rotten_flesh" then after = after + 1 end end
		check("boss helper drops no gear or ingots", after == 0, tostring(after))
		dungeoneer.runs = real_runs
		log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
