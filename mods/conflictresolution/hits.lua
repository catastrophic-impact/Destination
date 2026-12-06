-- Stops a forbidden attack before Mineclonia acts on it. The damage modifier in init.lua only removes the damage; knockback, fire, potion
-- effects and the victim's anger are applied elsewhere, so every way of reaching a target is checked here as well.
local cr, owner_of, tell = ...

-- true (and the attacker is told why) if `hitter` (a player, mob or projectile) may not touch `victim`
function cr.stops(victim, hitter)
	local attacker = owner_of(hitter)
	local why = cr.blocked(victim, attacker)
	if why then tell(attacker, why) end
	return why ~= nil
end

-- Potions -------------------------------------------------------------------------------------------------------------------
local HARMFUL = { poison = true, withering = true, slowness = true, weakness = true, fatigue = true, blindness = true, darkness = true,
	nausea = true, hunger = true, levitation = true, bad_luck = true, infested = true, oozing = true, weaving = true, wind_charged = true }
local CLOUD_RADIUS, CLOUD_LIFE = 4.5, 30
local thrown -- { by = player name or nil } while a thrown potion's step runs
local clouds = {} -- lingering clouds of players: Mineclonia keeps no thrower on them

local function cloud_owner(victim, wanted)
	local now, pos, found = core.get_us_time() / 1e6, victim:get_pos(), nil
	for i = #clouds, 1, -1 do
		local c = clouds[i]
		if c.ends < now then table.remove(clouds, i)
		elseif pos and wanted(c) and vector.distance(pos, c.pos) <= CLOUD_RADIUS and cr.blocked(victim, c.by) then found = c.by end
	end
	return found
end

local give_effect = mcl_potions.give_effect
function mcl_potions.give_effect(name, object, ...)
	if HARMFUL[name] and object then
		local by
		if thrown then by = thrown.by
		else by = cloud_owner(object, function(c) return c.effects and c.effects[name] end) end
		local why = cr.blocked(object, by)
		if why then
			tell(by, why)
			return false
		end
	end
	return give_effect(name, object, ...)
end

-- an instant (harming / healing) cloud hurts with plain "magic" damage without a source
mcl_damage.register_modifier(function(obj, damage, reason)
	if damage <= 0 or reason.type ~= "magic" or reason.source or reason.direct then return damage end
	local by = cloud_owner(obj, function(c) return not c.effects end)
	if not by then return damage end
	tell(by, cr.blocked(obj, by))
	return 0
end, -100)

local function wrap_potion(def, lingering)
	local on_step = def.on_step
	def.on_step = function(self, ...)
		local by, pos = owner_of(self.object), self.object:get_pos()
		thrown = { by = by }
		on_step(self, ...)
		thrown = nil
		if lingering and by and pos and not self.object:get_pos() then -- it shattered
			clouds[#clouds + 1] = { pos = pos, by = by, effects = self._effect_list, ends = core.get_us_time() / 1e6 + CLOUD_LIFE }
		end
	end
end

-- TNT: remember who lit it (explosions carry no source in Mineclonia) ---------------------------------------------------------
local igniter -- player name while a player's ignite call (or a flaming arrow's hit) runs
local ignite = mcl_tnt.ignite
function mcl_tnt.ignite(pos, ...)
	local e = ignite(pos, ...)
	local ent = e and e:get_luaentity()
	if ent and igniter then ent._cr_igniter = igniter end
	return e
end
local function lit_by(name, fn, ...)
	igniter = name
	local r = fn(...)
	igniter = nil
	return r
end
local tnt = core.registered_nodes["mcl_tnt:tnt"]
local on_ignite, on_arrow_hit = tnt._on_ignite, tnt._on_arrow_hit
core.override_item("mcl_tnt:tnt", {
	_on_ignite = function(player, ...) return lit_by(owner_of(player), on_ignite, player, ...) end,
	_on_arrow_hit = function(pos, arrow, ...) return lit_by(owner_of(arrow.object), on_arrow_hit, pos, arrow, ...) end,
})

-- Punches, arrows, tridents --------------------------------------------------------------------------------------------------
core.register_on_mods_loaded(function()
	-- player victims: every punch callback (damage, knockback, Fire Aspect, hunger ...) is skipped, and the punch counts as handled
	local callbacks = core.registered_on_punchplayers
	for i, fn in ipairs(callbacks) do
		local wrapper = function(player, hitter, ...)
			if hitter and cr.stops(player, hitter) then return true end
			return fn(player, hitter, ...)
		end
		core.callback_origins[wrapper] = core.callback_origins[fn]
		callbacks[i] = wrapper
	end
	for name, def in pairs(core.registered_entities) do
		if def.is_mob and def.on_punch then
			local on_punch = def.on_punch
			def.on_punch = function(self, hitter, ...)
				if hitter and cr.stops(self.object, hitter) then return true end
				return on_punch(self, hitter, ...)
			end
		end
		-- arrows fly through a target they may not hit, as they do when the engine's PvP setting is off
		for _, method in ipairs({ "on_hit_player", "on_hit_object" }) do
			local hit = def._is_arrow and def[method]
			if hit then
				def[method] = function(self, obj, ...)
					if cr.stops(obj, self.object) then return false end
					return hit(self, obj, ...)
				end
			end
		end
		local raycast = def.raycast_entities -- tridents
		if raycast then
			def.raycast_entities = function(self, ...)
				while true do
					local v, obj, point = raycast(self, ...)
					if not (obj and cr.stops(obj, self.object)) then return v, obj, point end
					table.insert(self._objects_seen, obj)
				end
			end
		end
		if name:find("^mcl_potions:.*_flying$") and def.on_step then wrap_potion(def, name:find("_lingering_flying$") ~= nil) end
	end
end)
