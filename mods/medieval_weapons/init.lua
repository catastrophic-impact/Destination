-- Medieval weapons: nine weapon types added to every Mineclonia tool material (stone, copper, gold, iron, diamond, netherite) through
-- mcl_tools.add_to_sets. They are LOOT ONLY (no crafting recipes): Dungeoneer's loot pool picks them up (dungeoneer/loot.lua).
-- Idea and textures: Medival Combat by jawmer (code MIT, textures CC BY 4.0); the game code here is our own. No critical-hit rules yet
-- (crit chance comes with the classes work), no armor bonus on saber/rapier.
-- Stats are relative to the sword of the same material: damage delta, attack interval (the sword is 0.625 s), reach (default 4).
local S = core.get_translator("medieval_weapons")
local WEAPONS = {
	-- name         label          dmg  interval reach  extra groups                 text
	{ "saber",       "Saber",       -1, 0.50, nil, {},                           "Lighter and faster than a sword." },
	{ "rapier",      "Rapier",      -2, 0.40, nil, {},                           "Lighter and faster than a saber." },
	{ "dagger",      "Dagger",      -3, 0.30, 3,   {},                           "The fastest weapon, but short reach and little damage." },
	{ "spear",       "Spear",       -1, 0.80, 5,   {},                           "A little slower and weaker than a sword, with more reach." },
	{ "pike",        "Pike",        -2, 1.00, 6.5, {},                           "Slower and weaker than a sword, with a lot more reach." },
	{ "battle_axe",  "Battle Axe",   2, 1.00, nil, { axe = 1 },                  "Slower than a sword but hits harder, and cuts wood." },
	{ "mace",        "Mace",         1, 1.20, nil, { mw_mace = 1 },              "Slow and heavy: a hit throws the target and everything around it back." },
	{ "halberd",     "Halberd",      4, 1.60, 5,   {},                           "The hardest hitter of all, with some reach, but very slow." },
	{ "great_sword", "Great Sword",  2, 1.10, 4.8, { mw_sweep = 1 },             "Slower and stronger than a sword, with more reach. Hits sweep around the target." },
}
local SETS = { -- set name, label, sword damage of the set
	{ "stone", "Stone", 5 }, { "copper", "Copper", 5 }, { "gold", "Golden", 4 }, { "iron", "Iron", 6 }, { "diamond", "Diamond", 7 }, { "netherite", "Netherite", 9 },
}

-- numbers of the two area abilities (the wiki reads this table)
medieval_weapons = { sweep = { radius = 2.5, factor = 0.5 }, mace = { radius = 3.5, push = 6, target_push = 9 } }
local MW = medieval_weapons
for _, w in ipairs(WEAPONS) do
	local name, label, dmg, interval, reach, extra, text = unpack(w)
	local is_axe = extra.axe == 1
	local base = table.copy(mcl_tools.commondefs[is_axe and "axe" or "sword"])
	local groups = { weapon = 1 }
	if is_axe then groups.axe = 1; groups.tool = 1 else groups.sword = 1 end
	for k, v in pairs(extra) do groups[k] = v end
	local common = {
		longdesc = S(text) .. " " .. S("Found as loot in dungeons."),
		usagehelp = S("Hold it and attack."),
		groups = groups,
		diggroups = base.diggroups,
		_mcl_diggroups = base._mcl_diggroups,
		craft_shapes = {},
	}
	local tools = {}
	for _, s in ipairs(SETS) do
		tools[s[1]] = {
			on_place = is_axe and mcl_tools.tool_place_funcs.axe or nil, -- strips logs, scrapes copper
			description = S("@1 @2", S(s[2]), S(label)),
			_tt_help = S(text),
			inventory_image = "medieval_" .. name .. "_" .. s[1] .. ".png",
			range = reach,
			tool_capabilities = { full_punch_interval = interval, damage_groups = { fleshy = math.max(1, s[3] + dmg) } },
		}
	end
	mcl_tools.add_to_sets("mw_" .. name, common, tools)
	-- add_to_sets gives every tool not called "sword" half the punch uses; our swords should last as long as a sword in fights
	if not is_axe then
		for _, s in ipairs(SETS) do
			local item = "medieval_weapons:mw_" .. name .. "_" .. s[1]
			local caps = table.copy(core.registered_items[item].tool_capabilities)
			caps.punch_attack_uses = mcl_tools.sets[s[1]].uses
			core.override_item(item, { tool_capabilities = caps })
		end
	end
