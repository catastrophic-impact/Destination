-- Pet behaviour: follow AI, wrapping every tameable animal, upkeep (see taming.lua, stable.lua).
local S = core.get_translator("tameful")
local mob_class = mcl_mobs.mob_class
local roster = tameful.roster
local msg = tameful.msg
local cfg = tameful.cfg
local EXCLUDED = tameful.EXCLUDED
local pending, pending_food = tameful._pending, tameful._pending_food
local adopt, tame_formspec = tameful.adopt, tameful.tame_formspec
local remember_look, capture = tameful.remember_look, tameful.capture

function tameful.toggle_order(ent, pname)
	local rec = tameful.find_record(ent._tameful_id)
	if ent.order == "sit" then
		ent.order = ""
		msg(pname, S("@1 follows you.", rec and rec.name or "Pet"))
	else
		ent:stay()
		msg(pname, S("@1 stays here.", rec and rec.name or "Pet"))
	end
	if rec then rec.order = ent.order end
end

local function needs_sneak(ent)
	return ent.saddle == "yes" or ent.name:find("horse", 1, true)
		or ent.name:find("llama", 1, true) or ent.name:find("donkey", 1, true)
		or ent.name:find("mule", 1, true) or ent.name:find("camel", 1, true)
		or ent.name:find("strider", 1, true)
end

