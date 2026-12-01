local function log(s) core.log("action", "[SKINCH_PROBE] " .. s) end
local ch = core.mod_channel_join("skin_probe")
log("DIAG server joined channel, is_writable=" .. tostring(ch:is_writeable()))
local got = 0
core.register_on_modchannel_message(function(channel, sender, message)
	if channel ~= "skin_probe" then return end
	got = got + 1
	log("DIAG message from " .. tostring(sender) .. " length " .. #message .. " head=" .. message:sub(1, 12))
	log("PASS a client mod message reached the server (" .. #message .. " chars)")
end)
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(20, function()
		if got == 0 then log("FAIL no message arrived within 20 s") end
		log("SCENARIO_DONE"); core.request_shutdown()
	end)
end)
