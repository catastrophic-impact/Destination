-- PROOF OF CONCEPT (throwaway, tests/ only): anything (player, mob, item) that enters water from outside splashes; the splash grows with the
-- speed it came in at. Acts only inside the demo pool region this scenario builds, so nothing else in a world is touched.
local function log(s) core.log("action", "[SPLASH_POC] " .. s) end
local pool
local WATER = { ["mcl_core:water_source"] = true, ["mcl_core:water_flowing"] = true }
local DROP = "default_stone.png^[colorize:#d8efff:255"
local splashes, player_splashes, rejected = 0, 0, 0
local MIN_SPEED, COOLDOWN = 3, 1.0 -- an entry slower than this is not a splash; one object splashes at most once per COOLDOWN seconds
local last = {} -- object -> { in_water, vy } from the previous check

local function in_pool(p)
	return pool and p.x >= pool.minp.x and p.x <= pool.maxp.x and p.z >= pool.minp.z and p.z <= pool.maxp.z and p.y >= pool.minp.y - 1 and p.y <= pool.maxp.y + 12
end

local function splash(pos, speed)
	splashes = splashes + 1
	local s = math.min(speed, 16)
	core.add_particlespawner({
		amount = math.floor(10 + s * 5), time = 0.1,
		minpos = vector.offset(pos, -0.3, 0, -0.3), maxpos = vector.offset(pos, 0.3, 0.1, 0.3),
		minvel = { x = -1.2 - s * 0.08, y = 1.5 + s * 0.15, z = -1.2 - s * 0.08 }, maxvel = { x = 1.2 + s * 0.08, y = 3 + s * 0.35, z = 1.2 + s * 0.08 },
		acc = { x = 0, y = -12, z = 0 }, minexptime = 0.5, maxexptime = 1.0, minsize = 0.7, maxsize = 1.6,
		texture = DROP, collisiondetection = false, glow = 3,
	})
	-- a ring of low, wide droplets = the ripple
	core.add_particlespawner({
		amount = 14, time = 0.1, pos = pos, radius = { x = 0.2, y = 0, z = 0.2 },
		minvel = { x = -2, y = 0.3, z = -2 }, maxvel = { x = 2, y = 0.9, z = 2 }, acc = { x = 0, y = -4, z = 0 },
		minexptime = 0.4, maxexptime = 0.7, minsize = 1.2, maxsize = 2, texture = "mcl_particles_bubble.png", glow = 2,
	})
	core.sound_play("watersplash", { pos = pos, gain = math.min(1, 0.25 + s / 14), max_hear_distance = 24 }, true)
end

local acc = 0
core.register_globalstep(function(dt)
	if not pool then return end
	acc = acc + dt
	if acc < 0.05 then return end
	acc = 0
	local center = vector.new((pool.minp.x + pool.maxp.x) / 2, pool.minp.y, (pool.minp.z + pool.maxp.z) / 2)
	for _, o in ipairs(core.get_objects_inside_radius(center, 14)) do
		local p = o:get_pos()
		if p and in_pool(p) then
			local name = core.get_node(vector.round(p)).name
			local wet = WATER[name] or false
			local rec = last[o] or { wet = wet, vy = 0 }
			if wet and not rec.wet then
				local now = core.get_us_time() / 1e6
				if math.abs(rec.vy) >= MIN_SPEED and now - (rec.t or -99) >= COOLDOWN then
					rec.t = now
					splash(vector.new(p.x, pool.minp.y + 0.45, p.z), math.abs(rec.vy))
					if o:is_player() then player_splashes = player_splashes + 1 end
				else rejected = rejected + 1 end
			end
			if not wet then local v = o:get_velocity(); rec.vy = v and v.y or 0 end
			rec.wet = wet
			last[o] = rec
		end
	end
end)

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local b = vector.round(player:get_pos())
		local y0 = b.y
		for x = -5, 5 do for z = 4, 14 do for y = -1, 12 do
			local rim = (x == -5 or x == 5 or z == 4 or z == 14)
			local node = "air"
			if y == -1 then node = "mcl_core:stone" elseif y <= 1 and rim then node = "mcl_core:stone" elseif y == 0 and not rim then node = "mcl_core:water_source" end
			core.set_node(vector.new(b.x + x, y0 + y, b.z + z), { name = node })
		end end end
		pool = { minp = vector.new(b.x - 4, y0, b.z + 5), maxp = vector.new(b.x + 4, y0, b.z + 13) }
		player:set_pos(vector.new(b.x, y0 + 4.5, b.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(math.rad(25))
		player:set_physics_override({ gravity = 0 })
		-- things falling in: a steady shower of items from different heights, and one cow (heavier = same splash code, only speed matters)
		local n = 0
		local function drop()
			n = n + 1
			local h = ({ 3, 6, 10 })[n % 3 + 1]
			core.add_item(vector.new(b.x + math.random(-3, 3), y0 + h, b.z + math.random(6, 12)), "mcl_core:stone")
			if n < 25 then core.after(0.8, drop) end
		end
		core.after(1, drop)
		core.after(2, function() core.add_entity(vector.new(b.x - 1, y0 + 9, b.z + 9), "mobs_mc:cow") end)
		local t0 = core.get_us_time()
		core.after(9, function() log(("DIAG t=9s splashes=%d rejected(slow/repeat)=%d"):format(splashes, rejected)); log("SHOT_READY splash_a")
			core.after(9, function()
				-- the player falls in from 7 nodes up (normal gravity again)
				core.set_player_privs("tester", { interact = true, shout = true, server = true }) -- no fly: the player must really fall
				player:set_physics_override({ gravity = 1 })
				player:set_pos(vector.new(b.x, y0 + 8, b.z + 9)); player:set_look_horizontal(0); player:set_look_vertical(math.rad(60))
				local waited = 0
				local function wait() waited = waited + 0.1
					if player_splashes == 0 and waited < 6 then return core.after(0.1, wait) end
					log(("DIAG player splashes=%d after %.1fs; total=%d rejected=%d"):format(player_splashes, waited, splashes, rejected))
					core.after(0.25, function() log("SHOT_READY splash_player")
						core.after(8, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
					end)
				end
				wait()
			end)
		end)
	end)
end)
