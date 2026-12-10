local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local TOOLS = { "mcl_tools:axe_iron", "mcl_farming:hoe_iron", "mcl_tools:pick_iron" } -- screen right to left
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		local bots = {}
		for i, tool in ipairs(TOOLS) do
			local p = vector.offset(base, (2 - i) * 1.9, 0, 4)
			core.set_node(p, { name = "mcl_minecarts:rail" })
			local obj = core.add_entity(p, "mcl_minecarts:redalert_bot_minecart")
			core.after(1, function()
				redalert.cart_give_tool(obj:get_luaentity(), "tool", tool)
				bots[i] = obj
			end)
		end
		local function view(name, raised, nextf)
			player:set_look_horizontal(0); player:set_look_vertical(0.1)
			for _, obj in ipairs(bots) do
				local e = obj:get_luaentity()
				e._ra_face, e._ra_turn = vector.new(1, 0, 0), nil -- profile, right hand towards the camera
				if raised then obj:set_bone_override("arm_left", { rotation = { vec = vector.new(math.rad(-110), 0, 0), absolute = false } }) end
			end
			core.after(4, function() log("SHOT_READY " .. name); core.after(11, nextf) end)
		end
		core.after(4, function()
			view("held_rest", false, function()
				view("held_raised", true, function() log("SHOTS_DONE"); core.request_shutdown() end)
			end)
		end)
	end)
end)
