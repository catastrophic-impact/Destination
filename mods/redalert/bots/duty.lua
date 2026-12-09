-- What a sentry bot does. Its order (e._ra_order) is nil, "follow" (its owner) or "guard" (the spot e._ra_guard). With no order it
-- lives on a charging pad. Low or hurt it visits a pad by itself and then goes back to its order; when every pad is busy it waits
-- beside one. Left behind or stuck it teleports (beam.lua) to where it was heading.
local B = ...
local S = B.S
local SPEED = 1 -- of movement_speed

local function flat(a, b) local x, z = a.x - b.x, a.z - b.z; return math.sqrt(x * x + z * z) end

---------------------------------------------------------------- targets
local function wanted(e, obj)
	if obj == e.object or not obj:is_valid() then return false end
	local cr = rawget(_G, "conflictresolution") -- not there when the world feature is off
	if cr and cr.blocked(obj, e._ra_owner) then return false end
	local le = obj:get_luaentity()
	if le then return le.is_mob == true and not le.dead and (le.health or 0) > 0 and (e._ra_targets or {})[le.name] == true end
	if not obj:is_player() then return false end
	local name = obj:get_player_name()
	return name ~= e._ra_owner and obj:get_hp() > 0 and e._ra_targets["player:" .. name] == true and core.settings:get_bool("enable_pvp", true)
end

-- the nearest wanted target it can see; looked for 4 times a second, kept while it stays good
local function find_target(e, pos, dtime)
	e._ra_look = (e._ra_look or 0) - dtime
	local t = e._ra_target
	if t and wanted(e, t) and vector.distance(pos, t:get_pos()) <= B.RANGE and e:target_visible(pos, t) then return t end
	e._ra_target = nil
	if e._ra_look > 0 then return nil end
	e._ra_look = 0.25
	local best, dist
	for _, obj in ipairs(core.get_objects_inside_radius(pos, B.RANGE)) do
		if wanted(e, obj) then
			local d = vector.distance(pos, obj:get_pos())
			if (not dist or d < dist) and e:target_visible(pos, obj) then best, dist = obj, d end
		end
	end
	e._ra_target = best
	return best
end

-- turns to the target unless it is walking
local function throw_at(e, pos, target)
	if not target then return end
	if not e._ra_goal then e:look_at(target:get_pos()) end
	if (e._ra_reload or 0) > 0 or B.charge(e) < B.ROCK_COST then return end
	e._ra_reload = B.ROCK_GAP
	if B.throw(e.object, vector.offset(pos, 0, 1.5, 0), target) then
		B.spend(e, B.ROCK_COST)
		B.swing_arm(e.object)
	end
end

---------------------------------------------------------------- moving
local function stand(e)
	if e:is_navigating() or e.pathfinding_context then e:cancel_navigation() end
	if e.movement_goal or e._current_animation == "walk" then e:halt_in_tracks() end
	e._ra_goal, e._ra_stuck = nil, nil
end
B.stand = stand

-- walks to pos; a new path only for a new goal or when the last one ended short
local function walk(e, pos, dtime, speed)
	speed = speed or SPEED
	e._ra_repath = (e._ra_repath or 0) - dtime
	local same = e._ra_goal and vector.equals(e._ra_goal, pos)
	if same and (not e:navigation_finished() or e._ra_repath > 0) then return end
	e._ra_goal, e._ra_repath = vector.copy(pos), 1
	local here = e.object:get_pos()
	if same and flat(here, pos) < 1.6 then e:go_to_stupidly(pos, speed) -- the last step the path does not take
	else e:gopath(pos, speed, "walk") end
end

-- the last bit to the middle of a pad: slid there in small steps, which the path finder cannot do
local function centre(e, pos, pad, dtime)
	local dx, dz = pad.x - pos.x, pad.z - pos.z
	local left = math.sqrt(dx * dx + dz * dz)
	if left < 0.02 then return end
	local k = math.min(1, 1.2 * dtime / left)
	local v = e.object:get_velocity()
	e.object:set_velocity(vector.new(0, v.y, 0))
	e.object:set_pos(vector.new(pos.x + dx * k, math.max(pos.y, pad.y - 0.365), pos.z + dz * k))
end

local function tell(e, text)
	if e._ra_owner and core.get_player_by_name(e._ra_owner) then core.chat_send_player(e._ra_owner, text) end
end

---------------------------------------------------------------- orders
-- order: nil, "follow" or "guard" (here); false when following is not possible from where the owner is
function B.set_order(e, order)
	if order == "follow" then
		local owner = core.get_player_by_name(e._ra_owner or "")
		if not owner or not B.covered(e, owner:get_pos()) then return false end
	end
	e._ra_order = order
	e._ra_guard = order == "guard" and vector.round(e.object:get_pos()) or nil
	e._ra_strikes, e._ra_padlook = nil, 0
	stand(e)
	return true
end

-- it keeps getting stuck: back to a pad with no order
local function give_up(e)
	B.set_order(e, nil)
	local pad = B.seek_pad(e, 0, e.object:get_pos())
	if pad then B.beam(e, B.pad_top(pad)) end
	tell(e, S("Your Sentry Bot kept getting stuck and dropped its order."))
end

