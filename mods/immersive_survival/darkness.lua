-- Darkness (user 2026-12-08): nights out in the world are near black, caves almost completely dark; torches and lamps keep their light.
-- 1) Per-player static light curve (Luanti 5.18+): the engine's default curve with the weak levels 1-6 faded by (level/7)^3, so daylight
--    reaches only a short way into a cave (level 0 is black already). This also darkens the outer rim of a torch's light.
-- 2) Open-air night brightness is the day/night ratio (torchlight is not affected by it): midnight is lowered to NIGHT_RATIO, dusk and dawn
--    fade into it. Mineclonia sets the ratio itself (rain forces at least 0.2 at night), so the ObjectRef method is wrapped: its requests
--    are capped to ours. Passed unchanged: lightning (1), night vision, the darkness effect, the Nether and the End.
-- Pictures: tests/dark_shots. Test: tests/immersive_dark. Wraps are listed in patches/MINECLONIA_CHANGES.md.
local KEEP, POW, NIGHT_RATIO = 7, 3, 0.02
immersive_survival.night_ratio = NIGHT_RATIO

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
-- what the player should see when the game asks for `arg` (nil = natural)
local function effective(player, arg)
	if arg ~= nil and arg >= 0.99 then return arg end -- lightning
	local meta = player:get_meta()
	if meta:get_int("night_vision") == 1 or meta:get_int("darkness") == 1 or meta:get_int("mcl_shepherd:special") == 1 then return arg end
	local dim = mcl_worlds and mcl_worlds.pos_to_dimension(player:get_pos())
	if dim == "nether" or dim == "end" then return arg end
	local natural = core.time_to_day_night_ratio(core.get_timeofday())
	if natural >= 0.999 then return arg end
	local midnight = core.time_to_day_night_ratio(0)
	local ours = NIGHT_RATIO + (1 - NIGHT_RATIO) * math.max(0, natural - midnight) / (1 - midnight)
	return arg and math.min(arg, ours) or ours
end
local function install(player)
	if orig then return end
	local mt = getmetatable(player)
	local index = type(mt.__index) == "table" and mt.__index or mt
	orig = index.override_day_night_ratio
	index.override_day_night_ratio = function(self, arg)
		if self.is_player and self:is_player() then intended[self:get_player_name()] = { arg } return orig(self, effective(self, arg)) end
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
		local want = effective(p, (intended[p:get_player_name()] or {})[1])
		local have = p:get_day_night_ratio()
		if (have == nil) ~= (want == nil) or (want and math.abs(have - want) > 0.002) then orig(p, want) end
	end
end)
