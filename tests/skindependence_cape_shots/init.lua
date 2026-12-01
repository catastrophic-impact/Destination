local function log(s) core.log("action", "[CAPESHOT] " .. s) end
core.register_entity("skindependence_cape_shots:dummy", { initial_properties = { visual = "mesh", physical = false, pointable = false, static_save = false } })
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(8, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local p = player:get_properties()
		local base = vector.round(player:get_pos())
		core.load_area(vector.offset(base, -6, -4, -2), vector.offset(base, 6, 8, 12))
		player:set_physics_override({ gravity = 0 })
		player:set_pos(vector.new(base.x, base.y + 1, base.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(0)
		-- the tester's own cape: wait until the cape of the tester is in (the client sends it at join from its storage), else the file names below fail
		local ch = core.mod_channel_join("skindependence")
		ch:send_all("T:tester:tab:capes"); ch:send_all("T:tester:sel:2"); ch:send_all("T:tester:apply"); ch:send_all("T:tester:close")
		local t = 0
		local function wait()
			t = t + 1
			local c = skindependence.capes.tester
			local d = c and skindependence.delivered[c.file]
			if not (d and d.tester) and t < 30 then return core.after(1, wait) end
			-- three stand-in models 3 nodes ahead, seen from BEHIND (they face away from the camera), each with a cape attached differently
			local variants = {
				{ x = -2, bone = "Body_Control", pos = { x = 0, y = 6.2, z = -2.6 } },   -- the mod's current guess
				{ x = 0, bone = "", pos = { x = 0, y = 9, z = -3 } },                       -- no bone: relative to the object origin (the feet)
				{ x = 2, bone = "Body", pos = { x = 0, y = 0, z = -3 } },                  -- the Body bone, no offset up
			}
			for _, v in ipairs(variants) do
				local pos = vector.new(base.x + v.x, base.y + 0.5, base.z + 3)
				local dummy = core.add_entity(pos, "skindependence_cape_shots:dummy")
				dummy:set_properties({ mesh = p.mesh, textures = { "character.png", "blank.png", "blank.png" }, visual_size = p.visual_size, collisionbox = p.collisionbox })
				dummy:set_yaw(0)
				dummy:set_animation({ x = 0, y = 79 }, 30, 0)
				local cape = core.add_entity(pos, "skindependence:cape")
				cape:set_properties({ textures = { c.file } })
				cape:set_attach(dummy, v.bone, v.pos, { x = 0, y = 0, z = 0 })
				log("DIAG variant x=" .. v.x .. " bone '" .. v.bone .. "' visual_size " .. core.serialize(p.visual_size))
			end
			core.after(3, function() log("SHOT_READY cape_back"); core.after(9, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end
		core.after(3, wait)
	end)
end)
