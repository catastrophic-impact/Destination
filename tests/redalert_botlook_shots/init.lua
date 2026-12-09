-- Looks of the bot: one landed on the only pad, one hovering (no free pad); front, angled, throwing pose.
local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		local base = vector.offset(vector.round(player:get_pos()), 0, 20, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -8, 8 do for z = -4, 12 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }) end end
		player:set_pos(P(0, 1, 0))
		core.after(0.5, function()
			player:set_pos(P(0, 0.6, 0.4)); player:set_look_horizontal(0); player:set_look_vertical(0.12)
			core.set_node(P(-1, 1, 3), { name = B.PAD }); core.set_node(P(-1, 1, 4), { name = "redalert:battery_0" }); redalert.set_battery(P(-1, 1, 4), 500)
			local function bot(x)
				local e = B.deploy(ItemStack(B.ITEM), P(x, 1, 3), "tester"):get_luaentity()
				B.set_battery(e, redalert.cell_set(ItemStack("redalert:cell_iron"), 250))
				return e
			end
			local landed = bot(-1)
			core.after(2, function()
				local free = bot(1)
				local function face(yaw) for _, e in ipairs({ landed, free }) do e:set_yaw(yaw); e.object:set_yaw(yaw) end end
				local function state(tag)
					for n, e in pairs({ landed = landed, free = free }) do
						log(("NOTE %s %s up=%s anim=%s y=%.2f"):format(tag, n, tostring(e._ra_up), tostring(e._current_animation), e.object:get_pos().y - base.y))
					end
				end
				core.after(3, function()
					face(math.pi); state("front")
					core.after(1, function()
						log("SHOT_READY bot_front")
						core.after(11, function()
							face(math.pi * 0.72)
							core.after(1, function()
								log("SHOT_READY bot_angle")
								core.after(11, function()
									face(math.pi / 2)
									free.object:set_bone_override("arm_right", { rotation = { vec = vector.new(math.rad(-110), 0, 0), absolute = false } })
									core.after(1, function() state("throw"); log("SHOT_READY bot_throw"); core.after(11, function() log("SHOTS_DONE") end) end)
								end)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