----------------------------------------------------------------------------------
-- Follow AI (own function: starts early, runs faster than the animal's walk, brings it along when far)
----------------------------------------------------------------------------------
local FOLLOW_START = 6
local FOLLOW_STOP = 3
local FOLLOW_BONUS = 1.35 -- x movement_speed 6: measured 7.08 blocks/second (tests/tameful_speed_probe)

local function follow_owner(self, self_pos, dtime)
	if not self._tameful_id or (self.order or "") ~= "" or self.object:get_attach() then
		self.tameful_follow = nil
		return false
	end
	local owner = self.owner and core.get_player_by_name(self.owner)
	if not owner then return false end
	local opos = owner:get_pos()
	local d = vector.distance(self_pos, opos)
	if d > cfg.get("follow_teleport") then
		if self:teleport_to_owner(owner, opos) then
			self.tameful_follow = nil
			return false
		end
	end
	if d > FOLLOW_START or (self.tameful_follow and d > FOLLOW_STOP) then
		if self:check_timer("tameful_path", 0.4) then
			local penalties = table.merge(self.gwp_penalties, { WATER = 0.0 })
			self:gopath(opos, FOLLOW_BONUS, nil, 1, penalties)
		end
		self.tameful_follow = true
		return "tameful_follow"
	end
	if self.tameful_follow then
		self.tameful_follow = nil
		self:cancel_navigation()
		self:halt_in_tracks()
	end
	return false
end

-- Baby animals do not tag along behind a parent that is a pet (Mineclonia's herd-following picks the nearest adult of the species).
local function follow_herd_not_pets(self, pos)
	local f = self.herd_following
	local fe = f and f:get_luaentity()
	if fe and fe._tameful_id then self.herd_following = nil; return false end
	local orig_same = self.same_species_p
	self.same_species_p = function(me, other)
		if other._tameful_id then return false end
		return orig_same(me, other)
	end
	local r = mob_class.follow_herd(self, pos)
	self.same_species_p = nil
	return r
end

tameful._follow_herd = follow_herd_not_pets

----------------------------------------------------------------------------------
-- Wrap every tameable animal
----------------------------------------------------------------------------------
local NO_BREED = { ["mobs_mc:mule"] = true, ["mobs_mc:skeleton_horse"] = true, ["mobs_mc:zombie_horse"] = true }
local WILD_BREEDS = { ["mobs_mc:horse"] = true, ["mobs_mc:donkey"] = true, ["mobs_mc:llama"] = true }
local function wrap_mob(name)
	local ent = core.registered_entities[name]
	if not ent then return end
	ent._tameful_wrapped = true

	-- Whenever the engine saves or unloads a pet its state is kept in the roster too: a pet left far behind (unloaded) can then still be
	-- sent to the stable, and comes back exactly as it was.
	local orig_static = ent.get_staticdata or mob_class.get_staticdata
	ent.get_staticdata = function(self)
		local s = orig_static(self)
		local id = self._tameful_id
		local rec = s and id and tameful.find_record(id)
		if rec and rec.status == "out" and (self._tameful_epoch or 0) == (rec.epoch or 0) then
			rec.snapshot = s
			tameful._snap_dirty = true
		end
		return s
	end

	local base = ent.ai_functions or mob_class.ai_functions
	local combined = { mob_class.sit_if_ordered, mob_class.check_attack, mob_class.check_breeding, tameful.relax_home, follow_owner }
	for _, fn in ipairs(base) do
		if fn ~= mob_class.sit_if_ordered and fn ~= mob_class.check_travel_to_owner and fn ~= mob_class.check_attack and fn ~= mob_class.check_breeding then
			combined[#combined + 1] = (fn == mob_class.follow_herd) and follow_herd_not_pets or fn
		end
	end
	ent.ai_functions = combined

	-- Legs: Mineclonia scales the walk animation with velocity; pets move 2-6x faster than the wild animal (pig follow 7 b/s = 9.7 leg cycles/s,
	-- measured by tests/tameful_anim_probe), so cap the walk cycle rate.
	local orig_anim = ent.set_animation_speed or mob_class.set_animation_speed
	ent.set_animation_speed = function(self, custom_speed)
		orig_anim(self, custom_speed)
		if self._tameful_id and (self._current_animation == "walk" or self._current_animation == "run") then
			local range, speed = self.object:get_animation()
			if range and speed and range.y > range.x then
				local cap = (range.y - range.x) * tameful.MAX_LEG_CYCLES
				if speed > cap then self.object:set_animation_frame_speed(cap) end
			end
		end
	end

	-- Striders: no cold slow-down/shivering out of lava for pets, and keep the ride speed we set (Mineclonia resets drive_bonus when they leave lava).
	if name == "mobs_mc:strider" then
		local orig_ai = ent.ai_step
		ent.ai_step = function(self, dtime)
			orig_ai(self, dtime)
			if self._tameful_id then
				if self._aground then
					self:remove_physics_factor("movement_speed", "mobs_mc:strider_out_of_water")
					if self.shaking then self.shaking = false; self:set_textures(self.base_texture) end
				end
				if self._tameful_riding and self._tameful_drive_bonus then self.drive_bonus = self._tameful_drive_bonus end
			end
		end
	end

	-- Rabbits hop: pets hop again sooner so a following rabbit keeps up.
	if name == "mobs_mc:rabbit" then
		local orig_ms = ent.movement_step
		ent.movement_step = function(self, dtime, moveresult)
			orig_ms(self, dtime, moveresult)
			if self._tameful_id and self._jump_delay and self._jump_delay > tameful.RABBIT_HOP_DELAY then
				self._jump_delay = tameful.RABBIT_HOP_DELAY
			end
		end
	end

	-- targeting: our rule first; the species' own rules only act while it is not a pet
	local rules = { tameful.target_rule }
	for _, fn in ipairs(ent._targeting_rules or mob_class._targeting_rules or {}) do
		rules[#rules + 1] = function(self, ...)
			if self._tameful_id then return nil end
			return fn(self, ...)
		end
	end
	ent._targeting_rules = rules

	-- Breeding: pets never breed; every wild animal can (horses, donkeys and llamas need no taming first); mules and undead horses never do.
	local orig_bp = ent.breeding_possible or mob_class.breeding_possible
	ent.breeding_possible = function(self)
		if self._tameful_id or NO_BREED[self.name] then return false end
		if WILD_BREEDS[self.name] then return mob_class.breeding_possible(self) end
		return orig_bp(self)
	end
	-- Mineclonia marks every baby as tamed (with the parent's owner, none for a wild parent): a wild-born baby would never be tameable. Wild babies stay wild.
	local orig_on_breed = ent.on_breed or mob_class.on_breed
	ent.on_breed = function(self, mate)
		orig_on_breed(self, mate)
		local pos = self.object:get_pos()
		core.after(0, function()
			for _, o in ipairs(core.get_objects_inside_radius(pos, 3)) do
				local e = o:get_luaentity()
				if e and e.child and e.name == self.name and e.tamed and (e.owner == nil or e.owner == "") then e.tamed = false end
			end
		end)
	end
	-- Bats have no AI step at all (their motion is random flying, run_ai does nothing): run the standard mate search from there and fly towards the mate.
	if name == "mobs_mc:bat" and not ent._tameful_bat_ai then
		ent._tameful_bat_ai = true
		local orig_run_ai = ent.run_ai
		ent.run_ai = function(self, dtime, moveresult)
			if self:is_breeding() or self.mate then
				local pos = self.object:get_pos()
				self._resting = false
				mob_class.check_breeding(self, pos, dtime)
				local mate = self.mate
				if mate and mate:is_valid() then self._target_pos = vector.floor(mate:get_pos()) end
			end
			if orig_run_ai then return orig_run_ai(self, dtime, moveresult) end
		end
	end
	-- animals follow a player holding one of their foods
	if tameful.FOODS[name] and not ent._tameful_follow_set then
		local follow = {}
		for _, e in ipairs(tameful.FOODS[name]) do if e:sub(1, 6) ~= "group:" then follow[#follow + 1] = e end end
		if name ~= "bees:bee" then ent.follow = follow end
		ent._tameful_follow_set = true
	end

	local orig_click = ent.on_rightclick
	ent.on_rightclick = function(self, clicker)
		if clicker and clicker:is_player() then
			local pname = clicker:get_player_name()
			local item = clicker:get_wielded_item()
			local iname = item:get_name()
			if tameful.is_food(self.name, iname) and tameful.food_click(self, clicker) then return end
			if cfg.get("immersive_taming") and iname == "mcl_mobitems:bone" and (self.name == "mobs_mc:wolf") and not self.tamed then return end -- bones no longer tame wolves
			if iname == "mcl_farming:cookie" and self.name == "mobs_mc:parrot" then return end -- Mineclonia poisons a parrot fed a cookie: removed
			if iname == "tameful:lead" and not self.tamed and not self.child and not cfg.get("immersive_taming") then -- the lead is the Simple way
				pending[pname] = self.object
				core.show_formspec(pname, "tameful:tame", tame_formspec(tameful.kind_description(self.name), clicker))
				return
			end
			if self._tameful_id and self.owner == pname then
				if iname == "default:stick" or iname == "mcl_core:stick" then
					tameful.show_pet(pname, self)
					return
				end
				if item:is_empty() then
					if clicker:get_player_control().sneak or not needs_sneak(self) then
						tameful.toggle_order(self, pname)
						return
					end
				end
			end
		end
		if orig_click then return orig_click(self, clicker) end
	end

	-- Stale / orphaned copies disappear on activation.
	local orig_activate = ent.on_activate
	ent.on_activate = function(self, staticdata, dtime)
		local r = orig_activate(self, staticdata, dtime)
		if r == false then return r end
		local id = self._tameful_id
		if id then
			tameful.apply_stats(self, false)
			local rec = tameful.find_record(id)
			if not rec then
				if tameful.is_released(id) then self.object:remove(); return false end -- a stale copy of a released pet
				tameful.untame(self)
			elseif rec.status ~= "out" or (self._tameful_epoch or 0) ~= (rec.epoch or 0) then
				self.object:remove()
				return false
			end
		end
		return r
	end

	local orig_die = ent.on_die
	ent.on_die = function(self, pos, reason)
		local id = self._tameful_id
		if id then
			local rec, owner = tameful.find_record(id)
			if rec then
				if cfg.get("immortal") then
					tameful.stable(id, true, true)
					msg(owner, S("@1 was downed and is recovering in the stable.", rec.name))
					return true -- no death, no drops: Mineclonia removes this copy
				end
				roster[owner][id] = nil
				tameful.save()
				msg(owner, S("@1 has died.", rec.name))
			end
		end
		if orig_die then return orig_die(self, pos, reason) end
	end
end

core.register_on_mods_loaded(function()
	for name, def in pairs(mcl_mobs.registered_mobs) do
		if def.type == "animal" and not EXCLUDED[name] then
			wrap_mob(name)
		end
	end
end)

----------------------------------------------------------------------------------
-- Upkeep: positions/health of loaded pets, dimension change, downed recovery
----------------------------------------------------------------------------------
local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 2 then return end
	timer = 0
	local seen = {}
	local to_stable = {}
	for _, ent in pairs(core.luaentities) do
		local id = ent._tameful_id
		-- Animals tamed the vanilla way (wolves, cats, horses...) become Tameful pets.
		if not id and ent.tamed and ent.owner and ent.owner ~= "" and not ent.child and ent.is_mob
				and mcl_mobs.registered_mobs[ent.name] and mcl_mobs.registered_mobs[ent.name].type == "animal"
				and not EXCLUDED[ent.name] and ent._tameful_wrapped and ent.object and ent.object:get_pos() then
			adopt(ent, ent.owner, true)
			id = ent._tameful_id
		end
		if id and ent.object then
			local pos = ent.object:get_pos()
			if pos then
				-- regeneration: 1 health every 2 s (this loop's period), starting 10 s after the last damage
				local now = core.get_gametime()
				local hpmax = ent._tameful_stats and ent._tameful_stats.hp
				if hpmax and ent.health then
					if ent._tameful_last_hp and ent.health < ent._tameful_last_hp then ent._tameful_hurt_at = now end
					if cfg.get("regen_health") and ent.health > 0 and ent.health < hpmax and now - (ent._tameful_hurt_at or 0) >= 10 then
						ent.health = math.min(hpmax, ent.health + 1)
					end
					ent._tameful_last_hp = ent.health
				end
				local rec, owner = tameful.find_record(id)
				if rec and rec.status == "out" then
					tameful.refresh_tag(ent)
					rec.pos = pos
					rec.dim = mcl_worlds.pos_to_dimension(pos)
					rec.hp = ent.health
					rec.order = ent.order
					remember_look(rec, ent)
					seen[id] = true
					-- A following pet does not cross dimensions: it waits in the stable.
					local p = core.get_player_by_name(owner)
					if p and (ent.order or "") == "" and mcl_worlds.pos_to_dimension(p:get_pos()) ~= rec.dim then
						to_stable[#to_stable + 1] = id
					end
				end
			end
		end
	end
	for _, id in ipairs(to_stable) do
		local rec, owner = tameful.find_record(id)
		if tameful.stable(id, false) then
			msg(owner, S("@1 was sent to the stable (you changed dimension).", rec.name))
		end
	end
	local dirty = false
	for _, pets in pairs(roster) do
		for id, rec in pairs(pets) do
			local loaded = rec.status == "out" and (seen[id] or false)
			if rec.loaded ~= loaded then rec.loaded = loaded; dirty = true end
		end
	end
	if tameful._snap_dirty then dirty = true; tameful._snap_dirty = nil end
	if dirty then tameful.save() end
end)

-- Logging out: following pets wait in the stable (not resummoned on login). Staying pets stay where they are.
core.register_on_leaveplayer(function(player)
	local pname = player:get_player_name()
	pending[pname] = nil
	pending_food[pname] = nil
	for id, rec in pairs(roster[pname] or {}) do
		if rec.status == "out" and rec.loaded and (rec.order or "") == "" then
			tameful.stable(id, false)
		end
	end
end)

-- Mob Crate: when a pet goes into a crate its last copy is saved in the roster, so the stable can still take it (and the crate's copy is deleted if released later).
if core.get_modpath("mobcrate") then
	mobcrate.register_on_crate(function(ent)
		local id = ent._tameful_id
		local rec = id and tameful.find_record(id)
		if not rec then return end
		local t = capture(ent, rec)
		if t then t.order = ""; t.dead = nil; rec.snapshot = core.serialize(t) end
		rec.loaded = false
		tameful.save()
	end)
end

tameful._wrap_ready = true

