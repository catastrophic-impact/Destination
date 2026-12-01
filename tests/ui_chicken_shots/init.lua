-- A real chicken beside two model[] previews: our preview mesh (left) and Mineclonia's own mesh file (right, head folded).
local function log(s) core.log("action", "[CHK_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(14, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		local base = vector.round(player:get_pos())
		player:set_look_horizontal(0); player:set_look_vertical(0)
		local obj = core.add_entity(vector.offset(base, 0, 1, 3), "mobs_mc:chicken")
		local e = obj:get_luaentity(); e.ai_functions = {}; e.walk_velocity = 0; e.run_velocity = 0
		obj:set_yaw(math.pi / 2) -- side view
		local t = { "formspec_version[6]size[6,5]position[0.25,0.5]no_prepend[]bgcolor[#202020;true]" }
		for i, m in ipairs({ "tameful_preview_chicken", "mobs_mc_chicken" }) do
			t[#t + 1] = string.format("box[%.2f,0.2;2.7,3.8;#00000060]model[%.2f,0.2;2.7,3.8;m%d;%s.b3d;mobs_mc_chicken.png;-8,90;false;true;1,1;0]label[%.2f,4.4;%s]", (i - 1) * 2.9 + 0.1, (i - 1) * 2.9 + 0.1, i, m, (i - 1) * 2.9 + 1, m)
		end
		core.after(2, function() obj:set_yaw(math.pi / 2) end)
		core.show_formspec("tester", "chk:sheet", table.concat(t))
		core.after(5, function() obj:set_yaw(math.pi / 2); log("SHOT_READY chicken_cmp"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
