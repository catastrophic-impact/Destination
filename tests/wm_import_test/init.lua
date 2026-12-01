local function log(s) core.log("action", "[WMIMPORT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_mods_loaded(function()
	core.after(2, function()
		wavematrix.scan()
		local have = {}
		for _, g in ipairs(wavematrix.groups) do have[g] = true end
		check("the Minecraft groups appear in Wave Matrix", have["Minecraft - Menu"] and have["Minecraft - Nether"], table.concat(wavematrix.groups, " | "))
		local n, ok, bad = 0, 0, {}
		for _, s in ipairs(wavematrix.songs) do
			if s.group:find("^Minecraft") then
				n = n + 1
				local len = wavematrix.ogg_seconds(s.path) -- the real Ogg reader (length() falls back to 180 s)
				if type(len) == "number" and len > 10 and len < 1200 then ok = ok + 1 else bad[#bad + 1] = s.name .. "=" .. tostring(len) end
			end
		end
		log("DIAG imported songs " .. n .. ", with a plausible length " .. ok)
		check("there are imported songs", n >= 6, tostring(n))
		check("every imported song has a plausible length (10 s - 20 min)", ok == n, table.concat(bad, "; "))
		log("SCENARIO_DONE"); core.request_shutdown()
	end)
end)
