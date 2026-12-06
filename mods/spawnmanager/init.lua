-- Spawn manager: tune Mineclonia's mob caps (mcl_mobs.spawn_categories is exposed, no patch needed).
-- A cap is "chunk_mob_cap * loaded chunks / 289", never below min_chunk_mob_cap, counted per category over everything loaded near players.
-- Land animals share ONE category ("creature"), so a rare animal in it would almost never get a slot: rare animals get their own small category.
spawnmanager = {}
local cats = mcl_mobs.spawn_categories
spawnmanager.DEFAULTS = { creature_cap = 12, creature_min = 14, rare_cap = 1, rare_min = 3 } -- the wiki reads this (settings are spawnmanager_<name> in minetest.conf)
local function num(name, default) return tonumber(core.settings:get("spawnmanager_" .. name)) or default end

-- Land animals (cows, sheep, pigs, chickens ...): a little above Mineclonia's 10 so open land does not sit empty.
cats.creature.chunk_mob_cap = num("creature_cap", spawnmanager.DEFAULTS.creature_cap)
cats.creature.min_chunk_mob_cap = num("creature_min", spawnmanager.DEFAULTS.creature_min)

-- Own category for a rare animal. is_animal = true: it is attempted in the slow animal cycle (one attempt per chunk every 10 s).
-- cap/min = how many may exist near players at once. Mobs and their spawner must both use this category name.
function spawnmanager.register_rare_category(name, cap, min)
	assert(not cats[name], "spawnmanager: spawn category '" .. tostring(name) .. "' already exists")
	cats[name] = { chunk_mob_cap = cap, min_chunk_mob_cap = min, is_friendly = false, is_animal = true }
end
spawnmanager.register_rare_category("rare_animal", num("rare_cap", spawnmanager.DEFAULTS.rare_cap), num("rare_min", spawnmanager.DEFAULTS.rare_min))
