-- Five bees in front of the player for 20 s; count "mesh has no predefined animations" in the client log afterwards (tools/lt log client).
local function log(s) core.log("action", "[BEESPAM_TEST] " .. s) end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local q = p:get_pos()
		local bees = {}
		for i = 1, 5 do bees[i] = core.add_entity(vector.offset(q, i - 3, 2, 4), "bees:bee") end
		core.after(20, function()
			local alive = 0
			for _, o in ipairs(bees) do if o:get_pos() then alive = alive + 1 end end
			log((alive == 5 and "PASS " or "FAIL ") .. "five bees lived through it (" .. alive .. ")")
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
	end)
end)
