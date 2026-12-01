local function log(s) core.log("action", "[LURE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		local b = vector.round(player:get_pos())
		core.load_area(vector.offset(b, -15, -10, -15), vector.offset(b, 15, 20, 15))
		local P = player:get_pos()
		local cases = {
			{ "mobs_mc:cow", "mcl_farming:wheat_item", true, "control: cow + wheat (Mineclonia's own food)" },
			{ "mobs_mc:cow", "mcl_farming:potato_item", true, "cow + potato (new food)" },
			{ "mobs_mc:cow", "mcl_mobitems:beef", false, "cow + beef (not a cow food)" },
			{ "mobs_mc:parrot", "mcl_farming:potato_item", false, "parrot + potato (not a parrot food)" },
			{ "mobs_mc:pig", "mcl_core:apple", true, "pig + apple (new food)" },
		}
		local i = 0
		local function nxt()
			i = i + 1
			local c = cases[i]
			if not c then log("SCENARIO_DONE"); core.request_shutdown(); return end
			local o = core.add_entity(vector.offset(P, 4, 0.5, 0), c[1])
			local ent = o and o:get_luaentity()
			player:set_wielded_item(ItemStack(c[2] .. " 2"))
			local seen
			local t = 0
			local function poll()
				t = t + 1
				if ent and ent.following == player then seen = true end
				if seen or t >= 8 then
					check(c[4] .. (c[3] and " is followed" or " is ignored"), (seen == true) == c[3], "following=" .. tostring(seen == true) .. " after " .. t .. " s, follow_distance=" .. tostring(ent and ent.follow_distance))
					if o:is_valid() then o:remove() end
					return nxt()
				end
				core.after(1, poll)
			end
			poll()
		end
		nxt()
	end)
end)
