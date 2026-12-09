-- Every single hop and snap, per server step. HOP: take-off, then where it landed (gain ~0 = a needless hop). SNAP: moved further than speed explains.
local function log(s) core.log("action", "[POP_HOP] " .. s) end
local st = setmetatable({}, { __mode = "k" })
local clock = 0
local function name(p) return (core.get_node(p).name:gsub("^mcl_[%w_]-:", "")) end
local function context(e, p)
	local yaw = e.object:get_yaw() - (e.rotate or 0) * math.pi / 180
	local t = e.movement_target
	if t then yaw = math.atan2(-(t.x - p.x), t.z - p.z) end
	local ahead = vector.new(p.x - math.sin(yaw) * 0.6, p.y + 0.5, p.z + math.cos(yaw) * 0.6)
	local c = vector.new(math.floor(p.x + 0.5), math.floor(p.y + 0.51), math.floor(p.z + 0.5))
	local door, near = false, 0
	for dx = -1, 1 do for dz = -1, 1 do if core.get_item_group(core.get_node(vector.offset(c, dx, 0, dz)).name, "door") ~= 0 then door = true end end end
	for o in core.objects_inside_radius(p, 0.9) do local l = o:get_luaentity(); if o ~= e.object and l and l.name == e.name then near = near + 1 end end
	local w = e.waypoints and e.waypoints[#e.waypoints]
	return string.format("under=%s feet=%s ahead=%s,%s door=%s near=%d wp_dy=%s tgt_dy=%s act=%s", name(vector.offset(c, 0, -1, 0)), name(c), name(ahead), name(vector.offset(ahead, 0, 1, 0)),
		tostring(door), near, w and string.format("%.1f", w.y - p.y) or "-", t and string.format("%.1f", t.y - p.y) or "-", tostring(e._active_activity))
end
core.register_globalstep(function(dtime)
	clock = clock + dtime
	for _, e in pairs(core.luaentities) do
		local p = e.name == "mobs_mc:villager" and e.object:get_pos()
		if p then
			local v = e.object:get_velocity()
			local s = st[e]
			if s then
				local moved = math.sqrt((p.x - s.p.x) ^ 2 + (p.z - s.p.z) ^ 2)
				local speed = math.max(math.sqrt(s.v.x ^ 2 + s.v.z ^ 2), math.sqrt(v.x ^ 2 + v.z ^ 2))
				if moved > speed * dtime + 0.2 then
					log(string.format("SNAP %.2f (explains %.2f) dy=%.2f dt=%.2f pos=%.1f,%.1f,%.1f %s", moved, speed * dtime, p.y - s.p.y, dtime, p.x, p.y, p.z, context(e, p)))
				end
				if v.y > 3 and s.v.y <= 3 and not s.hop then
					s.hop = { p = s.p, at = clock, info = context(e, s.p), top = p.y }
				elseif s.hop then
					s.hop.top = math.max(s.hop.top, p.y)
					if clock - s.hop.at > 0.2 and (math.abs(v.y) < 0.01 or clock - s.hop.at > 1.5) then
						local h = s.hop
						log(string.format("HOP gain=%.2f rise=%.2f dist=%.2f pos=%.1f,%.1f,%.1f %s", p.y - h.p.y, h.top - h.p.y, math.sqrt((p.x - h.p.x) ^ 2 + (p.z - h.p.z) ^ 2), h.p.x, h.p.y, h.p.z, h.info))
						s.hop = nil
					end
				end
				s.p, s.v = p, v
			else
				st[e] = { p = p, v = v }
			end
		end
	end
end)

-- WHO moves them: every Lua reposition of a villager with its caller, and the dtime each on_step got since the last globalstep
local traced = false
core.register_globalstep(function()
	if traced then return end
	for _, e in pairs(core.luaentities) do
		if e.name == "mobs_mc:villager" then
			local mt = getmetatable(e.object)
			for _, fn in ipairs({ "set_pos", "move_to", "add_pos" }) do
				local f = mt[fn]
				if f then mt[fn] = function(obj, pos, ...)
					local l = obj:get_luaentity()
					if l and l.name == "mobs_mc:villager" then
						log("CALL " .. fn .. " " .. (debug.traceback("", 2):gsub("%s+", " "):gsub("%S*/games/%S-/mods/", ""):sub(1, 220)))
					end
					return f(obj, pos, ...)
				end end
			end
			traced = true
			return
		end
	end
end)
core.register_on_mods_loaded(function()
	local def = core.registered_entities["mobs_mc:villager"]
	local step = def.on_step
	def.on_step = function(self, dtime, ...)
		local p, v = self.object:get_pos(), self.object:get_velocity()
		local o = self._hop_prev
		if o and p then
			local moved = math.sqrt((p.x - o.p.x) ^ 2 + (p.z - o.p.z) ^ 2)
			if moved > math.max(math.sqrt(v.x ^ 2 + v.z ^ 2), o.s) * dtime + 0.2 then
				log(string.format("OWNSTEP moved %.2f in dtime %.3f speed %.2f/%.2f dy=%.2f", moved, dtime, o.s, math.sqrt(v.x ^ 2 + v.z ^ 2), p.y - o.p.y))
			elseif moved > 0.3 then
				log(string.format("FASTSTEP moved %.2f explained by dtime %.3f speed %.2f", moved, dtime, o.s))
			end
		end
		if p then self._hop_prev = { p = p, s = math.sqrt(v.x ^ 2 + v.z ^ 2) } end
		return step(self, dtime, ...)
	end
end)
