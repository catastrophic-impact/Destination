-- The loot chest in the boss room: sealed until the boss is dead (it will not open and cannot be broken), filled from the dungeon's tier.
local S = core.get_translator("dungeoneer")

local function chest_form(pos, title)
	local spos = pos.x .. "," .. pos.y .. "," .. pos.z
	local F, col = core.formspec_escape, function(t) return core.colorize(mcl_formspec.label_color, t) end
	return table.concat({
		"formspec_version[4]", "size[11.75,10.425]",
		"label[0.375,0.375;", F(col(title)), "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 0.75, 9, 3),
		"list[nodemeta:", spos, ";main;0.375,0.75;9,3;]",
		"label[0.375,4.7;", F(col(S("Inventory"))), "]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 5.1, 9, 3),
		"list[current_player;main;0.375,5.1;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 9.05, 9, 1),
		"list[current_player;main;0.375,9.05;9,1;]",
		"listring[nodemeta:", spos, ";main]", "listring[current_player;main]",
	})
end

local function sealed(pos)
	local id = core.get_meta(pos):get_int("dungeoneer_run")
	local run = dungeoneer.runs()[tostring(id)]
	return run and not run.cleared
end

core.register_node("dungeoneer:chest", {
	description = S("Dungeon Chest"),
	tiles = { "dungeoneer_chest_top.png", "dungeoneer_chest_top.png", "dungeoneer_chest_side.png", "dungeoneer_chest_side.png", "dungeoneer_chest_side.png", "dungeoneer_chest_front.png" },
	paramtype2 = "facedir", is_ground_content = false,
	groups = { handy = 1, axey = 1, deco_block = 1, unmovable_by_piston = 1 },
	sounds = mcl_sounds.node_sound_wood_defaults and mcl_sounds.node_sound_wood_defaults() or nil,
	_mcl_blast_resistance = 2.5, _mcl_hardness = 2.5,
	on_construct = function(pos) core.get_meta(pos):get_inventory():set_size("main", 27) end,
	-- the next-tier key is only for a player who was inside when the boss died, only one each, and only while carrying no key
	allow_metadata_inventory_take = function(pos, listname, index, stack, player)
		if stack:get_name():find("^dungeoneer:key_") then
			local run = dungeoneer.runs()[tostring(core.get_meta(pos):get_int("dungeoneer_run"))]
			local name = player:get_player_name()
			if not run or not run.key_for or not run.key_for[name] or (run.key_taken and run.key_taken[name]) or dungeoneer.carries_key(player) then return 0 end
		end
		return stack:get_count()
	end,
	on_metadata_inventory_take = function(pos, listname, index, stack, player)
		if stack:get_name():find("^dungeoneer:key_") then
			local run = dungeoneer.runs()[tostring(core.get_meta(pos):get_int("dungeoneer_run"))]
			if run then run.key_taken = run.key_taken or {}; run.key_taken[player:get_player_name()] = true; dungeoneer.update_run(run) end
		end
	end,
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if stack:get_name():find("^dungeoneer:key_") then return 0 end -- keys are not stored back
		return stack:get_count()
	end,
	can_dig = function(pos) return not sealed(pos) and core.get_meta(pos):get_inventory():is_empty("main") end,
	on_blast = function(pos) if sealed(pos) then return end core.remove_node(pos) end,
	on_rightclick = function(pos, node, player)
		if sealed(pos) then
			if rawget(_G, "mcl_title") then mcl_title.set(player, "actionbar", { text = S("The chest is sealed until the boss is dead."), color = "white", stay = 60 }) end
			return
		end
		core.show_formspec(player:get_player_name(), "dungeoneer:chest", chest_form(pos, S("Dungeon Chest")))
	end,
})

-- Side chests (1-3 per dungeon, in room corners): ordinary chests with standard loot, never sealed.
core.register_node("dungeoneer:side_chest", {
	description = S("Dungeon Side Chest"),
	tiles = { "dungeoneer_chest_top.png", "dungeoneer_chest_top.png", "dungeoneer_chest_side.png", "dungeoneer_chest_side.png", "dungeoneer_chest_side.png", "dungeoneer_chest_front.png" },
	paramtype2 = "facedir", is_ground_content = false,
	groups = { handy = 1, axey = 1, deco_block = 1, unmovable_by_piston = 1 },
	sounds = mcl_sounds.node_sound_wood_defaults and mcl_sounds.node_sound_wood_defaults() or nil,
	_mcl_blast_resistance = 2.5, _mcl_hardness = 2.5,
	on_construct = function(pos) core.get_meta(pos):get_inventory():set_size("main", 27) end,
	can_dig = function(pos) return core.get_meta(pos):get_inventory():is_empty("main") end,
	on_blast = function() end,
	on_rightclick = function(pos, node, player)
		core.show_formspec(player:get_player_name(), "dungeoneer:chest", chest_form(pos, S("Dungeon Side Chest")))
	end,
})

-- fill every side chest of a freshly built run (found by scanning the slot)
function dungeoneer.fill_side_chests(run, minp, maxp)
	local n = 0
	for _, pos in ipairs(core.find_nodes_in_area(minp, maxp, "dungeoneer:side_chest")) do
		local m = core.get_meta(pos); m:set_int("dungeoneer_run", run.id) -- marks it as ours: it does not keep an empty run alive
		local inv = m:get_inventory(); inv:set_size("main", 27); inv:set_list("main", {})
		dungeoneer.side_loot(run, inv, PcgRandom(run.seed + 11 + pos.x * 31 + pos.z * 17))
		n = n + 1
	end
	return n
end

-- The chest starts empty: the loot is added when the boss dies, per player (loot.lua), plus the next-tier key.
function dungeoneer.fill_chest(run, pos)
	local m = core.get_meta(pos); m:set_int("dungeoneer_run", run.id)
	local inv = m:get_inventory(); inv:set_size("main", 27)
	inv:set_list("main", {})
end

-- The boss is dead: every player inside right now (a dead player who has not respawned yet still counts) is owed the next-tier key; the
-- chest gets one per player (none for tier 6: there is nothing above it). A player takes theirs whenever they come back for it.
function dungeoneer.award_keys(run, minp, layout)
	local names = dungeoneer.players_inside(run)
	run.key_for, run.key_taken = {}, {}
	for _, n in ipairs(names) do run.key_for[n] = true end
	dungeoneer.update_run(run)
	local c = layout.chest
	local inv = core.get_meta(vector.new(minp.x + c.x, minp.y + c.y, minp.z + c.z)):get_inventory()
	inv:set_size("main", 27)
	dungeoneer.award_loot(run, inv, math.max(1, #names))
	if run.tier >= 6 then return names end
	for _ = 1, #names do inv:add_item("main", dungeoneer.make_key(run.tier + 1, run.type)) end
	return names
end
