-- The flashlight on the body: a side-on stand-in of the player model (facing screen-right) holding what others see; the lens must point ahead.
-- First-person view: look at the real item with lt shots after changing wield_image.
local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_entity("redalert_wield_shots:dummy", { initial_properties = { visual = "mesh", static_save = false } })
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		player:set_look_horizontal(0); player:set_look_vertical(0.15)
		local here = player:get_pos()
		local pr = player:get_properties()
		for i, item in ipairs({ core.registered_items["redalert:flashlight_gold"]._mcl_wieldview_item }) do
			local d = core.add_entity(vector.offset(here, i == 1 and -1.2 or 1.2, 0, 3), "redalert_wield_shots:dummy")
			d:set_properties({ mesh = pr.mesh, textures = pr.textures, visual_size = pr.visual_size })
			d:set_yaw(-math.pi / 2) -- facing +x (screen right): the right hand is on the camera side
			local w = core.add_entity(here, "mcl_wieldview:wieldview")
			w:set_attach(d, "Wield_Item")
			w:set_properties({ wield_item = item, is_visible = true })
		end
		core.after(3, function() log("SHOT_READY wield_side"); core.after(11, function() log("SHOTS_DONE") end) end)
	end)
end)
