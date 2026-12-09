-- lt shots dark_shots: open = night at 3 sky values (now, 0.10, 0.02); cave = tunnel, current and stronger fade; tunnel = curve test
local function log(s) core.log("action", "[DARK_SHOTS] " .. s) end
local ENV = core.settings:get("dark_env") or "open" -- lt shots has no --conf: edit this default
local function curve(g) local t = {} for i = 0, 15 do t[i + 1] = math.floor(255 * (i / 15) ^ g + 0.5) end return t end
-- the engine's default curve (src/light.cpp, alpha 0, beta 1.5, boost 0.2/0.5/0.2, gamma 1) rebuilt, then levels below KEEP faded by (i/KEEP)^p
local function default_curve()
	local t = { 0 }
	for i = 1, 14 do
		local x = i / 15
		local b = ((-0.5 * x + 1.5) * x) * x + 0.2 * math.exp(-0.5 * ((x - 0.5) / 0.2) ^ 2)
		t[i + 1] = math.min(255, math.max(0, math.floor(255 * b + 0.5)))
		if t[i + 1] <= t[i] then t[i + 1] = t[i] + 1 end
	end
	t[16] = 255
	return t
end
local function faded(keep, pw)
	local t = default_curve()
	for i = 1, keep - 1 do t[i + 1] = math.floor(t[i + 1] * (i / keep) ^ pw + 0.5) end
	for i = 1, 15 do if t[i + 1] < t[i] then t[i + 1] = t[i] end end
	return t
end
-- { name, curve, forced day/night ratio }
local LEVELS = { { "night_now", faded(4, 3), 0.30 }, { "night_010", faded(4, 3), 0.10 }, { "night_002", faded(4, 3), 0.02 } }
if ENV == "cave" then LEVELS = { { "now", faded(4, 3) }, { "stronger", faded(7, 3) } } end
if ENV == "tunnel" then LEVELS = { { "default", {} }, { "dark", curve(1.8) }, { "black", curve(3.2) } } end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(ENV == "cave" and 0.5 or 0.0) -- noon for the cave, midnight otherwise
		local b = vector.round(p:get_pos())
		core.load_area(vector.offset(b, -8, -4, -2), vector.offset(b, 8, 8, 34))
		local function N(x, y, z, name) core.set_node(vector.new(b.x + x, b.y + y, b.z + z), { name = name }) end
		for x = -8, 8 do for z = -2, 34 do for y = -1, 6 do N(x, y, z, y == -1 and "mcl_core:stone" or "air") end end end
		if ENV == "cave" then -- a long stone tunnel open to the sky at z=0 (daylight spills in and fades), closed at z=30, a torch at z=24
			for x = -4, 4 do for z = 0, 30 do for y = 0, 4 do
				if x == -4 or x == 4 or y == 4 or z == 30 then N(x, y, z, "mcl_core:stone") end
			end end end
			N(0, 0, 24, "mcl_torches:torch")
		elseif ENV == "tunnel" then
			for x = -4, 4 do for z = 0, 18 do for y = 0, 4 do
				if x == -4 or x == 4 or y == 4 or z == 18 or z == 0 then N(x, y, z, "mcl_core:stone") end
			end end end
			for x = -1, 1 do for y = 0, 2 do N(x, y, 0, "air") end end
			N(0, 0, 14, "mcl_torches:torch")
		else
			for _, d in ipairs({ { -3, 6 }, { 3, 9 }, { -2, 13 }, { 4, 16 } }) do for y = 0, 2 do N(d[1], y, d[2], "mcl_core:stone") end end
			N(0, 0, 24, "mcl_torches:torch") -- far away: the foreground has sky light only
		end
		p:set_pos(vector.new(b.x, b.y, b.z + (ENV == "cave" and 4 or 2))); p:set_look_horizontal(0); p:set_look_vertical(0)
		log("default light_curve entries: " .. #((p:get_lighting().static or {}).light_curve or {}))
		local forced
		local mt = getmetatable(p)
		local index = type(mt.__index) == "table" and mt.__index or mt
		local set_ratio = index.override_day_night_ratio
		index.override_day_night_ratio = function(self, arg) return set_ratio(self, forced or arg) end
		local i = 0
		local function nxt()
			i = i + 1
			local lv = LEVELS[i]
			if not lv then log("SHOTS_DONE"); return core.request_shutdown("done") end
			p:set_lighting({ static = { light_curve = lv[2] } })
			forced = lv[3]
			p:override_day_night_ratio(lv[3])
			core.after(4, function()
				log("SHOT_READY dark_" .. ENV .. "_" .. lv[1])
				core.after(11, nxt)
			end)
		end
		nxt()
	end)
end)
