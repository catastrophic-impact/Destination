local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		local inv = mcl_util.get_inventory(player)
		inv:set_stack("armor", 2, ItemStack("redalert:scuba_iron")); mcl_armor.update(player)
		local function front()
			local props = player:get_properties()
			local tex = {}
			for i, t in ipairs(props.textures) do tex[i] = core.formspec_escape(t) end
			core.show_formspec("tester", "redalert_scuba_shots:m", "formspec_version[4]size[8,8]"
				.. "model[0.5,0.5;3.5,7;a;" .. props.mesh .. ";" .. table.concat(tex, ",") .. ";0,180;false;false;0,0]"
				.. "model[4,0.5;3.5,7;b;" .. props.mesh .. ";" .. table.concat(tex, ",") .. ";0,215;false;false;0,0]")
		end
		core.after(1, front)
		core.after(3, function()
			log("SHOT_READY redalert_scuba_worn")
			core.after(12, function()
				local f = { "formspec_version[4]size[11,3]" }
				for i, t in ipairs({ "copper", "iron", "gold", "diamond", "netherite" }) do
					f[#f + 1] = ("item_image[%f,0.5;2,2;redalert:scuba_%s]"):format((i - 1) * 2.1 + 0.3, t)
				end
				core.show_formspec("tester", "redalert_scuba_shots:i", table.concat(f))
				core.after(2, function()
					log("SHOT_READY redalert_scuba_icons")
					core.after(12, function() log("SHOTS_DONE") end)
				end)
			end)
		end)
	end)
end)
