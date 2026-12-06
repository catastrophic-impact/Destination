-- Personal space: Mineclonia lets mobs stand inside each other, so a whole village gathering at the bell becomes one pile.
-- Twice a second villagers closer than MIN_DIST (horizontally, same floor) are nudged apart. Sleeping villagers stay in bed.
local MIN_DIST = 1.1
local NUDGE = 0.4
local STEP = 0.5

-- The villager's whole body must fit at the new spot: every node overlapping its box (radius 0.3, height 1.9) is free, and there is ground below
-- (same floor). Checking only the node under the centre let the nudge push villagers half into posts, walls and doors (damage type in_wall).
local RADIUS, HEIGHT = 0.32, 1.9
local function walkable(x, y, z)
	local n = core.get_node_or_nil({ x = x, y = y, z = z })
	local def = n and core.registered_nodes[n.name]
	return not def or def.walkable
end
local function free(p)
	local x0, x1 = math.floor(p.x - RADIUS + 0.5), math.floor(p.x + RADIUS + 0.5)
	local z0, z1 = math.floor(p.z - RADIUS + 0.5), math.floor(p.z + RADIUS + 0.5)
	local y0, y1 = math.floor(p.y + 0.5 + 0.02), math.floor(p.y + 0.5 + HEIGHT)
	for x = x0, x1 do for z = z0, z1 do
		for y = y0, y1 do if walkable(x, y, z) then return false end end
	end end
	-- stay on the same floor: solid ground right below (or one step down)
	local gx, gz = math.floor(p.x + 0.5), math.floor(p.z + 0.5)
	for dy = 1, 2 do
		if walkable(gx, y0 - dy, gz) then return true end
	end
	return false
end

local function movable(ent)
	return ent.object:get_pos() and not ent.dead and not ent.driver and not ent._villager_sleeping
		and ent._active_activity ~= "_villager_sleeping" and not ent.object:get_attach()
end

populations.spacing_enabled = true   -- tests switch it off to compare
populations.spacing_stats = { tried = 0, moved = 0, blocked_node = {} }
-- Away from the neighbour first; when that spot is not free (edge of a platform, stairs, wall) try turning up to 120 degrees either way.
-- The move is not a jump: it is queued and applied in SLIDE_STEPS small steps (every SLIDE_EVERY s), so the client sees a slide, not a snap.
local TURNS = { 0, 0.9, -0.9, 1.8, -1.8 }
local SLIDE_STEPS, SLIDE_EVERY = 5, 0.1
local sliding = {}   -- ent -> { dx, dz, steps }
-- Never nudge where space is tight: under a roof (inside a house) or within 2 blocks of a door. A one-block doorway needs the villager on its centre
-- line; a sideways nudge there left villagers stuck inside their house (lab test pop_lab house: 2 of 4 never got out with the nudge, all 4 did without).
local function tight_place(p)
	local c = vector.round(p)
	for dy = 2, 4 do
		if walkable(c.x, c.y + dy, c.z) then return true end
	end
	for dx = -2, 2 do for dz = -2, 2 do for dy = 0, 1 do
		local n = core.get_node_or_nil({ x = c.x + dx, y = c.y + dy, z = c.z + dz })
		if n and core.get_item_group(n.name, "door") ~= 0 then return true end
	end end end
	return false
end

local function push(ent, dx, dz)
	local p = ent.object:get_pos()
	if tight_place(p) then return end
	local st = populations.spacing_stats
	st.tried = st.tried + 1
	for _, a in ipairs(TURNS) do
		local c, s = math.cos(a), math.sin(a)
		local to = vector.new(p.x + dx * c - dz * s, p.y, p.z + dx * s + dz * c)
		if free(to) then
			st.moved = st.moved + 1
			local q = sliding[ent]
			sliding[ent] = { dx = (to.x - p.x) / SLIDE_STEPS, dz = (to.z - p.z) / SLIDE_STEPS, steps = SLIDE_STEPS }
			return
		end
	end
	local n = core.get_node(vector.round(p)).name
	st.blocked_node[n] = (st.blocked_node[n] or 0) + 1
end

