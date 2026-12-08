local function log(s) core.log("action", "[ZOOM_PROBE] " .. s) end
local function state(p, label)
	local fov, mult = p:get_fov()
	local zf = p:get_properties().zoom_fov
	local ok = (zf or 0) >= 0.001 and (fov or 0) <= 0
	log(("%-34s fov=%s mult=%s zoom_fov=%s -> Z %s"):format(label, tostring(fov), tostring(mult), tostring(zf), ok and "WORKS" or "DISABLED"))
	return ok
end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(10, function()
		state(p, "after join")
		playerphysics.add_physics_factor(p, "fov", "sprint", 1.1); state(p, "sprint on (expected disabled)")
		playerphysics.remove_physics_factor(p, "fov", "sprint"); state(p, "sprint off")
		for i = 1, 5 do
			playerphysics.add_physics_factor(p, "fov", "sprint", 1.1)
			playerphysics.add_physics_factor(p, "fov", "speed", 1.2)
			playerphysics.remove_physics_factor(p, "fov", "sprint")
			playerphysics.remove_physics_factor(p, "fov", "speed")
		end
		state(p, "5x sprint+speed on/off")
		-- the other order, and a removal of a factor that is not there
		playerphysics.add_physics_factor(p, "fov", "a", 1.1); playerphysics.add_physics_factor(p, "fov", "b", 1.2)
		playerphysics.remove_physics_factor(p, "fov", "b"); playerphysics.remove_physics_factor(p, "fov", "a"); playerphysics.remove_physics_factor(p, "fov", "a")
		state(p, "two factors, removed, extra remove")
		playerphysics.set_absolute_fov(p, 90); state(p, "absolute fov 90 (expected disabled)")
		playerphysics.set_absolute_fov(p, 0); state(p, "absolute fov 0")
		log("meta physics = " .. p:get_meta():get_string("playerphysics:physics"))
		log("SCENARIO_DONE"); core.after(0.5, core.request_shutdown)
	end)
end)
