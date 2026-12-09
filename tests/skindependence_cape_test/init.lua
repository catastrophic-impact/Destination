local function log(s) core.log("action", "[CAPE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. tostring(extra) .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local n = "tester"
		local function model() return mcl_player.players[player].model end
		local function tex3() return player:get_properties().textures[3] end
		local function rot() local ov = player:get_bone_override("Cape"); return math.deg(ov.rotation.vec.x) end
		check("starts on the game's own model, no cape", model():find("mcl_armor_character", 1, true) and tex3() == "blank.png", model() .. " " .. tostring(tex3()))
		skindependence.capes.tester = { ready = true, file = "cape_swing_test.png" }
		skindependence._apply_cape(n)
		check("cape on: third texture is the cape", tex3() == "cape_swing_test.png", tex3())
		check("cape on, game skin: model swapped to the cape copy", model():find("skindependence_game", 1, true) ~= nil, model())
		core.after(1, function()
			check("standing still: cape hangs flush (angle 0)", math.abs(rot()) < 0.5, rot())
			player:set_physics_override({ gravity = 0 })
			local base = player:get_pos()
			local t = 0
			local function run()
				t = t + 1
				player:add_velocity(vector.new(0, 0, 8))
				if t < 6 then return core.after(0.1, run) end
				core.after(0.3, function()
					local a = rot()
					check("moving: the cape streams out behind (negative angle)", a < -8, a)
					check("angle stays within the limit", a >= -55, a)
					-- a custom skin keeps the cape (wide model has the cape bone too)
					skindependence.custom.tester = { ready = true, file = "character.png", model = "wide" }
					mcl_skins.update_player_skin(player)
					check("custom skin + cape: our wide model, cape kept", model() == "skindependence_character.b3d" and tex3() == "cape_swing_test.png", model() .. " " .. tostring(tex3()))
					skindependence.custom.tester = nil
					mcl_skins.update_player_skin(player)
					check("skin removed, cape stays: back on the cape copy of the game model", model():find("skindependence_game", 1, true) ~= nil and tex3() == "cape_swing_test.png", model())
					skindependence._remove_cape(n)
					check("cape removed: blank texture and the game's own model again", tex3() == "blank.png" and model():find("mcl_armor_character", 1, true) ~= nil, model() .. " " .. tostring(tex3()))
					log("SCENARIO_DONE"); core.request_shutdown("done")
				end)
			end
			run()
		end)
	end)
end)