local slide_timer = 0
core.register_globalstep(function(dtime)
	if next(sliding) == nil then return end
	slide_timer = slide_timer + dtime
	if slide_timer < SLIDE_EVERY then return end
	slide_timer = 0
	for ent, sl in pairs(sliding) do
		local p = ent.object and ent.object:get_pos()
		if not p or ent.dead or ent.driver or ent.object:get_attach() then
			sliding[ent] = nil
		else
			local to = vector.new(p.x + sl.dx, p.y, p.z + sl.dz)
			if free(to) then ent.object:set_pos(to); sl.steps = sl.steps - 1 else sl.steps = 0 end
			if sl.steps <= 0 then sliding[ent] = nil end
		end
	end
end)

-- How many villagers stand near each bell (refreshed with the spacing pass below). A bell holds GATHER_CAP people at once; the others
-- are not sent there and spend the social hours pacing around the village instead.
local GATHER_CAP, GATHER_RADIUS = 6, 6
local at_bell = {}
local function bell_key(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
function populations.bell_crowded(self)
	local b = self._bell
	if not b then return false end
	if self._wander_to_bell or self._socializing_at_bell or self._gossiping then return false end -- already part of the group
	if vector.distance(self.object:get_pos(), b) <= GATHER_RADIUS then return false end
	return (at_bell[bell_key(b)] or 0) >= GATHER_CAP
end

-- A bell far ABOVE the villager (hill top, tower) with a cliff between is a trap: Mineclonia picks the bell, finds no way up, the villager stands at the
-- foot of the cliff until the wander times out, drops the bell, picks it again... (found in a real village: bell at y 52, villagers at y 21-36).
-- Not sent when the bell is more than BELL_MAX_UP blocks above (a villager at the FOOT of that cliff is horizontally close, so closeness is no excuse).
local BELL_MAX_UP = 8
populations.bell_check_enabled = true   -- tests switch it off to compare
function populations.bell_too_high(self)
	local b = self._bell
	if not b or not populations.bell_check_enabled then return false end
	local p = self.object:get_pos()
	return b.y - p.y > BELL_MAX_UP
end

core.register_on_mods_loaded(function()
	local ent = core.registered_entities["mobs_mc:villager"]
	if not ent then return end
	local wander = ent.wander_to_bell or mcl_mobs.mob_class.wander_to_bell
	if wander then
		ent.wander_to_bell = function(self, self_pos, dtime)
			if populations.bell_crowded(self) or populations.bell_too_high(self) then return false end
			local was = self._wander_to_bell
			local r = wander(self, self_pos, dtime)
			if r and not was and self._bell then -- count a villager the moment it sets off, not half a second later
				local k = bell_key(self._bell)
				at_bell[k] = (at_bell[k] or 0) + 1
			end
			return r
		end
	end
	-- during the social hours everyone who is not at the bell may also pace around the village.
	-- schedule() runs every AI step and only rebuilds ai_functions when the schedule changes, so add the entry once (it goes last).
	local pace = ent.pace_around_village
	local prev = ent.schedule or mcl_mobs.mob_class.schedule
	ent.schedule = function(self, ...)
		local r = prev(self, ...)
		local list = self.ai_functions
		if self._schedule_name == "SOCIALIZE" and pace and list and not self.child and list[#list] ~= pace then
			table.insert(list, pace)
		end
		return r
	end
end)

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < STEP then return end
	timer = 0
	if not populations.spacing_enabled then return end
	local list = {}
	for _, ent in pairs(core.luaentities) do
		if ent.name == "mobs_mc:villager" and movable(ent) then list[#list + 1] = ent end
	end
	at_bell = {}
	for _, v in ipairs(list) do
		local b = v._bell
		if b and (v._wander_to_bell or vector.distance(v.object:get_pos(), b) <= GATHER_RADIUS) then at_bell[bell_key(b)] = (at_bell[bell_key(b)] or 0) + 1 end
	end
	for i = 1, #list do
		local a = list[i]
		local pa = a.object:get_pos()
		for j = i + 1, #list do
			local b = list[j]
			local pb = b.object:get_pos()
			if math.abs(pa.y - pb.y) < 1.2 then
				local dx, dz = pb.x - pa.x, pb.z - pa.z
				local d = math.sqrt(dx * dx + dz * dz)
				if d < MIN_DIST then
					if d < 0.01 then
						local ang = (i * 2.399 + j) % (2 * math.pi) -- identical spot: fan out by index
						dx, dz = math.cos(ang), math.sin(ang)
					else
						dx, dz = dx / d, dz / d
					end
					push(a, -dx * NUDGE, -dz * NUDGE)
					push(b, dx * NUDGE, dz * NUDGE)
					pa = a.object:get_pos()
				end
			end
		end
	end
end)
