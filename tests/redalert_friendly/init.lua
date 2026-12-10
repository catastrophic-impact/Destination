local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local p = vector.offset(vector.round(player:get_pos()), 0, 0, 4)
		core.set_node(p, { name = "mcl_minecarts:rail" })
		conflictresolution.set("pvp", true) -- Conflict Resolution: PvP is off by default
		local obj = core.add_entity(p, "mcl_minecarts:redalert_bot_minecart")
		core.after(1, function()
			local e = obj:get_luaentity()
			local spec = redalert.carts[e.name]
			local function arm() local o = obj:get_bone_override("arm_left"); return o and o.rotation and math.deg(o.rotation.vec.x) or 0 end
			e._redalert_opts = { owner = "somebody", targets = { ["player:tester"] = true } }
			redalert.cart_give_battery(e, "iron")
			check("a working or loot bot of another is open", spec.may(e, player) == true)
			redalert.cart_give_tool(e, "tool", "mcl_bows:bow")
			check("an armed bot of another is closed", spec.may(e, player) == false)
			core.after(2, function()
				check("not friendly: it aims at the listed player", e._ra_target == player, "pvp " .. tostring(core.settings:get_bool("enable_pvp", true)))
				check("the arm is up while it aims", math.abs(arm() + 90) < 1, ("%.0f"):format(arm()))
				e._redalert_opts.friendly = true
				check("friendly: others may use it", spec.may(e, player) == true)
				core.after(2, function()
					check("friendly: it leaves the listed player alone", e._ra_target == nil)
					check("the arm is down again", math.abs(arm()) < 1, ("%.0f"):format(arm()))
					redalert.cart_give_tool(e, "tool", "mcl_tools:axe_iron")
					e._redalert_opts.friendly = false
					check("unticked working bot is closed to others", spec.may(e, player) == false)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
