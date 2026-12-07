-- lt test dungeoneer_creativekeys --no-restart : the creative menu lists a key for every tier and dungeon type, each opens its own type, and the one-key rule holds.
local function R(ok, what) core.log("action", "[DG_CK] " .. (ok and "PASS " or "FAIL ") .. what) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(6, function()
		local inv = core.get_inventory({ type = "detached", name = "creative_tester" })
		local list = inv and inv:get_list("main") or {}
		local have = {}
		for _, st in ipairs(list) do have[st:get_name()] = true end
		local missing = {}
		for tier = 1, 6 do
			if not have["dungeoneer:key_" .. tier] then missing[#missing + 1] = "key_" .. tier end
			for _, t in ipairs(dungeoneer.type_order) do
				if t ~= "castle" then
					local n = "dungeoneer:key_" .. tier .. "_" .. t
					if not have[n] then missing[#missing + 1] = n end
					local st = ItemStack(n)
					if dungeoneer.key_type(st) ~= t then R(false, n .. " opens " .. dungeoneer.key_type(st)) end
				end
			end
		end
		R(#missing == 0, "creative menu lists all 54 keys (missing " .. #missing .. ": " .. table.concat(missing, ",", 1, math.min(#missing, 6)) .. ") of " .. #list .. " items")
		R(dungeoneer.key_type(ItemStack("dungeoneer:key_2")) == "castle", "the plain key is still castle")
		R(dungeoneer.key_type(dungeoneer.make_key(3, "ice")) == "ice", "a key with meta keeps its type")
		local pinv = player:get_inventory(); pinv:set_list("main", {})
		R(not dungeoneer.carries_key(player), "no key carried")
		pinv:add_item("main", ItemStack("dungeoneer:key_4_sand"))
		R(dungeoneer.carries_key(player), "a menu key counts as the one key a player carries")
		core.log("action", "[DG_CK] DONE"); core.request_shutdown("done")
	end)
end)
