-- Triggers: hit effects (weapon/tool hits something), hurt effects (armor/shield wearer is hit), always-on effects (worn / wielded), lightning.
-- Cooldown per player and property = 3 x the effect duration (starts when it triggers). An effect never stacks on itself (a longer one is kept by Mineclonia).
local cooldown = {}  -- key -> time (s) until which the property is ready again
local function now() return core.get_us_time() / 1e6 end

-- Our own lightning bolt at a position: the picture and thunder of Mineclonia's bolt, damage 4 + 2 per level to everything within 3 blocks
-- except the wielder and the wielder's pets. (mcl_lightning.strike needs sky/ground checks that failed on most hits and also hurts the wielder.)
legendary.BOLT = { base = 4, per_level = 2, radius = 3 } -- damage = base + per_level x level within radius nodes (the wiki reads this)
function legendary.bolt(pos, level, src)
	if not pos then return end
	local size = (mcl_lightning and mcl_lightning.size) or 100
	local ppos = vector.offset(pos, 0, size / 2 + 0.5, 0)
	core.add_particlespawner({ amount = 1, time = 0.2, minpos = ppos, maxpos = ppos, minexptime = 0.2, maxexptime = 0.2,
		minsize = size * 10, maxsize = size * 10, collisiondetection = true, vertical = true,
		texture = "lightning_lightning_" .. math.random(1, 3) .. ".png", glow = core.LIGHT_MAX })
	core.sound_play({ name = "lightning_thunder", gain = 4 }, { pos = pos, max_hear_distance = 80 }, true)
	local owner = src and src:is_player() and src:get_player_name()
	for _, o in ipairs(core.get_objects_inside_radius(pos, legendary.BOLT.radius)) do
		local e = o:get_luaentity()
		if o ~= src and not (e and owner and e.owner == owner) and (o:is_player() or (e and e.is_mob)) then
			mcl_util.deal_damage(o, legendary.BOLT.base + legendary.BOLT.per_level * level, { type = "lightning_bolt", source = src, direct = src })
		end
	end
end

local NEGATIVE = { slowness = true, weakness = true, withering = true, blindness = true, fatigue = true, poison = true }
-- damage types that count as a hit WITH the item: melee and tools ("player"), arrows. Explosions, fire and the bolt's own damage do not.
local HIT_TYPES = { player = true, arrow = true }

local function give(effect, obj, level, dur)
	if NEGATIVE[effect] then
		if obj:is_player() and core.is_creative_enabled(obj:get_player_name()) then return end
		local ent = obj:get_luaentity()
		if ent and ent.name == "dungeoneer:boss" then return end -- bosses resist heavy debuffs
	end
	mcl_potions.give_effect_by_level(effect, obj, level, dur)
end

local function try(owner, idx, p, kind, fn)
	if math.random(100) > (p[2] == "lightning" and legendary.LIGHTNING_CHANCE or legendary.CHANCE) then return end
	local key = owner .. ":" .. kind .. idx .. ":" .. p[2]
	local t = now()
	if (cooldown[key] or 0) > t then return end
	local dur = p[2] == "lightning" and legendary.LIGHTNING_COOLDOWN / legendary.COOLDOWN_FACTOR or legendary.duration(p[3])
	cooldown[key] = t + dur * legendary.COOLDOWN_FACTOR
	fn(dur)
end

mcl_damage.register_on_damage(function(obj, damage, reason)
	if damage <= 0 or not obj or not obj:get_pos() then return end
	local src = reason and reason.source
	-- hit: the attacker's wielded item
	if src and src:is_player() and src ~= obj and HIT_TYPES[reason.type] then
		local d = legendary.get(src:get_wielded_item())
		if d then
			local pname = src:get_player_name()
			for i, p in ipairs(d.props) do
				if p[1] == "hit" then
					try(pname, i, p, "hit", function(dur)
						if p[2] == "lightning" then
							legendary.bolt(obj:get_pos(), p[3], src)
						else
							give(p[2], obj, p[3], dur)
						end
					end)
				end
			end
		end
	end
	-- hurt: the wearer's armor and shield
	if obj:is_player() then
		local inv, pname = obj:get_inventory(), obj:get_player_name()
		for _, list in ipairs({ "armor", "offhand" }) do
			for si, st in ipairs(inv:get_list(list) or {}) do
				local d = legendary.get(st)
				if d then
					for i, p in ipairs(d.props) do
						if p[1] == "hurt" then
							try(pname, list .. si .. "_" .. i, p, "hurt", function(dur) give(p[2], obj, p[3], dur) end)
						end
					end
				end
			end
		end
	end
end)

-- always-on effects: refreshed once a second while the piece is worn / the item is wielded (short duration so they end at once when taken off)
local acc = 0
core.register_globalstep(function(dt)
	acc = acc + dt
	if acc < 1 then return end
	acc = 0
	for _, pl in ipairs(core.get_connected_players()) do
		local inv = pl:get_inventory()
		local stacks = { pl:get_wielded_item() }
		for _, st in ipairs(inv:get_list("armor") or {}) do stacks[#stacks + 1] = st end
		for _, st in ipairs(inv:get_list("offhand") or {}) do stacks[#stacks + 1] = st end
		for _, st in ipairs(stacks) do
			local d = legendary.get(st)
			if d then
				for _, p in ipairs(d.props) do
					if p[1] == "on" then mcl_potions.give_effect_by_level(p[2], pl, p[3], 3, true) end
				end
			end
		end
	end
end)

-- cooldown keys are "<player>:<kind><slot>:<property>": drop a player's when they leave (the table would only grow)
core.register_on_leaveplayer(function(player)
	local prefix = player:get_player_name() .. ":"
	for key in pairs(cooldown) do
		if key:sub(1, #prefix) == prefix then cooldown[key] = nil end
	end
end)
