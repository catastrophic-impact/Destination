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
	local R = core.registered_items
	local function uses(n) return R[n].tool_capabilities.punch_attack_uses end
	check("saber lasts as long as a sword in fights", uses("medieval_weapons:mw_saber_iron") == uses("mcl_tools:sword_iron"), uses("medieval_weapons:mw_saber_iron") .. " / " .. uses("mcl_tools:sword_iron"))
	check("battle axe lasts as long as an axe", uses("medieval_weapons:mw_battle_axe_iron") == uses("mcl_tools:axe_iron"))
	local hurt = {}
	local trace = {}
	mcl_damage.register_on_damage(function(o, d, r) local e = o:get_luaentity(); trace[#trace + 1] = (e and e.name or "player") .. " " .. d .. " " .. tostring(r and r.type) end)
	mcl_damage.register_on_damage(function(o, d) if o:is_player() then hurt[#hurt + 1] = d end end)
	pl:set_pos(vector.new(0, 8, 0))
	core.after(2, function()
		local log_pos = vector.new(0, 8, 3)
		core.set_node(log_pos, { name = "mcl_trees:tree_oak" })
		local axe = ItemStack("medieval_weapons:mw_battle_axe_iron")
		R[axe:get_name()].on_place(axe, pl, { type = "node", under = log_pos, above = vector.new(0, 9, 3) })
		check("battle axe strips a log", core.get_node(log_pos).name:find("stripped") ~= nil, core.get_node(log_pos).name)
		core.remove_node(log_pos)

		local function pair()
			for _, o in ipairs(core.get_objects_inside_radius(vector.new(3, 8, 0), 30)) do if not o:is_player() then o:remove() end end
			return core.add_entity(vector.new(2, 8, 0), "mobs_mc:zombie"), core.add_entity(vector.new(3.5, 8, 0), "mobs_mc:zombie")
		end
		-- fresh zombies, then act(target, neighbour, pushed()) after they settled; `gap` seconds before it (weapon recharge)
		local function case(gap, wield, act)
			return function(nxt)
				core.after(gap, function()
					local a, b = pair()
					core.after(0.6, function()
						local ea, eb = a:get_luaentity(), b:get_luaentity()
						ea.health, eb.health = 20, 20
						pl:set_wielded_item(ItemStack("medieval_weapons:mw_" .. wield .. "_iron"))
						local v0 = b:get_velocity()
						act(a, ea, eb, function() return vector.distance(b:get_velocity(), v0) end)
						nxt()
					end)
				end)
			end
		end
		local function punch(a, t) a:punch(pl, t, pl:get_wielded_item():get_tool_capabilities(), vector.new(1, 0, 0)) end
		local cases = {
			case(1.5, "great_sword", function(a, ea, eb) trace = {}; punch(a, 2); check("great sword: a real punch sweeps the neighbour", eb.health < 20, eb.health)
				log("DIAG damage events: " .. table.concat(trace, " | ") .. " target=" .. ea.health) end),
			case(1.5, "great_sword", function(a, ea, eb) ea.health = 1; punch(a, 2); check("great sword: a killing punch sweeps too", eb.health < 20, eb.health) end),
			case(1.5, "great_sword", function(a, _, eb) mcl_util.deal_damage(a, 2, { type = "arrow", source = pl }); check("arrow damage does not sweep", eb.health == 20, eb.health) end),
			case(1.5, "mace", function(a, _, _, pushed)
				punch(a, 2); local first = pushed()
				check("mace: a charged punch pushes the neighbour", first > 3, first)
				local b2 = core.add_entity(vector.new(3, 8, 1), "mobs_mc:zombie")
				local v = b2:get_velocity(); punch(a, 0.05)
				check("mace: an immediate second punch does not push", vector.distance(b2:get_velocity(), v) < 0.5)
			end),
			case(1.5, "mace", function(a, ea, _, pushed) ea.health = 1; punch(a, 2); check("mace: a killing punch after recharging pushes", pushed() > 3, pushed()) end),
			case(1.5, "mace", function(a, _, _, pushed) mcl_util.deal_damage(a, 2, { type = "arrow", source = pl }); check("arrow damage does not push", pushed() < 0.5, pushed()) end),
			case(0.1, "saber", function(a)
				conflictresolution.set("pvp", false)
				check("PvP off: other players are not pushed", medieval_weapons.may_push(pl, "someoneelse") == false)
				conflictresolution.set("pvp", true)
				check("PvP on: other players are pushed", medieval_weapons.may_push(pl, "someoneelse") == true)
				conflictresolution.set("pvp", false)
				for _, o in ipairs(core.get_objects_inside_radius(vector.new(3, 8, 0), 30)) do if not o:is_player() then o:remove() end end
				mcl_damage.heal_player(pl, 20) -- the zombies hit back during the cases
				hurt = {}
				local hp = pl:get_hp()
				mcl_damage.damage_player(pl, 3, { type = "generic" })
				check("a hit on a player reaches the damage callbacks", #hurt == 1 and hurt[1] > 0, #hurt .. " lost=" .. tostring(hurt[1]) .. " hp " .. hp .. " -> " .. pl:get_hp())
				hurt = {}
				mcl_damage.damage_player(pl, 1000, { type = "generic" })
				check("a killing blow on a player runs no damage callback", #hurt == 0 and pl:get_hp() == 0, #hurt .. " hp " .. pl:get_hp())
			end),
		}
		local i = 0
		local function nxt()
			i = i + 1
			if cases[i] then return cases[i](nxt) end
			log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
			log("SCENARIO_DONE"); core.request_shutdown("done")
		end
		nxt()
	end)
end
core.after(12, run)
