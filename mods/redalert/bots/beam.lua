-- The bot's teleport: it fades out, moves and fades back in, with a few sparks. While it lasts it does nothing else and nothing can
-- hurt it (sentry.lua).
local B = ...

local function room(p) -- p = a node position: ground below, two nodes of space
	local floor = core.registered_nodes[core.get_node(vector.offset(p, 0, -1, 0)).name]
	if not floor or not floor.walkable then return false end
	for y = 0, 1 do
		local name = core.get_node(vector.offset(p, 0, y, 0)).name
		local d = core.registered_nodes[name]
		if name == "ignore" or not d or d.walkable or (d.damage_per_second or 0) > 0 then return false end
	end
	return true
end

-- a place to stand between near and far blocks (sideways) from pos, as the object position; nil when there is none
function B.spot_near(pos, near, far)
	local base = vector.round(pos)
	core.load_area(vector.offset(base, -far, -3, -far), vector.offset(base, far, 3, far))
	for r = near, far do
		local found = {}
		for x = -r, r do for z = -r, r do
			if math.max(math.abs(x), math.abs(z)) == r then
				for _, y in ipairs({ 0, 1, -1, 2, -2 }) do
					local p = vector.offset(base, x, y, z)
					if room(p) then found[#found + 1] = p; break end
				end
			end
		end end
		if #found > 0 then return vector.offset(found[math.random(#found)], 0, -0.49, 0) end
	end
end

function B.pad_top(pad) return vector.offset(pad, 0, -0.36, 0) end

local function sparks(pos)
	core.add_particlespawner({
		amount = 40, time = B.FADE,
		minpos = vector.offset(pos, -0.4, 0, -0.4), maxpos = vector.offset(pos, 0.4, 1.9, 0.4),
		minvel = vector.new(0, 0.2, 0), maxvel = vector.new(0, 0.8, 0),
		minexptime = 0.3, maxexptime = 0.8, minsize = 0.5, maxsize = 1.2,
		texture = "[fill:2x2:#a8ecff", glow = 14,
	})
end

local function fade(e, share) -- 1 = solid, 0 = gone
	local a = math.floor(share * 5 + 0.5) * 51 -- six steps, so the texture is not changed every server step
	if e._ra_alpha == a then return end
	e._ra_alpha = a
	e.object:set_texture_mod(a < 255 and ("^[opacity:" .. a) or "")
end

function B.beam(e, to)
	B.stand(e)
	e._ra_beam, e._ra_alpha = { to = vector.copy(to), t = 0 }, nil
	sparks(e.object:get_pos())
end

function B.beam_step(e, dtime)
	local b = e._ra_beam
	b.t = b.t + dtime
	e.object:set_velocity(vector.zero())
	if not b.there then
		fade(e, math.max(0, 1 - b.t / B.FADE))
		if b.t < B.FADE then return end
		b.there, b.t = true, 0
		core.load_area(vector.round(b.to))
		e.object:set_pos(b.to)
		e._ra_last = nil -- a teleport is not walking
		sparks(b.to)
	else
		fade(e, math.min(1, b.t / B.FADE))
		if b.t >= B.FADE then fade(e, 1); e._ra_beam = nil end
	end
end
