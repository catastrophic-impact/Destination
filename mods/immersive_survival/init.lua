-- Immersive Survival (locked world feature). Wraps (listed in patches/MINECLONIA_CHANGES.md): every node's _on_bone_meal,
-- the chicken's do_custom. Adds recipes only through core.register_craft.
if destination_features and not destination_features.enabled("immersive_survival") then return end -- off for this world
local S = core.get_translator("immersive_survival")
immersive_survival = {}

-- Recipes (user 2026-12-08)
core.register_craft({ type = "shapeless", output = "mcl_mobitems:string 3", recipe = { "group:wool" } })
core.register_craft({ type = "shapeless", output = "mcl_wool:white", recipe = { "mcl_mobitems:string", "mcl_mobitems:string", "mcl_mobitems:string" } })
core.register_craft({ type = "shapeless", output = "mcl_mobitems:leather", recipe = { "mcl_mobitems:rotten_flesh" } })
core.register_craft({ output = "mcl_bows:arrow 4", recipe = { { "mcl_core:cobble" }, { "mcl_core:stick" }, { "mcl_core:paper" } } })
core.register_craft({ type = "shapeless", output = "mcl_nether:quartz", recipe = { "group:sand", "mcl_bone_meal:bone_meal" } })

-- Bone meal no longer grows anything: every plant/grass hook says "not applied" (the item is not used up; villagers and
-- dispensers go through the same hook). Still a white dye (sheep, crafting).
core.register_on_mods_loaded(function()
	local names = {}
	for name, def in pairs(core.registered_nodes) do
		if def._on_bone_meal then names[#names + 1] = name end
	end
	for _, name in ipairs(names) do core.override_item(name, { _on_bone_meal = function() return false end }) end
	core.override_item("mcl_bone_meal:bone_meal", {
		_tt_help = S("White dye"),
		_doc_items_longdesc = S("Bone meal is a white dye. It no longer makes plants grow."),
		_doc_items_usagehelp = S("Rightclick a sheep to turn its wool white. Craft it with sand to make quartz."),
	})
	-- Chickens also drop a feather at the egg rate (5 to 10 minutes, own timer). Adult chickens only, like eggs.
	local chicken = core.registered_entities["mobs_mc:chicken"]
	local orig = chicken.do_custom
	chicken.do_custom = function(self, dtime, ...)
		if not self._is_chicken_jockey and not self.child then
			self._feather_timer = (self._feather_timer or math.random(300, 600)) - dtime
			if self._feather_timer <= 0 then
				self._feather_timer = nil
				core.add_item(self.object:get_pos(), "mcl_mobitems:feather")
			end
		end
		return orig(self, dtime, ...)
	end
	-- Farmer villagers: they only fertilize when count_items("mcl_bone_meal:bone_meal") > 0, then walk to crops for up to
	-- 4 s per round for nothing. They are told they own none, so they never start (they still pick it up, harmless).
	local villager = core.registered_entities["mobs_mc:villager"]
	immersive_survival.orig_count_items = villager.count_items
	villager.count_items = function(self, name, ...)
		if name == "mcl_bone_meal:bone_meal" then return 0 end
		return immersive_survival.orig_count_items(self, name, ...)
	end
end)

-- Hunger (user 2026-12-08): the player heals at ANY hunger above 0 (Mineclonia: only 18 or more), at Mineclonia's normal slow
-- speed (1 hp per 4 s, each heal costs the usual exhaustion). At hunger 0: no healing, walking speed halved (sprinting is already
-- refused by mcl_sprint at hunger 6 or less, and fast swimming needs sprint). Starvation damage is removed (user 2026-12-08, re-evaluate later): a modifier at priority 100 turns damage of type "starve" into 0.
local timers, starving = {}, {}
local FACTOR = "immersive_survival:starving"
mcl_player.register_globalstep(function(player, dtime)
	local name = player:get_player_name()
	if core.is_creative_enabled(name) or not mcl_hunger.active then
		if starving[name] then playerphysics.remove_physics_factor(player, "speed", FACTOR); starving[name] = nil end
		return
	end
	local food = mcl_hunger.get_hunger(player)
	local hungry = food <= 0
	if hungry and not starving[name] then
		playerphysics.add_physics_factor(player, "speed", FACTOR, 0.5); starving[name] = true
	elseif not hungry and starving[name] then
		playerphysics.remove_physics_factor(player, "speed", FACTOR); starving[name] = nil
	end
	local t = (timers[name] or 0) + dtime
	if t < 4.0 then timers[name] = t return end
	timers[name] = 0
	if mcl_vars.difficulty > 0 and food >= 1 and food <= 17 then
		local hp = mcl_damage.get_hp(player)
		if hp > 0 and hp < player:get_properties().hp_max then
			mcl_damage.heal_player(player, 1)
			mcl_hunger.exhaust(name, mcl_hunger.EXHAUST_REGEN)
		end
	end
end)
core.register_on_leaveplayer(function(player) local n = player:get_player_name(); timers[n] = nil; starving[n] = nil end)
mcl_damage.register_modifier(function(obj, damage, reason)
	if reason and reason.type == "starve" then return 0 end
	return damage
end, 100)
dofile(core.get_modpath("immersive_survival") .. "/darkness.lua")
dofile(core.get_modpath("immersive_survival") .. "/heldlight.lua")
