-- Shots: the new player model with a synthetic 64x64 skin: every region its own colour, outer layers as checkerboards (so the base shows through).
-- Dummy 1 = wide model, 2 = an old 64x32 skin through skindependence.clean (left limbs = right ones mirrored), 3 = slim model.
local function log(s) core.log("action", "[SKINLAYERS] " .. s) end
core.register_entity("skin_layers_shots:dummy", { initial_properties = { visual = "mesh", physical = false, pointable = false, static_save = false }, })

local function new(w, h) local t = {} for i = 1, w * h do t[i] = "\0\0\0\0" end return t end
local function rect(img, w, x0, y0, rw, rh, r, g, b, checker)
	for y = y0, y0 + rh - 1 do for x = x0, x0 + rw - 1 do
		if not checker or (x + y) % 2 == 0 then img[y * w + x + 1] = string.char(r, g, b, 255) end
	end end
end
local function limb(img, w, ox, oy, r, g, b, checker)
	rect(img, w, ox + 4, oy, 8, 4, r, g, b, checker)              -- top + bottom
	rect(img, w, ox, oy + 4, 16, 12, r, g, b, checker)            -- the four sides
end
local function skin64()
	local w, img = 64, new(64, 64)
	rect(img, w, 0, 0, 32, 16, 230, 190, 150)                      -- head
	rect(img, w, 20, 16, 16, 16, 40, 80, 220); rect(img, w, 16, 20, 24, 12, 40, 80, 220)   -- body
	limb(img, w, 40, 16, 40, 200, 60)                              -- right arm green
	limb(img, w, 0, 16, 150, 60, 200)                              -- right leg purple
	limb(img, w, 32, 48, 220, 40, 40)                              -- left arm red
	limb(img, w, 16, 48, 230, 220, 40)                             -- left leg yellow
	rect(img, w, 20, 32, 16, 16, 0, 220, 220, true); rect(img, w, 16, 36, 24, 12, 0, 220, 220, true)   -- jacket cyan
	limb(img, w, 40, 32, 255, 140, 0, true)                        -- right sleeve orange
	limb(img, w, 48, 48, 255, 120, 200, true)                      -- left sleeve pink
	limb(img, w, 0, 32, 255, 255, 255, true)                       -- right pants white
	limb(img, w, 0, 48, 30, 30, 30, true)                          -- left pants black
	return core.encode_png(64, 64, table.concat(img))
end
local function skin32()
	local w, img = 64, new(64, 32)
	rect(img, w, 0, 0, 32, 16, 230, 190, 150)
	rect(img, w, 20, 16, 16, 16, 40, 80, 220); rect(img, w, 16, 20, 24, 12, 40, 80, 220)
	limb(img, w, 40, 16, 40, 200, 60)
	limb(img, w, 0, 16, 150, 60, 200)
	-- a mark on the right arm front and leg front to see the mirroring on the left ones
	rect(img, w, 44, 20, 2, 4, 255, 255, 255); rect(img, w, 4, 20, 2, 4, 255, 255, 255)
	return core.encode_png(64, 32, table.concat(img))
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(6, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local base = vector.round(player:get_pos())
		core.load_area(vector.offset(base, -6, -4, -2), vector.offset(base, 6, 8, 12))
		player:set_physics_override({ gravity = 0 })
		player:set_pos(vector.new(base.x, base.y + 1, base.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(0)
		local full = skindependence.clean(skin64(), "skin")
		local old = skindependence.clean(skin32(), "skin")
		log("DIAG full " .. tostring(full and #full) .. " legacy " .. tostring(old and #old))
		local pending = 2
		local function go()
			pending = pending - 1
			if pending > 0 then return end
			local function dummy(x, model, file)
				local o = core.add_entity(vector.new(base.x + x, base.y + 0.5, base.z + 3), "skin_layers_shots:dummy")
				o:set_properties({ mesh = model, textures = { file, "blank.png", "blank.png" }, visual_size = { x = 1, y = 1 }, collisionbox = { -0.3, 0, -0.3, 0.3, 1.7, 0.3 } })
				o:set_yaw(math.pi)
			end
			dummy(-2.2, "skindependence_character.b3d", "sl_full.png")
			dummy(0, "skindependence_character.b3d", "sl_old.png")
			dummy(2.2, "skindependence_character_slim.b3d", "sl_full.png")
			core.after(3, function() log("SHOT_READY layers"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end
		core.dynamic_add_media({ filename = "sl_full.png", filedata = full, ephemeral = true, client_cache = false }, go)
		core.dynamic_add_media({ filename = "sl_old.png", filedata = old, ephemeral = true, client_cache = false }, go)
	end)
end)
