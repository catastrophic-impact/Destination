-- Dungeon TYPES (design 2026-11-30). A type decides: which monsters fill it (kinds = { {entity, first tier, last tier}, ... }; castle keeps the
-- tier lists of mobs.lua), which gods are likely on its legendaries (gods = theme ids of mods/legendary, drawn 5x as often as the others), and
-- where its tier 1 key drops (key_type_at below). The look (bricks, light, props) is the same for every type for now: only castle is built
-- visually; the other types differ in monsters and loot until their own blocks exist.
dungeoneer.types = {
	castle = { name = "Castle", gods = { "ares", "athena", "tyr", "odin" } },
	catacombs = { name = "Catacombs", gods = { "hades", "hel", "loki" }, kinds = {
		{ "mobs_mc:skeleton", 1, 6 }, { "mobs_mc:zombie", 1, 4 }, { "mobs_mc:stray", 2, 6 }, { "mobs_mc:husk", 2, 6 },
		{ "mobs_mc:witherskeleton", 3, 6 }, { "mobs_mc:vindicator", 5, 6 } } },
	forge = { name = "Forge", gods = { "hephaestus", "apollo", "hades" }, kinds = {
		{ "mobs_mc:zombified_piglin", 1, 6 }, { "mobs_mc:skeleton", 1, 3 }, { "mobs_mc:magma_cube_small", 2, 6 },
		{ "mobs_mc:witherskeleton", 3, 6 }, { "mobs_mc:piglin_brute", 4, 6 } } },
	sunken = { name = "Sunken Temple", gods = { "poseidon", "skadi", "hermes" }, kinds = {
		{ "mobs_mc:drowned", 1, 6 }, { "mobs_mc:zombie", 1, 3 }, { "mobs_mc:husk", 2, 6 }, { "mobs_mc:stray", 3, 6 },
		{ "mobs_mc:witch", 4, 6 }, { "mobs_mc:vindicator", 5, 6 } } },
	overgrown = { name = "Overgrown Ruin", gods = { "demeter", "artemis", "dionysus", "freya" }, kinds = {
		{ "mobs_mc:spider", 1, 6 }, { "mobs_mc:cave_spider", 1, 4 }, { "mobs_mc:zombie", 2, 4 }, { "mobs_mc:creeper", 2, 6 },
		{ "mobs_mc:witch", 3, 6 }, { "mobs_mc:husk", 4, 6 }, { "mobs_mc:vindicator", 5, 6 }, { "mobs_mc:evoker", 6, 6 } } },
	mine = { name = "Abandoned Mine", gods = { "hephaestus", "hades", "demeter" }, kinds = {
		{ "mobs_mc:zombie", 1, 3 }, { "mobs_mc:skeleton", 1, 6 }, { "mobs_mc:cave_spider", 1, 6 }, { "mobs_mc:creeper", 2, 6 },
		{ "mobs_mc:husk", 3, 6 }, { "mobs_mc:witherskeleton", 4, 6 }, { "mobs_mc:vindicator", 5, 6 } } },
	sand = { name = "Sand Tomb", gods = { "apollo", "hermes", "tyr", "hel" }, kinds = {
		{ "mobs_mc:husk", 1, 6 }, { "mobs_mc:skeleton", 1, 4 }, { "mobs_mc:spider", 2, 6 }, { "mobs_mc:cave_spider", 2, 4 },
		{ "mobs_mc:creeper", 3, 6 }, { "mobs_mc:witherskeleton", 4, 6 }, { "mobs_mc:vindicator", 5, 6 } } },
	ice = { name = "Ice Fortress", gods = { "skadi", "odin", "thor" }, kinds = {
		{ "mobs_mc:stray", 1, 6 }, { "mobs_mc:zombie", 1, 3 }, { "mobs_mc:skeleton", 1, 4 }, { "mobs_mc:witch", 3, 6 },
		{ "mobs_mc:vindicator", 4, 6 }, { "mobs_mc:evoker", 6, 6 } } },
	storm = { name = "Storm Citadel", gods = { "zeus", "thor", "hermes", "apollo" }, kinds = {
		{ "mobs_mc:zombie", 1, 3 }, { "mobs_mc:pillager", 2, 6 }, { "mobs_mc:vindicator", 3, 6 }, { "mobs_mc:creeper", 3, 6 },
		{ "mobs_mc:witch", 4, 6 }, { "mobs_mc:evoker", 5, 6 } } },
}
dungeoneer.type_order = { "castle", "catacombs", "forge", "sunken", "overgrown", "storm", "mine", "sand", "ice" }
function dungeoneer.type_name(t) return dungeoneer.types[t] and dungeoneer.types[t].name or "Castle" end

-- the monsters of a type at a tier (nil for castle: mobs.lua has its own lists); only kinds this game has
function dungeoneer.type_kinds(t, tier)
	local def = dungeoneer.types[t]
	if not def or not def.kinds then return nil end
	local out = {}
	for _, k in ipairs(def.kinds) do
		if tier >= k[2] and tier <= k[3] and core.registered_entities[k[1]] then out[#out + 1] = k[1] end
	end
	return #out > 0 and out or nil
end

-- Where a tier 1 key comes from: the type of the place where a monster was killed. First match wins.
function dungeoneer.key_type_at(pos, mobname)
	local dim = mcl_worlds and mcl_worlds.pos_to_dimension and mcl_worlds.pos_to_dimension(pos)
	if dim == "nether" then return "forge" end
	local node = core.registered_nodes[core.get_node(pos).name]
	if mobname == "mobs_mc:drowned" or mobname == "mobs_mc:guardian" or (node and node.liquidtype ~= "none" and node.groups and (node.groups.water or 0) > 0) then return "sunken" end
	if mobname == "mobs_mc:pillager" or (rawget(_G, "mcl_weather") and mcl_weather.state == "thunder") then return "storm" end
	local bd = core.get_biome_data and core.get_biome_data(pos)
	local bname = bd and core.get_biome_name(bd.biome) or ""
	if pos.y < -20 and (mobname == "mobs_mc:cave_spider" or mobname == "mobs_mc:creeper") then return "mine" end
	if mobname == "mobs_mc:spider" or mobname == "mobs_mc:cave_spider" or bname:find("Jungle") or bname:find("Lush") then return "overgrown" end
	if mobname == "mobs_mc:husk" or bname:find("Desert") or bname:find("Mesa") or bname:find("Badlands") then return "sand" end
	if bname:find("Snow") or bname:find("Ice") or bname:find("Frozen") or (bname:find("Taiga") and pos.y > 60) or mobname == "mobs_mc:stray" then return "ice" end
	if pos.y < 0 then return "catacombs" end
	return "castle"
end
