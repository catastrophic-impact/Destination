-- Photographer scene for the wiki (lt scene wiki_scene). Control by files in the world folder (polled every second, deleted after use):
--   cmd.txt: "run <type> <tier>"  builds a dungeon and writes scene_info.txt (rooms with kind/type/centre/half size, slot origin)
--            "cam <x> <y> <z> <yaw_deg> <pitch_deg>"  teleports the tester (x,y,z relative to the slot origin; yaw 0 = +z, 270 = +x east)
--            "kill"  removes all monsters near the tester      "quit"  shuts the server down
--            "world" / "pet <mob> <dx> <dz> [yaw]" / "clear"  open-world mode: origin = ground under the tester, tame animals that stay put
-- The tester is creative, flying, immortal and has no HUD.
local wp = core.get_worldpath()
local function log(s) core.log("action", "[WSC] " .. s) end
local cur
local function write(name, text) local f = io.open(wp .. "/" .. name, "w"); if f then f:write(text); f:close() end end
local function run_cmd(player, line)
	local a = {}
	for w in line:gmatch("%S+") do a[#a + 1] = w end
	if a[1] == "run" then
		-- 10 slots only: take the previous scene away first (the tester stands outside while it is rebuilt)
		local build, removing
		if cur and cur.id then
			local id = cur.id; cur = nil; removing = true
			multiversatile.go(player, vector.new(0, 90, 0), { remember = false }, function()
				local ok, why = dungeoneer.remove_run(id, function() build() end)
				if ok == false then log("REMOVE_FAILED " .. tostring(why)); build() end
			end)
		end
		build = function() dungeoneer.new_run(tonumber(a[3]) or 3, a[2], function(run, err)
			if not run then log("RUN_FAILED " .. tostring(err)); return end
			local minp = multiversatile.slot_area("dungeon", run.slot)
			local l = dungeoneer.run_layout(run)
			cur = { minp = minp, l = l, id = run.id }
			local out = { "origin " .. minp.x .. " " .. minp.y .. " " .. minp.z }
			for i, r in ipairs(l.rooms) do out[#out + 1] = ("%d %s %s cx=%d cz=%d y0=%d hs=%d"):format(i, r.kind or "?", r.type or "-", r.cx, r.cz, r.y0, r.hs or 0) end
			write("scene_info.txt", table.concat(out, "\n") .. "\n")
			local s = l.start
			multiversatile.go(player, vector.new(minp.x + s.cx, minp.y + s.y0, minp.z + s.cz), { remember = false }, function() log("RUN_READY") end)
		end) end
		if not removing then build() end
	elseif a[1] == "cam" and cur then
		local p = vector.new(cur.minp.x + tonumber(a[2]), cur.minp.y + tonumber(a[3]), cur.minp.z + tonumber(a[4]))
		multiversatile.go(player, p, { yaw = math.rad(tonumber(a[5]) or 0), remember = false }, function()
			player:set_look_vertical(math.rad(tonumber(a[6]) or 0)); log("CAM_READY")
		end)
	elseif a[1] == "probe" and cur then -- probe x z : the nodes of the column (relative x,z) from y0-2 up to 14 above the first room
		local x, z = tonumber(a[2]), tonumber(a[3])
		local out = {}
		for y = cur.l.start.y0 - 2, cur.l.start.y0 + 14 do
			local n = core.get_node(vector.new(cur.minp.x + x, cur.minp.y + y, cur.minp.z + z)).name
			out[#out + 1] = ("y=%d %s"):format(y, n)
		end
		write("scene_probe.txt", table.concat(out, "\n") .. "\n")
	elseif a[1] == "mobs" and cur then -- mobs : every non-player object within 150 of the tester, with its position relative to the slot origin
		local out = {}
		for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 150)) do
			if not o:is_player() then
				local e = o:get_luaentity(); local p = vector.subtract(o:get_pos(), cur.minp)
				out[#out + 1] = ("%s %d %d %d size=%s"):format(e and e.name or "?", p.x, p.y, p.z, tostring(e and e.visual_size and e.visual_size.x))
			end
		end
		write("scene_mobs.txt", table.concat(out, "\n") .. "\n")
	elseif a[1] == "world" then -- world : treat the ground under the tester as the origin for cam/pet (no dungeon)
		local p = vector.round(player:get_pos())
		for _ = 1, 20 do if core.get_node(p).name == "air" then p.y = p.y - 1 else break end end
		cur = { minp = vector.new(p.x, p.y + 1, p.z), world = true }
		log("WORLD_READY " .. core.pos_to_string(cur.minp))
	elseif a[1] == "pet" and cur then -- pet <mob> <dx> <dz> [yaw_deg] : spawn, tame (lead) and let it stay; positions relative to the origin
		tameful.cfg.set("immersive_taming", false)
		tameful.cfg.set("max_summoned", 0)
		local obj = core.add_entity(vector.add(cur.minp, vector.new(tonumber(a[3]), 0, tonumber(a[4]))), "mobs_mc:" .. a[2])
		local ent = obj and obj:get_luaentity()
		if not ent then log("PET_FAILED " .. a[2]); return end
		player:get_inventory():add_item("main", "tameful:lead 1")
		player:set_wielded_item(ItemStack("tameful:lead"))
		ent.on_rightclick(ent, player)
		for _, f in ipairs(core.registered_on_player_receive_fields) do if f(player, "tameful:tame", { yes = "true" }) then break end end
		core.close_formspec("tester", "tameful:tame")
		ent.order = "sit"
		if a[5] then obj:set_yaw(math.rad(tonumber(a[5]))) end
		log("PET_READY " .. a[2])
	elseif a[1] == "spawn" and cur then -- spawn <mob> <dx> <dz> [yaw_deg] : a plain mob (mobs_mc:<mob>), no taming
		local obj = core.add_entity(vector.add(cur.minp, vector.new(tonumber(a[3]), 0, tonumber(a[4]))), (a[2]:find(":") and a[2]) or ("mobs_mc:" .. a[2]))
		if obj and a[5] then obj:set_yaw(math.rad(tonumber(a[5]))) end
		log((obj and "SPAWN_READY " or "SPAWN_FAILED ") .. a[2])
	elseif a[1] == "chat" then -- chat <command> [param...] : run a chat command as the tester (opens its screen)
		local cmd = a[2]; local def = core.registered_chatcommands[cmd]
		if def then table.remove(a, 1); table.remove(a, 1); def.func("tester", table.concat(a, " ")) end
		log("CHAT_DONE " .. tostring(cmd))
	elseif a[1] == "node" and cur then -- node <name> <dx> <dy> <dz> [param2] : place a node relative to the origin (loads the area first)
		local pos = vector.add(cur.minp, vector.new(tonumber(a[3]), tonumber(a[4]), tonumber(a[5])))
		core.load_area(vector.offset(pos, -2, -2, -2), vector.offset(pos, 2, 2, 2))
		core.set_node(pos, { name = a[2], param2 = tonumber(a[6]) or 0 })
		log("NODE_READY " .. a[2])
	elseif a[1] == "id" then -- id on|off : the Identifiable look-at panel for the tester
		if rawget(_G, "identifiable") then identifiable.get(player).enabled = (a[2] == "on") end
	elseif a[1] == "close" then core.close_formspec("tester", "")
	elseif a[1] == "time" then core.set_timeofday(tonumber(a[2]) or 0.5)
	elseif a[1] == "clear" then
		for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 80)) do if not o:is_player() then o:remove() end end
	elseif a[1] == "kill" then
		for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 100)) do if not o:is_player() then o:remove() end end
	elseif a[1] == "quit" then core.request_shutdown("done")
	end
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(14, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true, creative = true })
		mcl_gamemode.set_gamemode(player, "creative") -- mobs ignore creative players
		if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end -- no look-at tooltip in the pictures
		player:set_armor_groups({ immortal = 1 })
		core.register_on_player_hpchange(function(p, d) if p:get_player_name() == "tester" and d < 0 then return 0, true end end, true)
		player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false })
		local function poll()
			local f = io.open(wp .. "/cmd.txt", "r")
			if f then local t = f:read("*a"); f:close(); os.remove(wp .. "/cmd.txt"); for line in t:gmatch("[^\n]+") do run_cmd(player, line) end end
			core.after(1, poll)
		end
		poll()
		log("SHOT_READY scene")
	end)
end)
