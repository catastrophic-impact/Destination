local function log(s) core.log("action", "[ID_TAGS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
				local pp = vector.round(player:get_pos())
		player:set_look_horizontal(0); player:set_look_vertical(0)
		tameful.cfg.set("show_health", true)
		local a = core.add_entity(vector.offset(pp, -1.2, 1, 4), "mobs_mc:cow")
		local b = core.add_entity(vector.offset(pp, 1.2, 1, 4), "mobs_mc:cow")
		core.after(1, function()
			for _, o in ipairs({ a, b }) do o:get_luaentity().ai_functions = {} end
			local pet = a:get_luaentity()
			tameful.adopt(pet, "tester"); pet.order = "stay"
			local rec = tameful.find_record(pet._tameful_id); rec.name = "Bessie"
			tameful.refresh_tag(pet)
			b:get_luaentity().nametag = "Wild"; b:get_luaentity():update_tag()
			identifiable.tag_set("tag_color", "gold"); identifiable.tag_set("tag_bg", "blue"); identifiable.tag_set("hp_color", "green")
			core.after(3, function() core.chatcommands["idtags"].func("tester", ""); log("SHOT_READY tags"); core.after(5, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end)
	end)
end)
