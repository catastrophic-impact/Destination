-- Darkness (user 2026-12-08): where no real light reaches (caves) it is extremely dark; torches and normal light are not dimmed,
-- and moonlit open ground stays as readable as the engine default.
-- 1) Per-player static light curve (Luanti 5.18+): the engine's default curve, with levels 1-3 faded by (level/4)^3 (level 0 is black already).
--    Daylight spill into a cave drops below 4 about 11 blocks in; torches (14) and everything from level 4 up are the default.
-- 2) Natural night open-air light is level 2, which the fade would black out, so at night the sky light is lifted to a day/night
--    ratio of 0.3 (about level 4). Mineclonia sets the ratio itself (weather, night vision, darkness effect, End): the ObjectRef
--    method is wrapped so that only a plain "natural" request (nil) at night is lifted; explicit values pass unchanged.
-- Pictures: tests/dark_shots (cave noon, open night). Wraps are listed in patches/MINECLONIA_CHANGES.md.
local KEEP, POW, NIGHT_RATIO = 4, 3, 0.3

local function curve()
	-- engine default (src/light.cpp: lighting_alpha 0, beta 1.5, boost 0.2 / 0.5 / 0.2, gamma 1), then the fade
	local t = { 0 }
	for i = 1, 14 do
		local x = i / 15
		local b = ((-0.5 * x + 1.5) * x) * x + 0.2 * math.exp(-0.5 * ((x - 0.5) / 0.2) ^ 2)
		t[i + 1] = math.min(254, math.max(0, math.floor(255 * b + 0.5)))
		if t[i + 1] <= t[i] then t[i + 1] = t[i] + 1 end
	end
	t[16] = 255
	for i = 1, KEEP - 1 do t[i + 1] = math.floor(t[i + 1] * (i / KEEP) ^ POW + 0.5) end
	for i = 1, 15 do if t[i + 1] < t[i] then t[i + 1] = t[i] end end
	return t
end
immersive_survival.light_curve = curve

core.register_on_joinplayer(function(player)
	player:set_lighting({ static = { light_curve = curve() } })
end)

-- the ratio wrap
local intended = {} -- player name -> { what the game asked for } (nil = natural); ObjectRef userdata differ per call, so the name is the key
local orig
local function effective(arg)
	if arg ~= nil then return arg end
	local natural = core.time_to_day_night_ratio(core.get_timeofday())
	if natural < NIGHT_RATIO then return NIGHT_RATIO end
	return nil
end
local function install(player)
	if orig then return end
	local mt = getmetatable(player)
	local index = type(mt.__index) == "table" and mt.__index or mt
	orig = index.override_day_night_ratio
	index.override_day_night_ratio = function(self, arg)
		if self.is_player and self:is_player() then intended[self:get_player_name()] = { arg } return orig(self, effective(arg)) end
		return orig(self, arg)
	end
end
core.register_on_joinplayer(install)
core.register_on_leaveplayer(function(p) intended[p:get_player_name()] = nil end)
local acc = 0
core.register_globalstep(function(dtime)
	acc = acc + dtime
	if acc < 1 then return end
	acc = 0
	for _, p in ipairs(core.get_connected_players()) do
		local want = effective((intended[p:get_player_name()] or {})[1])
		if p:get_day_night_ratio() ~= want then orig(p, want) end
	end
end)
