-- Pet-window previews vs the live animals: the formspec row (top) uses tameful.model_element (the real code path), the live mobs stand below in the same order.
-- Edit `kinds` (6 per run).
local function log(s) core.log("action", "[PREVIEW_SHEET] " .. s) end
local kinds = { "mobs_mc:strider", "mobs_mc:baby_strider", "mobs_mc:bat", "mobs_mc:killer_bunny", "bees:bee", "mobs_mc:dog" }
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(14, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		player:set_look_horizontal(0); player:set_look_vertical(0)
		local base = vector.round(player:get_pos())
		local objs = {}
		local t = { "formspec_version[6]size[16,5.6]position[0.5,0.22]no_prepend[]bgcolor[#202020;true]" }
		for i, k in ipairs(kinds) do
			local x = (i - 1) * 2.6 + 0.2
			local rec = { kind = k }
			local el = tameful.model_element(rec, x, 0.3, 2.4, 3.8)
			t[#t + 1] = el ~= "" and el or string.format("label[%.2f,2;no preview]", x)
			t[#t + 1] = string.format("label[%.2f,4.4;%s]", x, (k:gsub("mobs_mc:", "")))
			local o = core.add_entity(vector.offset(base, (i - 3.5) * 1.8, 1, 9), k)
			if o then
				local e = o:get_luaentity(); if e then e.ai_functions = {}; e.walk_velocity = 0; e.run_velocity = 0 end
				o:set_yaw(math.pi / 2); objs[#objs + 1] = o
			else log("could not spawn " .. k) end
		end
		core.show_formspec("tester", "pv:sheet", table.concat(t))
		core.after(2, function() for _, o in ipairs(objs) do if o:is_valid() then o:set_yaw(math.pi / 2) end end end)
		core.after(6, function() log("SHOT_READY preview_sheet"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
