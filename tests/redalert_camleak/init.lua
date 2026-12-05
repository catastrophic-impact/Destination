local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local SIZE, RATE, FRAMES = 256, 0.2, 600
local CONTROL = core.settings:get_bool("camleak_control")
core.register_entity("redalert_camleak:screen", { initial_properties = { visual = "upright_sprite", visual_size = { x = 3, y = 3 }, textures = { "blank.png", "blank.png" }, physical = false, static_save = false } })
local function frame(n)
	local rows = {}
	local base = string.char(40 + n % 3 * 60, 90, 140, 255)
	local mark = string.char(n % 256, math.floor(n / 256) % 256, 255, 255)
	for y = 0, SIZE - 1 do rows[#rows + 1] = (y % 32 < 4) and mark:rep(SIZE) or base:rep(SIZE) end
	return "[png:" .. core.encode_base64(core.encode_png(SIZE, SIZE, table.concat(rows), 6))
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		for x = -2, 2 do for z = -1, 5 do core.set_node(vector.offset(base, x, -1, z), { name = "mcl_core:stone" }) end end
		player:set_pos(base); player:set_look_horizontal(0); player:set_look_vertical(0)
		local screen = core.add_entity(vector.offset(base, 0, 1.5, 4), "redalert_camleak:screen")
		core.after(8, function()
			local n = 0
			local function tick()
				n = n + 1
				local t = frame(CONTROL and 1 or n); screen:set_properties({ textures = { t, t } })
				if n == 1 or n % 100 == 0 then log("NOTE frame " .. n .. " at " .. os.time() .. " string bytes " .. #t) end
				if n < FRAMES then core.after(RATE, tick) else core.after(8, function() log("SCENARIO_DONE"); core.request_shutdown() end) end
			end
			tick()
		end)
	end)
end)