-- stuck on the way: teleport to where it was heading; the third time within a minute, or with no room there, it gives up
local function unstick(e, spot)
	local now, recent = core.get_gametime(), {}
	for _, t in ipairs(e._ra_strikes or {}) do if now - t < B.STRIKE_TIME then recent[#recent + 1] = t end end
	recent[#recent + 1] = now
	e._ra_strikes = recent
	stand(e)
	if spot and #recent < B.STRIKES then B.beam(e, spot) else give_up(e) end
end

-- walks to dest and watches the progress. key names the journey; spot() is where to teleport; moving = dest walks away on its own
local function travel(e, pos, dest, dtime, key, spot, moving, speed)
	walk(e, dest, dtime, speed)
	local d = vector.distance(pos, dest)
	local t = e._ra_stuck
	if not t or t.key ~= key then t = { key = key, from = vector.copy(pos), still = 0, best = d, worse = 0 }; e._ra_stuck = t end
	if vector.distance(pos, t.from) >= 1 then t.from, t.still = vector.copy(pos), 0 else t.still = t.still + dtime end
	if d < t.best - 0.5 then t.best, t.worse = d, 0 else t.worse = t.worse + dtime end
	if t.still >= B.STUCK or (not moving and t.worse >= B.NO_NEARER) then unstick(e, spot()) end
end

-- every pad is taken: wait a couple of blocks away from one
local function wait_by(e, pos, pad, dtime, speed)
	local key = core.pos_to_string(pad)
	if e._ra_waitkey ~= key or not e._ra_waitspot then
		e._ra_waitkey, e._ra_waitspot = key, B.spot_near(pad, 2, 3)
	end
	local spot = e._ra_waitspot
	if not spot or flat(pos, spot) < 1.2 then stand(e); return end
	travel(e, pos, vector.round(spot), dtime, "wait", function() return spot end, false, speed)
end

local function follow(e, pos, owner, dtime)
	local there = owner:get_pos()
	local d = vector.distance(pos, there)
	if d > B.LEFT_BEHIND then -- not counted as stuck; with nowhere to appear (owner in the air) it just keeps walking
		local spot = B.spot_near(there, 1, 3)
		if spot then B.beam(e, spot); return end
	end
	if d > (e._ra_goal and 3 or 4) then
		-- the goal stays until the owner has moved away from it, so a path is not thrown away every step
		if not e._ra_heel or vector.distance(e._ra_heel, there) > 2 then e._ra_heel = vector.round(there) end
		travel(e, pos, e._ra_heel, dtime, "follow", function() return B.spot_near(there, 1, 3) end, true, B.HEEL)
	else stand(e) end
end

---------------------------------------------------------------- each step
function B.duty(e, pos, dtime)
	e._ra_reload = (e._ra_reload or 0) - dtime
	-- walking costs power; standing is free
	local last = e._ra_last
	e._ra_last = vector.copy(pos)
	if last then
		local moved = flat(pos, last)
		if moved > 0.005 and moved < 2 then e._ra_walked = (e._ra_walked or 0) + moved end
		if (e._ra_walked or 0) >= B.WALK_PER_POWER then e._ra_walked = e._ra_walked - B.WALK_PER_POWER; B.spend(e, 1) end
	end
	local have, cap = B.charge(e)
	if cap == 0 then B.release(e); e._ra_seek = false; stand(e); return "redalert_off" end
	if have <= 0 then e._ra_walked = 0 end -- the crawl to a pad is free
	if have < cap * B.LOW then e._ra_seek = true elseif have >= cap then e._ra_seek = false end
	local speed = have <= 0 and B.CRAWL or nil
	local target = find_target(e, pos, dtime)
	local owner = e._ra_order == "follow" and core.get_player_by_name(e._ra_owner or "")
	if owner and not B.covered(e, owner:get_pos()) then
		B.set_order(e, nil)
		tell(e, S("Your Sentry Bot stopped following: too far from a charging pad."))
		owner = nil
	end
	-- to a pad when low (enemies or not), when hurt with nothing to fight, or with no order; a bot already on one stays and throws
	local on = e._ra_pad ~= nil and B.at_pad(pos, e._ra_pad)
	local need = e._ra_seek or (e.health < B.HEALTH and (not target or on)) or false
	if need or (not e._ra_order and (not target or on)) then
		local pad, busy = B.seek_pad(e, dtime, e._ra_guard or pos, need)
		e._ra_nopad = not pad and not busy
		if pad then
			if B.at_pad(pos, pad) then
				stand(e)
				B.occupy(pad, e)
				if not need and B.hand_over(e) then return "redalert_waiting" end -- done: the next one's turn
				centre(e, pos, pad, dtime)
				throw_at(e, pos, target)
				return need and "redalert_charging" or "redalert_parked"
			end
			travel(e, pos, pad, dtime, "pad", function() return B.pad_top(pad) end, false, speed)
			return "redalert_to_pad"
		elseif busy then
			wait_by(e, pos, busy, dtime, speed)
			throw_at(e, pos, target)
			return "redalert_waiting"
		end
	else
		B.release(e)
		e._ra_nopad = nil
	end
	if have <= 0 then stand(e); return "redalert_off" end
	if owner then
		follow(e, pos, owner, dtime)
	elseif e._ra_order == "guard" and not target and (flat(pos, e._ra_guard) > 1.2 or math.abs(pos.y - e._ra_guard.y) > 1.5) then
		local spot = e._ra_guard
		travel(e, pos, spot, dtime, "guard", function() return B.spot_near(spot, 0, 2) end)
	else
		stand(e)
	end
	if not e._ra_beam then throw_at(e, pos, target) end
	return "redalert_duty"
end
