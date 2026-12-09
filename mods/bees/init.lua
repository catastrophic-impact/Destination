-- Bees: the bee mob (flies, forages, breeds, spawns in the wild). Hives: hive.lua, homing: brain.lua, anger and stings: anger.lua.
-- Model and textures: bees_bee.* (credit in LICENSE.txt). Referenced ONLY here, so a replacement is a file swap.
local S = core.get_translator("bees")
bees = bees or {}
dofile(core.get_modpath("bees") .. "/hive.lua")
local mob_class = mcl_mobs.mob_class

local MESH = "bees_bee.obj"
local TORSO, FEATURES, WINGS = "bees_bee_torso.png^[multiply:#f2b822", "bees_bee_features.png", "bees_bee_wings.png"
local FEATURES_ANGRY = "bees_bee_features_angry.png" -- red eyes while angry

local WING_FRAME = { WINGS .. "^[verticalframe:2:0", WINGS .. "^[verticalframe:2:1" }
local WING_PERIOD = 0.12 -- seconds per wing frame
local WING_RANGE = 40 -- only animate bees this close to a player (each change is a network update)

local bee = {
	description = S("Bee"),
	type = "animal",
	_spawn_category = "rare_animal", -- own small cap (spawnmanager): wild bees stay rare and do not compete with cows
	can_despawn = false, -- a beekeeper's bees must never vanish while the player is away
	persistent = true,
	hp_min = 10, hp_max = 10,
	xp_min = 1, xp_max = 3,
	collisionbox = { -0.25, -0.2, -0.25, 0.25, 0.2, 0.25 },
	visual = "mesh",
	mesh = MESH,
	backface_culling = false, -- the wings are flat planes: with culling they vanish or flip depending on the viewing angle
	rotate = 180, -- the model's head is at -z, entities face +z: without this the bee flies tail first
	textures = { { TORSO, FEATURES, WINGS .. "^[verticalframe:2:0" } },
	visual_size = { x = 5.5, y = 5.5 }, -- entity meshes are 1/10 node per unit; the model is ~0.93 wide, so ~0.5 node
	animation = { stand_start = 0, stand_end = 0, walk_start = 0, walk_end = 0, fly_start = 0, fly_end = 0 },
	_no_fall_damage = true,
	gravity_drag = 0.6,
	floats = 1,
	sounds = { damage = { name = "bees_bee", gain = 0.8 }, death = "bees_bee", distance = 14 },
	physical = true,
	movement_speed = 1.5,
	airborne_speed = 14, -- in the air mcl_mobs uses this instead of movement_speed (default 8); measured (tests/bees_speed_probe): 4.5 = ~1 node/s (slow), 9 = ~1.6, 14 = ~2.5
	_hovers = true, -- without a goal an airborne mob falls unless this is set
	airborne = true,
	makes_footstep_sound = false,
	pace_interval = 0.5, -- bees are nearly always on the move (default: idle 5 s, then 1 in 120 per check)
	pace_chance = 1,
	pace_height = 4,
	pace_width = 6,
}

-- The model has no animation (the wings flutter by texture, see ai_step), but Mineclonia sends animation commands to every mob; the client then
-- logged a warning on each wing redraw, dozens a second. So none are ever sent.
function bee:set_animation() end
function bee:set_animation_speed() end

