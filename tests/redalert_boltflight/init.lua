-- Probe: a power bolt and a normal arrow fired the same way from two spots. Every server step: dtime, distance moved, speed, rotation change.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, -12))
		core.after(1, function()
			for x = -10, 10 do for z = -12, 90 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 12 do core.set_node(P(x, y, z), { name = "air" }) end end end
			core.after(2, function()
				local dir = vector.normalize(vector.new(0, 0.25, 1))
				local bolt = core.add_entity(P(-3, 2, 0), "redalert:bolt")
				bolt:set_velocity(vector.multiply(dir, 60)); bolt:set_acceleration(vector.new(0, -9.81, 0))
				local be = bolt:get_luaentity(); be._shooter, be._startpos, be._damage, be._collectable = player, P(-3, 2, 0), 2, false
				local arrow = core.add_entity(P(3, 2, 0), "mcl_bows:arrow_entity")
				arrow:set_velocity(vector.multiply(dir, 60)); arrow:set_acceleration(vector.new(0, -9.81, 0))
				local ae = arrow:get_luaentity(); ae._shooter, ae._startpos, ae._damage, ae._collectable = player, P(3, 2, 0), 2, false
				local rec = { bolt = { o = bolt, last = bolt:get_pos(), n = 0, min = 99, max = 0 }, arrow = { o = arrow, last = arrow:get_pos(), n = 0, min = 99, max = 0 } }
				local t0 = core.get_us_time()
				local lastt = t0
				core.register_globalstep(function(dtime)
					for name, r in pairs(rec) do
						if r.o:is_valid() then
							local p = r.o:get_pos()
							local d = vector.distance(p, r.last)
							r.n = r.n + 1; r.last = p
							r.min = math.min(r.min, dtime); r.max = math.max(r.max, dtime)
							if r.n <= 14 then
								local rot = r.o:get_rotation()
								log(("STEP %s #%d dt=%.3f moved=%.2f speed=%.1f rot.y=%.2f rot.z=%.2f"):format(name, r.n, dtime, d, d / dtime, rot.y, rot.z))
							end
						elseif not r.done then
							r.done = true
							log(("END %s steps=%d dt min %.3f max %.3f"):format(name, r.n, r.min, r.max))
						end
					end
				end)
				core.after(6, function() log("SCENARIO_DONE"); core.request_shutdown() end)
			end)
		end)
	end)
end)
