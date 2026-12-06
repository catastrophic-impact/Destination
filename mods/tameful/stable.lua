-- Stable: snapshots of pets, downed recovery, resummon.
local S = core.get_translator("tameful")
local roster = tameful.roster
local cfg = tameful.cfg

----------------------------------------------------------------------------------
-- Snapshots, stable, downed, resummon
----------------------------------------------------------------------------------
-- The picture in /tameful uses the pet's real mesh and textures (some animals, like wolves, compute theirs).
local function remember_look(rec, ent)
	local props = ent.object:get_properties()
	if props and props.mesh and props.textures and #props.textures > 0 then
		rec.mesh = props.mesh
		rec.textures = table.copy(props.textures)
		rec.anim_frame = ent.animation and ent.animation.stand_start or 0
	end
end

-- Serialized staticdata of a loaded pet (what Mineclonia itself would save), plus its hp numbers.
local function capture(ent, rec)
	local t = ent:get_staticdata_table()
	if not t then return nil end
	local props = ent.object:get_properties()
	rec.hp_max = props and props.hp_max or rec.hp_max
	rec.hp = math.max(0, t.health or rec.hp or 0)
	rec.order = ent.order
	remember_look(rec, ent)
	return t
end

local function retire_copy(rec)
	rec.epoch = (rec.epoch or 0) + 1
	rec.loaded = false
end

-- Put a pet into the stable. downed = recovery countdown. keep_entity = the caller removes it (on_die).
function tameful.stable(id, downed, keep_entity)
	local rec, owner = tameful.find_record(id)
	if not rec then return false end
	local ent = tameful.find_loaded(id)
	if ent then
		-- a rider is dismounted properly first (size, camera, animation); removing the pet under them would leave them shrunk
		if ent.driver and ent.driver:is_valid() then ent:detach(ent.driver, vector.new(0, 0.5, 0)) end
		local t = capture(ent, rec)
		if t then
			t.order = ""
			if downed then t.health = rec.hp_max or t.health end
			t.dead = nil
			rec.snapshot = core.serialize(t)
			if downed then rec.hp = rec.hp_max end
		end
		if not keep_entity then ent.object:remove() end
	end
	-- (an unloaded pet is stabled from its last saved snapshot; its stale copy is retired below)
	if not rec.snapshot then return false end
	retire_copy(rec)
	rec.order = ""
	if downed then
		rec.status = "downed"
		rec.ready_at = core.get_gametime() + cfg.get("downed_seconds")
	else
		rec.status = "stabled"
		rec.ready_at = nil
	end
	tameful.save()
	return true
end

function tameful.ready_in(rec)
	if rec.status ~= "downed" or not rec.ready_at then return 0 end
	return math.max(0, math.ceil(rec.ready_at - core.get_gametime()))
end

-- Where a pet appears: two blocks in front of the player, or on the player when that spot is solid or unloaded.
function tameful.spawn_pos(player)
	local ppos, dir = player:get_pos(), player:get_look_dir()
	local pos = vector.new(ppos.x + dir.x * 2, ppos.y + 0.6, ppos.z + dir.z * 2)
	local n = core.get_node_or_nil(pos)
	if not n or core.registered_nodes[n.name] == nil or core.registered_nodes[n.name].walkable then
		pos = vector.offset(ppos, 0, 0.6, 0)
	end
	return pos
end

-- Bring a stabled pet out next to the player. Returns ok, reason.
function tameful.resummon(id, player)
	local pname = player:get_player_name()
	local rec = roster[pname] and roster[pname][id]
	if not rec then return false, "unknown" end
	if rec.status == "out" then return false, "already out" end
	if tameful.ready_in(rec) > 0 then
		return false, S("@1 is still recovering (@2 s).", rec.name, tameful.ready_in(rec))
	end
	local max = cfg.get("max_summoned")
	if max > 0 and tameful.out_count(pname) >= max then
		return false, S("You already have @1 pet(s) out (limit).", max)
	end
	if not rec.snapshot then return false, "no snapshot" end
	local t = core.deserialize(rec.snapshot)
	if not t then return false, "bad snapshot" end

	local pos = tameful.spawn_pos(player)

	-- State first: the activation check below accepts only the copy that matches the roster.
	rec.epoch = (rec.epoch or 0) + 1
	rec.status = "out"
	rec.ready_at = nil
	rec.loaded = true
	t.order = ""
	t._tameful_epoch = rec.epoch
	t.nametag = tameful.display_name(rec, pname, nil)
	if rec.hp_max and (t.health or 0) <= 0 then t.health = rec.hp_max end
	local obj = core.add_entity(pos, rec.kind, core.serialize(t))
	if not obj then
		rec.status = "stabled"
		rec.loaded = false
		return false, "could not spawn"
	end
	tameful.save()
	return true
end


tameful.remember_look = remember_look
tameful.capture = capture
