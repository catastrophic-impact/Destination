-- Monster packs. Nothing spawns on its own in the dungeon dimension (Mineclonia only spawns in its own dimensions); every monster is
-- placed by hand when the dungeon is built, tagged with its run (_dg_run), persistent (never despawned for distance).
-- Dungeon monsters never hurt each other (arrows, bites, summoned helpers).
local KINDS = {
	{ "mobs_mc:zombie", "mobs_mc:skeleton" },
	{ "mobs_mc:zombie", "mobs_mc:skeleton", "mobs_mc:husk", "mobs_mc:spider" },
	{ "mobs_mc:zombie", "mobs_mc:skeleton", "mobs_mc:husk", "mobs_mc:spider", "mobs_mc:stray", "mobs_mc:vindicator" },
	{ "mobs_mc:zombie", "mobs_mc:skeleton", "mobs_mc:husk", "mobs_mc:spider", "mobs_mc:stray", "mobs_mc:vindicator", "mobs_mc:witherskeleton" },
	{ "mobs_mc:husk", "mobs_mc:spider", "mobs_mc:stray", "mobs_mc:vindicator", "mobs_mc:witherskeleton", "mobs_mc:pillager" },
	{ "mobs_mc:husk", "mobs_mc:stray", "mobs_mc:vindicator", "mobs_mc:witherskeleton", "mobs_mc:pillager", "mobs_mc:evoker", "mobs_mc:creeper" },
}
-- THE CHALLENGE OF A TIER (design, 2026-11-30): tier N is built for a player in material N gear (leather, copper, gold/chain, iron, diamond, netherite).
-- Every step: more monsters per room, monsters that take less damage (HEALTH divides it), monsters that hit harder (DAMAGE multiplies what a
-- player takes, see below), nastier kinds (ranged pillagers, evokers), a tougher boss with more moves, and a longer path (generator.lua).
-- Under-geared players can still win by skill, but the numbers make the tier before the right gear a grind and two tiers early a wall.
local COUNT = { { 2, 3 }, { 3, 4 }, { 3, 5 }, { 4, 6 }, { 5, 7 }, { 6, 8 } }
local HEALTH = { 1.0, 1.25, 1.5, 1.75, 2.25, 3.0 } -- tougher with the tier: damage taken is divided by this (works whenever the monster is active)
dungeoneer.DAMAGE_MULT = { 1.0, 1.15, 1.3, 1.5, 1.8, 2.2 } -- what a dungeon monster's hit does to a player is multiplied by this

for t, list in ipairs(KINDS) do -- only kinds this game has
	local ok = {}
	for _, k in ipairs(list) do if core.registered_entities[k] then ok[#ok + 1] = k end end
	KINDS[t] = ok
end
function dungeoneer.kinds_for(tier, type_)
	type_ = type_ or dungeoneer._cur_type or "castle"
	return dungeoneer.type_kinds(type_, tier) or KINDS[tier]
end

-- Tag a monster as belonging to a run.
function dungeoneer.tag_mob(obj, run_id)
	local ent = obj and obj:get_luaentity()
	if not ent then return end
	ent._dg_run = run_id
	ent.persistent = true
	return ent
end

function dungeoneer.spawn_mobs(run, minp, layout)
	local rng = PcgRandom(run.seed + 1)
	dungeoneer._cur_type = run.type or "castle"
	local kinds, cnt = dungeoneer.kinds_for(run.tier), COUNT[run.tier]
	local n_total = 0
	-- a monster needs two free blocks (props, pillars and walls are solid): when the wanted spot is taken, look around the room, else skip it
	local function clear(pos)
		for _, y in ipairs({ 0, 1 }) do
			local def = core.registered_nodes[core.get_node(vector.offset(pos, 0, y, 0)).name]
			if not def or def.walkable then return false end
		end
		return true
	end
	local function put(r, dx, dz, kind)
		local pos = vector.new(minp.x + r.cx + dx, minp.y + r.y0 + 0.5, minp.z + r.cz + dz)
		if not clear(vector.round(pos)) then
			pos = nil
			for _ = 1, 40 do
				local hs = math.max(1, (r.hs or 2) - 1)
				local ax, az = math.random(-hs, hs), math.random(-hs, hs)
				local p = vector.new(minp.x + r.cx + ax, minp.y + r.y0 + 0.5, minp.z + r.cz + az)
				if clear(vector.round(p)) and not (r.hex and dungeoneer.hex_outside(r.hs, ax, az, 1.5)) then pos = p; break end
			end
			if not pos then return end
		end
		local obj = core.add_entity(pos, kind)
		if not obj then core.log("warning", "[dungeoneer] add_entity failed: " .. kind .. " at " .. core.pos_to_string(pos, 0)) end
		local ent = dungeoneer.tag_mob(obj, run.id)
		if ent then n_total = n_total + 1; ent._dg_hp = HEALTH[run.tier]; ent._dg_tier_mult = dungeoneer.DAMAGE_MULT[run.tier] end
	end
	for _, r in ipairs(layout.rooms) do
		if r.kind == "room" then
			local t = dungeoneer.room_types[r.type] or {}
			local ks = t.kinds and t.kinds(run.tier) or kinds
			local n = math.max(1, math.floor(rng:next(cnt[1], cnt[2]) * (t.count or 1) * (layout.mob_factor or 1) + 0.5))
			for _ = 1, n do
				local dx, dz
				for _ = 1, 30 do
					dx, dz = rng:next(-r.hs + 1, r.hs - 1), rng:next(-r.hs + 1, r.hs - 1)
					if (not t.free or t.free(dx, dz, r.hs)) and not (r.hex and dungeoneer.hex_outside(r.hs, dx, dz, 1.5)) then break end
				end
				put(r, dx, dz, ks[rng:next(1, #ks)])
			end
			if t.fixed then for _, f in ipairs(t.fixed(r, run.tier)) do put(r, f[1], f[2], f[3]) end end
		end
	end
	-- hallway cells (corridor-only): one or two monsters in the middle of the bend/straight
	for _, h in ipairs(layout.halls or {}) do
		for _ = 1, rng:next(1, 2) do put(h, rng:next(-1, 1), rng:next(-1, 1), kinds[rng:next(1, #kinds)]) end
	end
	dungeoneer._cur_type = nil
	core.log("action", "[dungeoneer] spawned " .. n_total .. " monsters for run " .. run.id)
	return n_total
end

-- harder hits with the tier (the boss has its own damage numbers)
mcl_damage.register_modifier(function(obj, damage, reason)
	if not obj:is_player() or not reason or damage <= 0 then return end
	local ent = reason.source and reason.source:get_luaentity()
	if ent and ent._dg_run and ent.name ~= "dungeoneer:boss" and ent._dg_tier_mult then return damage * ent._dg_tier_mult end
end)

-- no friendly fire: damage from one dungeon monster (or its arrow/summon) to another is ignored
local mob_class = mcl_mobs.mob_class
local orig = mob_class.receive_damage
function mob_class:receive_damage(mcl_reason, damage)
	if self._dg_run and self._dg_hp and damage > 0 then damage = damage / self._dg_hp end
	if self._dg_run and mcl_reason then
		for _, o in ipairs({ mcl_reason.source, mcl_reason.direct }) do
			if o and o:get_luaentity() then
				local e = o:get_luaentity()
				local src = e._dg_run and e or (e._source_object and e._source_object:get_luaentity())
				if src and src._dg_run then return false end
			end
		end
	end
	return orig(self, mcl_reason, damage)
end
