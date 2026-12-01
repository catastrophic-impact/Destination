local function log(s) core.log("action", "[BEES_PET_PROBE] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local o = vector.offset(vector.round(player:get_pos()), 0, 3, 0)
		local obj = core.add_entity(o, "bees:bee")
		core.after(1, function()
			local ent = obj:get_luaentity()
			tameful.adopt(ent, "tester")
			local id = ent._tameful_id
			local rec = tameful.find_record(id)
			log("snapshot before: " .. tostring(rec.snapshot ~= nil))
			ent:get_staticdata() -- what the engine calls when the area unloads
			log("snapshot after get_staticdata: " .. tostring(rec.snapshot ~= nil))
			obj:remove() -- as if unloaded
			log("stable of unloaded bee: " .. tostring(tameful.stable(id, false)) .. " status=" .. rec.status)
			local pl = core.get_player_by_name("tester")
			log("resummon: " .. tostring((tameful.resummon(id, pl))) .. " found=" .. tostring(tameful.find_loaded(id) ~= nil))
			log("SCENARIO_DONE"); core.request_shutdown("done")
		end)
	end)
end)
