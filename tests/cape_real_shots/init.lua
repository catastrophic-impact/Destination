-- The tester puts a cape on (game skin), stands, then on the command file runs forward. Driven from outside: lt scene, lt ptr key F7, lt snap.
local function log(s) core.log("action", "[CAPEREAL] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local base = vector.round(player:get_pos())
		core.load_area(vector.offset(base, -20, -4, -20), vector.offset(base, 20, 8, 60))
		player:set_pos(vector.new(base.x, base.y + 1, base.z)); player:set_look_horizontal(0); player:set_look_vertical(0)
		skindependence.capes.tester = { ready = true, file = "cape_swing_test.png" }
		skindependence._apply_cape("tester")
		log("CAPE_ON model " .. mcl_player.players[player].model); log("SHOT_READY cape_on")
		-- phase 1 (until PHASE2): standing. phase 2: running forward at sprint speed
		core.after(25, function()
			log("PHASE2 running")
			local t = 0
			local function run() t = t + 1; player:add_velocity(vector.new(0, 0, 3)); if t < 400 then core.after(0.1, run) end end
			run()
		end)
	end)
end)
