-- Wiki dump: writes the facts the wiki shows (commands, items of our mods) to <world>/wiki_gen.json, then stops the server.
-- Run: lt test wiki_dump --no-client --no-restart ; then tools/wiki_build.sh --dump copies the file into wiki/data/generated.js.
local OURS = {}
for _, m in ipairs({ "bees", "conflictresolution", "dungeoneer", "effects", "hq", "identifiable", "legendary", "luanti_fixes", "medieval_weapons", "mobcrate",
	"immersive_survival", "multiversatile", "nosleep", "peaceandquiet", "populations", "redalert", "skindependence", "spawnmanager", "tameful", "uikit", "wavematrix" }) do OURS[m] = true end
local function clean(s) return (s:gsub("\27%(T@[^%)]*%)", ""):gsub("\27[EF]", ""):gsub("\27%(c@[^%)]*%)", "")) end
core.after(4, function()
	local out = { commands = {}, items = {} }
	for name, def in pairs(core.registered_chatcommands) do
		if OURS[def.mod_origin or ""] then
			local privs = {}
			for p in pairs(def.privs or {}) do privs[#privs + 1] = p end
			table.sort(privs)
			out.commands[name] = { mod = def.mod_origin, params = def.params or "", desc = clean(def.description or ""), privs = privs }
		end
	end
	for name, def in pairs(core.registered_items) do
		if OURS[def.mod_origin or ""] and name ~= "" then
			local tex = def.inventory_image
			if (not tex or tex == "") and def.tiles then local t = def.tiles[1]; tex = type(t) == "table" and (t.name or t.image) or t end
			local it = { mod = def.mod_origin, type = def.type, desc = clean(def.description or ""), texture = tex or "", groups = def.groups or {} }
			if def.tool_capabilities then
				local tc = def.tool_capabilities
				it.tool = { interval = tc.full_punch_interval, damage = tc.damage_groups, max_level = tc.max_drop_level }
			end
			if def.range then it.range = def.range end
			out.items[name] = it
		end
	end
	-- legendary gear: gods with their property lists per class, the numbers, and the gods each dungeon type favours
	if rawget(_G, "legendary") then
		out.legendary = { themes = legendary.themes, order = legendary.theme_order, chance = legendary.CHANCE, lightning_chance = legendary.LIGHTNING_CHANCE,
			dur_base = legendary.DUR_BASE, dur_per_level = legendary.DUR_PER_LEVEL, cooldown_factor = legendary.COOLDOWN_FACTOR, bolt = legendary.BOLT,
			effect_names = legendary.EFFECT_NAMES }
	end
	if rawget(_G, "dungeoneer") then
		out.dungeon_types = {}
		for id, t in pairs(dungeoneer.types) do out.dungeon_types[id] = { name = t.name, gods = t.gods } end
		out.loot = dungeoneer.LOOT_PCT
	end
	-- tameful: foods per animal (item names), pet stats per species, setting defaults
	if rawget(_G, "tameful") then
		local ALIAS = { ["mobs_mc:cat"] = true, ["mobs_mc:dog"] = true, ["mobs_mc:baby_strider"] = true, ["mobs_mc:killer_bunny"] = true }
		local function label(e)
			if e:sub(1, 6) == "group:" then return "any " .. e:sub(7) end
			local d = core.registered_items[e]
			return d and clean(d.description or e):gsub("\n.*", "") or e
		end
		local animals = {}
		for ent, list in pairs(tameful.FOODS) do
			if not ALIAS[ent] then
				local foods = {}
				for _, e in ipairs(list) do foods[#foods + 1] = label(e) end
				local st = tameful.stats_for(ent)
				animals[ent] = { name = clean(tameful.kind_description(ent)), foods = foods, stats = { speed = st.speed, jump = st.jump, attack = st.attack,
					weapon = st.weapon, armor = st.armor, armor_points = st.armor_points, hp = st.hp, crit = st.crit } }
			end
		end
		out.tameful = { animals = animals, settings = tameful.cfg.defaults, walk_speed = tameful.WALK_SPEED }
	end
	if rawget(_G, "medieval_weapons") then out.medieval = { sweep = medieval_weapons.sweep, mace = medieval_weapons.mace } end
	if rawget(_G, "populations") then
		out.populations = { settings = populations.cfg.defaults, combat = populations.COMBAT, armor_choices = populations.cfg.armor_choices, sword_choices = populations.cfg.sword_choices }
	end
	if rawget(_G, "hq") then
		local list = {}
		for _, id in ipairs(hq.order) do local d = hq.shortcuts[id]; list[#list + 1] = { id = id, name = d.name, command = d.command, short = d.short } end
		out.hq = { shortcuts = list }
	end
	-- every other mod that publishes a DEFAULTS table (settings and their defaults)
	for name in pairs(OURS) do
		local m = rawget(_G, name)
		if type(m) == "table" and type(m.DEFAULTS) == "table" and not out[name] then out[name] = { settings = m.DEFAULTS } end
	end
	if rawget(_G, "wavematrix") and out.wavematrix then
		local b, d = 0, 0
		for _, song in ipairs(wavematrix.songs or {}) do
			if song.group == wavematrix.GROUP_BUNDLED then b = b + 1 elseif song.group == wavematrix.GROUP_DISCS then d = d + 1 end
		end
		out.wavematrix.bundled, out.wavematrix.discs = b, d
	end
	if rawget(_G, "effects") then
		local list = {}
		for _, e in ipairs(effects.list) do list[#list + 1] = { id = e.id, label = clean(e.label or e.id), tooltip = clean(e.tooltip or "") } end
		out.effects = { list = list }
	end
	if rawget(_G, "bees") then out.bees = { anger_seconds = bees.ANGER_SECONDS, sting_die_after = bees.STING_DIE_AFTER, hive_max = bees.HIVE_MAX } end
	if rawget(_G, "multiversatile") then
		local dims = {}
		for _, d in ipairs(multiversatile.list()) do
			dims[#dims + 1] = { name = d.name:sub(1, 1):upper() .. d.name:sub(2), build_height = d.build_max - d.build_min,  slots = d.slots and d.slots.count or 0 }
		end
		out.multiversatile = { dimensions = dims, margin = multiversatile.margin }
	end
	local f = io.open(core.get_worldpath() .. "/wiki_gen.json", "w")
	f:write(core.write_json(out, true)); f:close()
	core.log("action", "[WIKIDUMP] done")
	core.request_shutdown("done")
end)
