-- One picture: all 54 medieval weapons (rows = types, columns = sets), drawn as inventory images.
local function log(s) core.log("action", "[MWSHEET] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local types = { "saber", "rapier", "dagger", "spear", "pike", "battle_axe", "mace", "halberd", "great_sword" }
		local sets = { "stone", "copper", "gold", "iron", "diamond", "netherite" }
		local t = { "formspec_version[6]size[10,10.4]no_prepend[]bgcolor[#202020;true]" }
		for r, ty in ipairs(types) do
			t[#t + 1] = string.format("label[0.2,%.2f;%s]", 0.5 + (r - 1) * 1.1 + 0.4, ty)
			for c, st in ipairs(sets) do
				t[#t + 1] = string.format("item_image[%.2f,%.2f;1,1;medieval_weapons:mw_%s_%s]", 2.2 + (c - 1) * 1.3, 0.5 + (r - 1) * 1.1, ty, st)
			end
		end
		core.show_formspec("tester", "mw:sheet", table.concat(t))
		core.after(3, function() log("SHOT_READY mw_sheet"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
