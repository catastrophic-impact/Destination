local function log(s) core.log("action", "[SD2_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local started = false
local function run()
	if started then return end
	started = true
	log("DIAG both players are in")
	-- each client picks a different skin in its own screen (test hooks); the clients share one engine folder, so start from a clean choice
	local ch = core.mod_channel_join("skindependence")
	-- (a client joins the channel about 2 s after it connects: wait until both have)
	core.after(5, function() ch:send_all("T:obs:memory") end)   -- two clients on one folder would share one storage database
	core.after(6, function() ch:send_all("T:tester:reset"); ch:send_all("T:obs:reset") end)
	core.after(8, function()
		ch:send_all("T:tester:tab:skins"); ch:send_all("T:tester:sel:3"); ch:send_all("T:tester:apply")   -- Red Checker
		ch:send_all("T:obs:tab:skins"); ch:send_all("T:obs:sel:1"); ch:send_all("T:obs:apply")             -- Blue Slim
	end)
	local t = 0
	local function poll()
		t = t + 1
		local C = skindependence.custom
		local ready = C.tester and C.obs
		local f1, f2 = C.tester and C.tester.file, C.obs and C.obs.file
		local d = skindependence.delivered
		local all = ready and f1 ~= f2 and d[f1] and d[f2] and d[f1].tester and d[f1].obs and d[f2].tester and d[f2].obs
		local q, fl = skindependence.state()
		if (all and q == 0 and fl == 0) or t >= 60 then
			check("both skins were received by the server", ready ~= nil)
			check("the two skins are different files", f1 ~= nil and f2 ~= nil and f1 ~= f2, tostring(f1) .. " / " .. tostring(f2))
			check("each skin was delivered to BOTH players", all ~= nil and all ~= false)
			check("nothing is left in the queue or in flight", q == 0 and fl == 0, q .. "/" .. fl)
			for _, n in ipairs({ "tester", "obs" }) do
				local p = core.get_player_by_name(n)
				local tex = p and p:get_properties().textures[1]
				check(n .. " has its own skin as the texture", C[n] and tex == skindependence.texture_of(C[n].file), tostring(tex))
			end
			log("DIAG files " .. tostring(f1) .. " " .. tostring(f2))
			-- one leaves: nothing of him is kept on the server, the other keeps his skin
			core.kick_player("obs", "test finished")
			core.after(3, function()
				check("after obs leaves nothing of him is kept", C.obs == nil and C.tester ~= nil)
				check("obs rejoining is not needed here: the queue is empty", select(1, skindependence.state()) == 0)
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
			return
		end
		core.after(1, poll)
	end
	poll()
end
core.register_on_joinplayer(function(player)
	core.after(2, function()
		if core.get_player_by_name("tester") and core.get_player_by_name("obs") then run() end
	end)
end)
