local function log(s) core.log("action", "[SDUISHOT] " .. s) end
local ch = core.mod_channel_join("skindependence")
local function cmd(c) ch:send_all("T:tester:" .. c) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		cmd("reset"); cmd("tab:skins"); cmd("sel:3"); cmd("apply")
		core.after(3, function() log("SHOT_READY ui_skins")
			core.after(9, function()
				cmd("tab:capes"); cmd("sel:2"); cmd("apply")
				core.after(3, function() log("SHOT_READY ui_capes")
					core.after(9, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
				end)
			end)
		end)
	end)
end)
