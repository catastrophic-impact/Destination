local function log(s) core.log("action", "[LEG_PROCS] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function legend(name, props)
	local st = ItemStack(name)
	st:get_meta():set_string("legendary:data", core.serialize({ theme = "ares", name = "Test", props = props }))
	return st
end
local calls = {}
local orig = mcl_potions.give_effect_by_level
mcl_potions.give_effect_by_level = function(n, o, l, d, p) calls[#calls + 1] = n .. l .. ":" .. tostring(d); return orig(n, o, l, d, p) end

local function run()
	local pl = core.get_connected_players()[1]
	if not pl then return core.after(1, run) end
	legendary.CHANCE = 100; legendary.LIGHTNING_CHANCE = 100
	pl:set_pos(vector.new(0, 8, 0))
	core.after(3, function()
		-- tooltip / name
		local st = legend("mcl_tools:sword_iron", { { "hit", "slowness", 3 } })
		-- hit on a mob
		local mob = core.add_entity(vector.new(3, 8, 0), "mobs_mc:zombie")
		pl:set_wielded_item(st)
		calls = {}
		mcl_damage.run_damage_callbacks(mob, 5, { source = pl, type = "player" })
		check("hit: slowness 3 on the mob, 20 s", calls[1] == "slowness3:20", table.concat(calls, ","))
		check("hit: mob really has slowness", mcl_potions.has_effect(mob, "slowness"))
		calls = {}
		mcl_damage.run_damage_callbacks(mob, 5, { source = pl, type = "player" })
		check("hit again inside the cooldown (60 s): nothing", #calls == 0, table.concat(calls, ","))
		-- only real hits count: an explosion caused by the player does not trigger the sword, an arrow does
		pl:set_wielded_item(legend("mcl_tools:sword_iron", { { "hit", "weakness", 1 } }))
		calls = {}
		mcl_damage.run_damage_callbacks(mob, 5, { source = pl, type = "explosion" })
		check("hit: an explosion with the player as source does not trigger the sword", #calls == 0, table.concat(calls, ","))
		mcl_damage.run_damage_callbacks(mob, 5, { source = pl, type = "arrow" })
		check("hit: an arrow does", calls[1] == "weakness1:10", table.concat(calls, ","))
		pl:set_wielded_item(st)
		-- hurt: wearer
		local inv = pl:get_inventory()
		inv:set_stack("armor", 3, legend("mcl_armor:chestplate_leather", { { "hurt", "resistance", 2 } }))
		calls = {}
		mcl_damage.run_damage_callbacks(pl, 3, { type = "mob" })
		check("hurt: resistance 2 on the wearer, 15 s", calls[1] == "resistance2:15", table.concat(calls, ","))
		check("hurt: wearer really has resistance", mcl_potions.has_effect(pl, "resistance"))
		-- always on (wielded)
		pl:set_wielded_item(legend("mcl_tools:pick_iron", { { "on", "night_vision", 1 } }))
		core.after(2.5, function()
			check("always-on: night vision while wielded", mcl_potions.has_effect(pl, "night_vision"))
			-- boss resists, creative player not targeted
			local boss_like = core.add_entity(vector.new(3, 8, 3), "mobs_mc:zombie")
			boss_like:get_luaentity().name = "dungeoneer:boss"
			pl:set_wielded_item(legend("mcl_tools:sword_iron", { { "hit", "withering", 2 } }))
			calls = {}
			mcl_damage.run_damage_callbacks(boss_like, 5, { source = pl, type = "player" })
			check("hit: boss resists withering", #calls == 0, table.concat(calls, ","))
			local z = core.add_entity(vector.new(3, 8, -3), "mobs_mc:zombie"); local ze = z:get_luaentity()
			core.after(0.6, function()
				ze.health = 20; local hp0 = pl:get_hp()
				pl:set_wielded_item(legend("mcl_tools:sword_iron", { { "hit", "lightning", 3 } }))
				legendary.CHANCE = 100; legendary.LIGHTNING_CHANCE = 100
				mcl_damage.run_damage_callbacks(z, 5, { source = pl, type = "player" })
				check("lightning: the target took 10 damage", ze.health <= 10, tostring(ze.health))
				check("lightning: the wielder is not hurt", pl:get_hp() == hp0)
				log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
			log("SCENARIO_DONE"); core.request_shutdown("done")
			end)
		end)
	end)
end
core.after(12, run)