end

-- Great sword: a hit also hurts everything within 2.5 blocks of the target for half the damage. Mace: a charged hit throws the target back
-- hard and pushes everything within 3.5 blocks of it away. Both only on a player's own melee hit, killing blows included.
local busy = false
local last_hit = {} -- player name -> time (us) of the last great sword / mace hit
core.register_on_leaveplayer(function(player) last_hit[player:get_player_name()] = nil end)

-- 0..1: how much of the weapon's attack interval has passed since the player's previous hit with these weapons
local function charge_of(pname, interval)
	local now, last = core.get_us_time(), last_hit[pname]
	last_hit[pname] = now
	return last and math.min(1, (now - last) / 1e6 / interval) or 1
end

-- players are only thrown around when they could be hurt (PvP on)
function MW.may_push(o, pname)
	if not o:is_player() then return true end
	if core.settings:get_bool("enable_pvp") == false then return false end
	local cr = rawget(_G, "conflictresolution") -- not there when the world feature is off
	return not (cr and cr.blocked(o, pname))
end

-- damage = nil for a killing blow (the death callbacks carry no amount)
local function area_hit(obj, damage, reason)
	if busy or (damage and damage <= 0) or not reason or reason.type ~= "player" then return end
	local src = reason.source
	if not src or not src:is_player() or reason.direct ~= src or src == obj then return end
	local wield = src:get_wielded_item()
	local name = wield:get_name()
	local sweep, mace = core.get_item_group(name, "mw_sweep") > 0, core.get_item_group(name, "mw_mace") > 0
	if not (sweep or mace) then return end
	local centre = obj:get_pos()
	if not centre then return end
	local pname = src:get_player_name()
	local caps = wield:get_tool_capabilities()
	local charge = charge_of(pname, caps.full_punch_interval)
	local function ally(o)
		if o == src or o == obj then return true end
		local e = o:get_luaentity()
		-- the player's own pets, and anybody else's tamed animals (the same rule as Conflict Resolution's pet protection)
		return e and e.owner ~= nil and e.owner ~= ""
	end
	local function fighter(o) return not ally(o) and (o:is_player() or (o:get_luaentity() and o:get_luaentity().is_mob)) end
	if sweep then
		damage = damage or caps.damage_groups.fleshy * charge
		busy = true
		-- pcall: busy must never stay set, or the sweep would be dead until the server restarts
		local ok, err = pcall(function()
			for _, o in ipairs(core.get_objects_inside_radius(centre, MW.sweep.radius)) do
				if fighter(o) then mcl_util.deal_damage(o, damage * MW.sweep.factor, { type = "player", source = src, direct = src }) end
			end
		end)
		busy = false
		if not ok then core.log("error", "[medieval_weapons] sweep failed: " .. tostring(err)) end
	elseif charge >= 0.9 then -- spam clicking does not push
		local function push(o, strength)
			local d = vector.subtract(o:get_pos(), centre); d.y = 0
			if vector.length(d) < 0.1 then d = vector.new(math.random() - 0.5, 0, math.random() - 0.5) end
			d = vector.multiply(vector.normalize(d), strength); d.y = 4
			o:add_velocity(d)
		end
		if MW.may_push(obj, pname) then push(obj, MW.mace.target_push) end -- extra throw for the target itself
		for _, o in ipairs(core.get_objects_inside_radius(centre, MW.mace.radius)) do
			if fighter(o) and MW.may_push(o, pname) then push(o, MW.mace.push) end
		end
	end
end
mcl_damage.register_on_damage(area_hit)
mcl_damage.register_on_death(function(obj, reason) area_hit(obj, nil, reason) end)
