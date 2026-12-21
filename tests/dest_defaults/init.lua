core.register_on_joinplayer(function(player)
	core.log("action", "[DEFAULTS_TEST] mouse_sensitivity=" .. tostring(core.settings:get("mouse_sensitivity")) .. " doubletap_jump=" .. tostring(core.settings:get("doubletap_jump")) .. " time_speed=" .. tostring(core.settings:get("time_speed")))
	core.after(3, function() core.log("action", "[DEFAULTS_TEST] SCENARIO_DONE"); core.request_shutdown() end)
end)
