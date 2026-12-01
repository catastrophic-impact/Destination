-- client side probe: join the channel, send a 6000 character message (a 64x64 skin as base64 is about that long)
local ch
core.register_on_modchannel_signal(function(channel_name, signal)
	if channel_name ~= "skin_probe" then return end
	core.log("action", "[SKINCH_PROBE] client signal " .. tostring(signal))
	if signal == 0 or signal == nil then end
end)
core.after(3, function()
	ch = core.mod_channel_join("skin_probe")
	core.after(2, function()
		if ch and ch:is_writeable() then
			ch:send_all("HELLOSKIN:" .. string.rep("A", 6000))
			core.log("action", "[SKINCH_PROBE] client sent")
		else
			core.log("action", "[SKINCH_PROBE] client channel not writable")
		end
	end)
end)
