local function log(s) core.log("action", "[RIDEDOWN_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function tame(player, kind, base)
	local obj = core.add_entity(base, "mobs_mc:" .. kind)
	local ent = obj:get_luaentity()
	player:get_inventory():add_item("main", "tameful:lead 1")
	player:set_wielded_item(ItemStack("tameful:lead"))
	ent.on_rightclick(ent, player)
	for _, f in ipairs(core.registered_on_player_receive_fields) do
		if f(player, "tameful:tame", { yes = "true" }) then break end
	end
	return obj, ent
end
local function state(player) -- one-line timeline
	local p = player:get_properties()
	return string.format("attach=%s vis=%.2f,%.2f", tostring(player:get_attach() ~= nil), p.visual_size.x, p.visual_size.y)
end
local function case(player, kind, base, how, done)
	local vs0 = player:get_properties().visual_size
	local obj, ent = tame(player, kind, base)
	core.after(2, function()
		local id = ent._tameful_id
		player:set_pos(vector.offset(obj:get_pos(), 1.5, 0, 0))
		local ok, why = tameful.ride(ent, player)
		check(kind .. "/" .. how .. ": mounted", ok == true, tostring(why))
		log(kind .. "/" .. how .. " before: " .. state(player))
		if how == "downed" then
			if rawget(_G, "conflictresolution") and conflictresolution.set then conflictresolution.set("protect_own", false) end
			obj:punch(player, 1.0, { full_punch_interval = 1.0, damage_groups = { fleshy = 1000 } }, nil)
		else
			tameful.stable(id, false)
		end
		core.after(1.5, function()
			local rec = tameful.find_record(id)
			log(kind .. "/" .. how .. " after: " .. state(player) .. " status=" .. tostring(rec and rec.status))
			check(kind .. "/" .. how .. ": pet gone from the world", tameful.find_loaded(id) == nil)
			check(kind .. "/" .. how .. ": record " .. (how == "downed" and "downed" or "stabled"), rec and rec.status == (how == "downed" and "downed" or "stabled"))
			check(kind .. "/" .. how .. ": rider free", player:get_attach() == nil)
			local vs = player:get_properties().visual_size
			check(kind .. "/" .. how .. ": rider size restored", math.abs(vs.x - vs0.x) < 0.01 and math.abs(vs.y - vs0.y) < 0.01, state(player))
			player:set_pos(base)
			done()
		end)
	end)
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(18, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		tameful.cfg.set("max_summoned", 0)
		tameful.cfg.set("immersive_taming", false)
		local base = vector.offset(vector.round(player:get_pos()), 0, 1, 0)
		local list = { { "horse", "downed" }, { "horse", "stable" }, { "cow", "downed" }, { "cow", "stable" } }
		local i = 0
		local function nxt()
			i = i + 1
			if not list[i] then log("SCENARIO_DONE"); return core.request_shutdown("done") end
			local ok, err = pcall(case, player, list[i][1], base, list[i][2], nxt)
			if not ok then log("FAIL " .. list[i][1] .. " error: " .. tostring(err)); nxt() end
		end
		nxt()
	end)
end)
