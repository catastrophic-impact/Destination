-- Splash: anything (player, mob, item, falling thing) that drops into water from air makes a splash that grows with its downward speed.
-- Only objects near a player are looked at (every 0.1 s). Nothing about the water itself changes: particles and a sound only.
local splash = { count = 0, last_speed = 0 }
effects.splash = splash -- (was a global called splash: too generic a name for the shared global table)
effects.register({ id = "splash", label = core.get_translator("effects")("Water splashes"),
	tooltip = core.get_translator("effects")("Players, mobs and items that fall or jump into water make a splash: droplets, a ripple and a sound.") })

local CHECK_EVERY = 0.1
local RADIUS = 28 -- objects further than this from every player are ignored
local MIN_SPEED = 3 -- downward speed (m/s) needed: slower entries (bobbing items, wading, walking in sideways) make no splash
local COOLDOWN = 1.0 -- one splash per object per second
local DROP = "default_stone.png^[colorize:#d8efff:255"
local sound_ok = core.get_modpath("mcl_fishing") ~= nil
local is_water = function(name) return core.get_item_group(name, "water") > 0 end

local function make_splash(pos, speed)
	splash.count = splash.count + 1
	splash.last_speed = speed
	local s = math.min(speed, 16)
	core.add_particlespawner({
		amount = math.floor(10 + s * 5), time = 0.1,
		minpos = vector.offset(pos, -0.3, 0, -0.3), maxpos = vector.offset(pos, 0.3, 0.1, 0.3),
		minvel = { x = -1.2 - s * 0.08, y = 1.5 + s * 0.15, z = -1.2 - s * 0.08 }, maxvel = { x = 1.2 + s * 0.08, y = 3 + s * 0.35, z = 1.2 + s * 0.08 },
		acc = { x = 0, y = -12, z = 0 }, minexptime = 0.5, maxexptime = 1.0, minsize = 0.7, maxsize = 1.6,
		texture = DROP, glow = 3,
	})
	core.add_particlespawner({ -- low, wide droplets = the ripple
		amount = 14, time = 0.1, pos = pos, radius = { x = 0.2, y = 0, z = 0.2 },
		minvel = { x = -2, y = 0.3, z = -2 }, maxvel = { x = 2, y = 0.9, z = 2 }, acc = { x = 0, y = -4, z = 0 },
		minexptime = 0.4, maxexptime = 0.7, minsize = 1.2, maxsize = 2, texture = "mcl_particles_bubble.png", glow = 2,
	})
	if sound_ok then
		core.sound_play("watersplash", { pos = pos, gain = math.min(1, 0.25 + s / 14), max_hear_distance = 24 }, true)
	end
end

local state = setmetatable({}, { __mode = "k" }) -- object -> { wet, vy, t }
local acc = 0
core.register_globalstep(function(dt)
	if not effects.enabled("splash") then return end
	acc = acc + dt
	if acc < CHECK_EVERY then return end
	acc = 0
	local now = core.get_us_time() / 1e6
	local seen = {}
	for _, player in ipairs(core.get_connected_players()) do
		for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), RADIUS)) do
			if not seen[o] and not o:get_attach() then
				seen[o] = true
				local p = o:get_pos()
				if p then
					local np = vector.round(p)
					local wet = is_water(core.get_node(np).name)
					local rec = state[o] or { wet = wet, speed = 0 }
					if wet and not rec.wet and rec.speed >= MIN_SPEED and now - (rec.t or -99) >= COOLDOWN then
						-- a fast object can be sampled a node or two below the surface: climb to the real surface (air above); too deep = not an entry from above
						local sp, n = np, 0
						while n < 5 and is_water(core.get_node(vector.offset(sp, 0, 1, 0)).name) do sp = vector.offset(sp, 0, 1, 0); n = n + 1 end
						if not is_water(core.get_node(vector.offset(sp, 0, 1, 0)).name) then
							rec.t = now
							make_splash(vector.new(p.x, sp.y + 0.4, p.z), rec.speed)
						end
					end
					-- downward speed from the height lost since the last check (get_velocity is unreliable for players)
					if rec.pos and rec.time and now > rec.time then
						local spd = (rec.pos.y - p.y) / (now - rec.time)
						if not wet and spd < 60 then rec.speed = spd end -- a teleport reads as a huge speed: ignore it
					end
					rec.pos, rec.time = p, now
					rec.wet = wet
					state[o] = rec
				end
			end
		end
	end
end)
