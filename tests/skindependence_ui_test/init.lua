local function log(s) core.log("action", "[SDUI_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ch = core.mod_channel_join("skindependence")
local info
core.register_on_modchannel_message(function(channel, sender, message)
	if channel == "skindependence" and sender == "tester" and message:find("^T:tester:info:") then info = message:match("^T:tester:info:(.*)$") end
end)
local function cmd(c) ch:send_all("T:tester:" .. c) end
local function step(list, i)
	local s = list[i]
	if not s then return end
	core.after(s[1], function() s[2](); step(list, i + 1) end)
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	local C, K = skindependence.custom, skindependence.capes
	local function model() return player:get_properties().mesh end
	step({
		{ 8, function() cmd("reset") end },
		{ 1, function() cmd("info") end },
		{ 2, function()
			check("the client reads the launcher's data: 3 skins, 2 capes, nothing chosen yet", info == "3,2,,", tostring(info))
			cmd("tab:skins"); cmd("sel:1") end },
		{ 1, function() cmd("apply") end },
		{ 3, function()
			check("Apply sends skin 1 (Blue Slim): slim arms from the launcher's guess", C.tester and C.tester.model == "slim", C.tester and C.tester.model or "no skin")
			check("the slim model is on the player", model() == "skindependence_character_slim.b3d", tostring(model()))
			cmd("arms") end },
		{ 1, function() cmd("apply") end },
		{ 3, function()
			check("Arms: Wide then Apply switches the arms", C.tester and C.tester.model == "wide" and model() == "skindependence_character.b3d", tostring(C.tester and C.tester.model) .. " " .. tostring(model()))
			cmd("sel:3"); cmd("apply") end },
		{ 3, function()
			local tex = player:get_properties().textures[1]
			check("Red Checker applied: a different file, shown as the texture", C.tester and tex == skindependence.texture_of(C.tester.file), tostring(tex))
			cmd("tab:capes"); cmd("sel:2"); cmd("apply") end },
		{ 4, function()
			check("a cape (Purple) was received and shown", K.tester and K.tester.ready and K.tester.obj and K.tester.obj:is_valid(), K.tester and "no entity" or "no cape")
			check("the cape entity is attached to the player", K.tester and K.tester.obj and K.tester.obj:get_attach() ~= nil)
			cmd("info") end },
		{ 2, function()
			local sel_skin, sel_cape = (info or ""):match("^%d+,%d+,([^,]*),([^,]*)$")
			check("the choice is remembered in the client's storage", sel_skin == "Red Checker" and sel_cape == "Purple", tostring(info))
			cmd("game") end },
		{ 3, function()
			check("Game Skin switches back to Mineclonia's own skin", C.tester == nil and model() == "mcl_armor_character.b3d" and not player:get_properties().textures[1]:find("sd_", 1, true), tostring(player:get_properties().textures[1]))
			-- opening Mineclonia's creator clears a custom skin as well
			check("the cape is separate from the skin: still there", K.tester ~= nil)
			cmd("tab:skins"); cmd("sel:2"); cmd("apply") end },
		{ 3, function()
			check("Green HD (reduced to 64x64 by the launcher) is worn", C.tester ~= nil, tostring(C.tester))
			cmd("edit") end },
		{ 3, function()
			check("Edit Game Skin (like /skin) switches to the game skin, so edits are visible", C.tester == nil and not player:get_properties().textures[1]:find("sd_", 1, true))
			log("SCENARIO_DONE"); core.request_shutdown()
		end },
	}, 1)
end)
