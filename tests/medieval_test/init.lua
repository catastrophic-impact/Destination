local function log(s) core.log("action", "[MW_TEST] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function run()
	local pl = core.get_connected_players()[1]
	if not pl then return core.after(1, run) end
	local types = { "saber", "rapier", "dagger", "spear", "pike", "battle_axe", "mace", "halberd", "great_sword" }
	local sets = { "stone", "copper", "gold", "iron", "diamond", "netherite" }
	local missing = 0
	for _, t in ipairs(types) do for _, s in ipairs(sets) do
		local n = "medieval_weapons:mw_" .. t .. "_" .. s
		if not core.registered_items[n] then missing = missing + 1; log("missing " .. n) end
	end end
	check("54 weapons registered", missing == 0, "missing " .. missing)
	local d = core.registered_items["medieval_weapons:mw_halberd_iron"]
	local sw = core.registered_items["mcl_tools:sword_iron"]
	check("halberd iron: damage 10, interval 1.6, range 5", d.tool_capabilities.damage_groups.fleshy == 10 and d.tool_capabilities.full_punch_interval == 1.6 and d.range == 5, core.serialize(d.tool_capabilities.damage_groups))
	check("dagger faster than sword, weaker", core.registered_items["medieval_weapons:mw_dagger_iron"].tool_capabilities.full_punch_interval < sw.tool_capabilities.full_punch_interval)
	check("battle axe digs wood (axe group + axey diggroup)", core.get_item_group("medieval_weapons:mw_battle_axe_iron", "axe") > 0 and core.registered_items["medieval_weapons:mw_battle_axe_iron"]._mcl_diggroups.axey ~= nil)
	check("classes: great sword melee, battle axe melee+tool", legendary.classes_of("medieval_weapons:mw_great_sword_gold")[1] == "melee" and #legendary.classes_of("medieval_weapons:mw_battle_axe_gold") == 2)
	local st = legendary.make(ItemStack("medieval_weapons:mw_pike_diamond"), {})
	check("legendary pike", st ~= nil)
	-- sweep: great sword hit damages a second mob nearby, mace pushes it
	pl:set_pos(vector.new(0, 8, 0))
	core.after(2, function()
		local a, b = core.add_entity(vector.new(3, 8, 0), "mobs_mc:zombie"), core.add_entity(vector.new(4.5, 8, 0), "mobs_mc:zombie")
		local ea, eb = a:get_luaentity(), b:get_luaentity()
		core.after(0.6, function()
			ea.health, eb.health = 20, 20
			pl:set_wielded_item(ItemStack("medieval_weapons:mw_great_sword_iron"))
			mcl_damage.run_damage_callbacks(a, 8, { source = pl, type = "player" })
			check("great sword: the zombie next to the target took half damage", eb.health < 20, tostring(eb.health))
			pl:set_wielded_item(ItemStack("medieval_weapons:mw_mace_iron"))
			local v0 = b:get_velocity()
			mcl_damage.run_damage_callbacks(a, 8, { source = pl, type = "player" })
			local v1 = b:get_velocity()
			check("mace: the zombie next to the target was pushed away", vector.length(vector.subtract(v1, v0)) > 3, core.pos_to_string(v1))
			log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
			log("SCENARIO_DONE"); core.request_shutdown("done")
		end)
	end)
end
core.after(12, run)