-- Bees drift slowly 1-3 nodes above the ground (or flowers) and never perch.
local function walkable(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	return not def or def.walkable ~= false or (def.groups and (def.groups.liquid or 0) > 0)
end

function bee:airborne_pacing_target(pos, width, height, groups)
	local base = vector.round(pos)
	for _ = 1, 10 do
		local t = vector.offset(base, math.random(-width, width), math.random(-1, 1), math.random(-width, width))
		if not walkable(t) and (not self._hive or vector.distance(t, self._hive) < bees.LEASH - 2) then
			-- height above the first solid node below, searched 5 nodes down
			local above
			for d = 1, 5 do
				if walkable(vector.offset(t, 0, -d, 0)) then above = d; break end
			end
			if above and above >= 1 and above <= 3 then return t end
		end
	end
end

function bee:ai_step(dtime)
	mob_class.ai_step(self, dtime)
	-- the frame follows the clock (not a per-bee dtime sum), so the flutter keeps an even beat whatever the server step is
	local want = math.floor(core.get_us_time() / 1000000 / WING_PERIOD) % 2 + 1
	if want == self._wing_i then return end
	local pos = self.object:get_pos()
	if not pos then return end
	local near = false
	for _, pl in ipairs(core.get_connected_players()) do
		if vector.distance(pl:get_pos(), pos) < WING_RANGE then near = true; break end
	end
	if not near then return end
	self._wing_i = want
	self.object:set_properties({ textures = { TORSO, self._angry_until and FEATURES_ANGRY or FEATURES, WING_FRAME[self._wing_i] } })
end

dofile(core.get_modpath("bees") .. "/brain.lua")
dofile(core.get_modpath("bees") .. "/anger.lua")
bee.receive_damage = bees.receive_damage

-- Breeding: two adult bees fed a flower go into love mode and make a baby (Mineclonia's husbandry code does the rest).
-- Any item in group "flower" counts, so flowers of other mods work too. `follow` only has to exist (it switches on following).
bee.follow = {}
function bee:follow_holding(obj)
	return core.get_item_group(obj:get_wielded_item():get_name(), "flower") > 0
end
function bee:on_rightclick(clicker)
	if self:follow_holding(clicker) and self:feed_tame(clicker, 2, true, false) then return end
end

-- The default on_breed marks the baby tamed (it is meant for pets); a baby bee is wild, like its parents, and finds a hive itself.
function bee:on_breed(mate)
	local child = mcl_mobs.spawn_child(self.object:get_pos(), self.name)
	if child then
		local le = child:get_luaentity()
		if le then le._hive = self._hive and vector.copy(self._hive) end
	end
end

bee.ai_functions = {
	bees.check_anger,
	mob_class.check_frightened,
	mob_class.check_breeding,
	bees.check_hive,
	mob_class.check_pace,
}

mcl_mobs.register_mob("bees:bee", bee)

-- Wild bees: rare (weight 1; farm animals use 10), small groups of 2-3 on grass in flowery biomes.
local bee_spawner = table.merge(mobs_mc.animal_spawner, {
	name = "bees:bee",
	spawn_category = "rare_animal",
	weight = 1,
	pack_min = 2,
	pack_max = 3,
	biomes = { "Plains", "SunflowerPlains", "FlowerForest", "Meadow" },
})
-- The bee's collision box is centred on its origin (other mobs stand on it), and the spawner passes the ground surface:
-- without lifting by half the box height the clearance test hits the floor and a bee can never spawn.
local BEE_LIFT = 0.25
function bee_spawner:test_spawn_clearance(spawn_pos, sdata)
	return mobs_mc.animal_spawner.test_spawn_clearance(self, vector.offset(spawn_pos, 0, BEE_LIFT, 0), sdata)
end
-- A bee is persistent and never despawns (a beekeeper's bees must stay), and mob caps only count non-persistent mobs.
-- Wild spawns are therefore created non-persistent and despawnable: they are counted by the rare_animal cap and fade away
-- when no player is near. A bee that goes into a hive and comes out again is a normal persistent bee.
function bee_spawner:spawn(spawn_pos, idx, sdata, pack_size)
	local data = table.copy(sdata or {})
	data.persistent = false
	data.can_despawn = true
	return core.add_entity(vector.offset(spawn_pos, 0, BEE_LIFT + 1, 0), self.name, core.serialize(data))
end
bees.spawner = bee_spawner -- (the spawn test registers a copy for its test biome)
mcl_mobs.register_spawner(bee_spawner)
mcl_mobs.register_egg("bees:bee", S("Bee"), "#f2b822", "#2b2b2b", 0)
