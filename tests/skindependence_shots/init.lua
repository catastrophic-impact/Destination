local function log(s) core.log("action", "[SDSHOT] " .. s) end
core.register_entity("skindependence_shots:dummy", { initial_properties = { visual = "mesh", physical = false, pointable = false, static_save = false }, })
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	local t = 0
	local function wait()
		t = t + 1
		local c = skindependence.custom.tester
		local d = c and skindependence.delivered[c.file]
		local q, fl = skindependence.state()
		if not (d and d.tester and q == 0 and fl == 0) and t < 60 then return core.after(1, wait) end
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local p = player:get_properties()
		local base = vector.round(player:get_pos())
		core.load_area(vector.offset(base, -6, -4, -2), vector.offset(base, 6, 8, 12))
		player:set_physics_override({ gravity = 0 })
		player:set_pos(vector.new(base.x, base.y + 1, base.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(0)
		local tex = skindependence.texture_of(c.file)
		local mesh = p.mesh
		log("DIAG mesh " .. tostring(mesh) .. " texture " .. tex .. " delivered " .. tostring(d and d.tester))
		local function dummy(x, texture)
			local o = core.add_entity(vector.new(base.x + x, base.y + 0.5, base.z + 3), "skindependence_shots:dummy")
			o:set_properties({ mesh = mesh, textures = { texture, "blank.png", "blank.png" }, visual_size = p.visual_size, collisionbox = p.collisionbox })
			o:set_yaw(math.pi)
		end
		dummy(-1.2, tex)                                  -- the delivered skin
		dummy(1.2, "character.png")              -- the default skin for comparison
		core.after(3, function() log("SHOT_READY skin_on_model"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end
	core.after(6, wait)
end)
