-- PROOF OF CONCEPT (throwaway, tests/ only): water near hot blocks warms up, steams, then boils away. Nothing here touches the game's own water;
-- it only acts on the pool this scenario builds (water inside `pool`), so it is non-destructive anywhere else.
local function log(s) core.log("action", "[WATER_POC] " .. s) end
local pool -- { minp, maxp } of the demo pool; the sim only runs for water source nodes inside it
local temp = {} -- hash(pos) -> temperature, 20 = ambient
local HOT = { ["mcl_nether:magma"] = true, ["mcl_fire:fire"] = true, ["mcl_fire:eternal_fire"] = true, ["mcl_core:lava_source"] = true, ["mcl_core:lava_flowing"] = true }
local WATER = "mcl_core:water_source"
local HEAT_RATE, COOL_RATE, MIX = 12, 3, 0.12 -- per second; MIX = how much neighbouring water equalises per second
local STEAM_FROM, BOIL_AT = 45, 100
local DIRS = { {1,0,0}, {-1,0,0}, {0,0,1}, {0,0,-1} }
local H = core.hash_node_position

local function heat_near(p)
	local n = 0
	for _, d in ipairs({ {0,-1,0}, {1,0,0}, {-1,0,0}, {0,0,1}, {0,0,-1}, {0,1,0} }) do
		if HOT[core.get_node(vector.offset(p, d[1], d[2], d[3])).name] then n = n + 1 end
	end
	return n
end

local function steam(p, strength)
	core.add_particlespawner({
		amount = math.ceil(strength * 6), time = 0.6,
		minpos = vector.offset(p, -0.4, 0.45, -0.4), maxpos = vector.offset(p, 0.4, 0.55, 0.4),
		minvel = { x = -0.15, y = 0.5, z = -0.15 }, maxvel = { x = 0.15, y = 1.4, z = 0.15 },
		minacc = { x = 0, y = 0.2, z = 0 }, maxacc = { x = 0, y = 0.5, z = 0 },
		minexptime = 1.5, maxexptime = 3.0, minsize = 2.5 + strength * 2, maxsize = 5 + strength * 4,
		texture = "mcl_particles_smoke.png^[colorize:#ffffff:230^[opacity:150", glow = 4,
	})
end

local acc = 0
local stats = { boiled = 0 }
core.register_globalstep(function(dt)
	if not pool then return end
	acc = acc + dt
	if acc < 0.5 then return end
	local step = acc; acc = 0
	local new = {}
	for x = pool.minp.x, pool.maxp.x do for y = pool.minp.y, pool.maxp.y do for z = pool.minp.z, pool.maxp.z do
		local p = vector.new(x, y, z)
		if core.get_node(p).name == WATER then
			local t = temp[H(p)] or 20
			local h = heat_near(p)
			if h > 0 then t = t + HEAT_RATE * h * step else t = t - COOL_RATE * step end
			-- warm water spreads sideways through water neighbours
			for _, d in ipairs(DIRS) do
				local q = vector.offset(p, d[1], 0, d[3])
				if core.get_node(q).name == WATER then t = t + ((temp[H(q)] or 20) - t) * MIX * step end
			end
			t = math.max(20, math.min(130, t))
			new[H(p)] = t
			local open = core.get_node(vector.offset(p, 0, 1, 0)).name == "air"
			if t >= STEAM_FROM and open then steam(p, (t - STEAM_FROM) / (BOIL_AT - STEAM_FROM)) end
			if t >= BOIL_AT and open and math.random() < 0.15 * step then
				core.set_node(p, { name = "air" }); new[H(p)] = nil; stats.boiled = stats.boiled + 1; steam(p, 2)
			end
		end
	end end end
	temp = new
end)

-- scenario: build the pool, then two screenshots (steaming, then partly boiled away)
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local b = vector.round(player:get_pos())
		local y0 = b.y -- water level; floor at y0-1, rim at y0..y0+1
		for x = -5, 5 do for z = 4, 14 do for y = -1, 6 do
			local p = vector.new(b.x + x, y0 + y, b.z + z)
			local rim = (x == -5 or x == 5 or z == 4 or z == 14)
			local node = "air"
			if y == -1 then node = (not rim and x >= 1 and x <= 3 and z >= 8 and z <= 10) and "mcl_nether:magma" or "mcl_core:stone"
			elseif y <= 1 and rim then node = "mcl_core:stone"
			elseif y == 0 and not rim then node = WATER end
			core.set_node(p, { name = node })
		end end end
		pool = { minp = vector.new(b.x - 4, y0, b.z + 5), maxp = vector.new(b.x + 4, y0, b.z + 13) }
		player:set_pos(vector.new(b.x, y0 + 5.5, b.z - 2)); player:set_look_horizontal(0); player:set_look_vertical(math.rad(35))
		player:set_physics_override({ gravity = 0 })
		local t0 = core.get_us_time()
		local function report() local n, hot, max = 0, 0, 20
			for k, t in pairs(temp) do n = n + 1; if t > STEAM_FROM then hot = hot + 1 end; max = math.max(max, t) end
			log(("DIAG t=%ds water=%d steaming=%d hottest=%.0f boiled_away=%d"):format((core.get_us_time() - t0) / 1e6, n, hot, max, stats.boiled)) end
		local function tick() report(); core.after(5, tick) end; tick()
		core.after(14, function() log("SHOT_READY water_steaming")
			core.after(8, function()
				core.after(18, function() log("SHOT_READY water_boiled_away")
					core.after(8, function() report(); log("SHOTS_DONE"); core.request_shutdown("done") end)
				end)
			end)
		end)
	end)
end)
