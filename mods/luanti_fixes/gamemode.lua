-- Per-player game mode in worlds with Creative switched on.
-- Mineclonia: core.is_creative_enabled(name) is true for everybody when the world is creative (the setting wins), so /gamemode survival and HQ's
-- Creative button changed nothing there. Here an explicit per-player game mode (meta "gamemode", written by mcl_gamemode.set_gamemode) wins over the world:
--   "creative" -> creative, "survival" -> survival, nothing stored -> the world default (creative world = creative).
-- Calls without a player (name nil or "": explosions, fire, arrows, villages, hudbars...) keep asking the world default.
local previous = core.is_creative_enabled

-- The world's game mode, chosen when the world was made (launcher: world.mt game_mode = creative|survival|hardcore) and never changed.
-- Survival and Hardcore worlds are locked: nobody can switch to Creative. A world without the key (older worlds) is Creative when its
-- creative_mode setting is on, else Survival.
local function read_explicit_mode()
	local f = io.open(core.get_worldpath() .. "/world.mt", "r")
	local text = f and f:read("*a") or ""
	if f then f:close() end
	local mode = text:match("\ngame_mode%s*=%s*(%a+)") or text:match("^game_mode%s*=%s*(%a+)")
	if mode == "creative" or mode == "survival" or mode == "hardcore" then return mode end
end
local explicit_mode = read_explicit_mode()
-- (looked up when asked, not at load: the engine applies the world's creative_mode setting only after the mods are loaded)
local function world_mode()
	return explicit_mode or (previous("") and "creative" or "survival")
end
local function locked() return world_mode() ~= "creative" end

function core.is_creative_enabled(name)
	if locked() then return false end
	if type(name) == "string" and name ~= "" then
		local player = core.get_player_by_name(name)
		if player then
			local mode = player:get_meta():get_string("gamemode")
			if mode == "creative" then return true end
			if mode == "survival" then return false end
		end
	end
	return previous(name)
end

-- Creative mode also sets these privileges (Survival removes them). Everything else is untouched: interact, shout, basic_privs, privs stay on,
-- and server, ban, kick, password, rollback, announce, help_reveal, protection_bypass, liquid are admin privileges that no game mode changes.
local PRESET = { "fly", "fast", "noclip", "teleport", "bring", "give", "maphack", "settime", "weather_manager", "debug" }

luanti_fixes = luanti_fixes or {}
luanti_fixes.gamemode = { preset = PRESET, world_mode = world_mode, locked = locked }  -- both are functions

-- Survival and Hardcore worlds never allow Creative: every way in (/gamemode, HQ, stored player data) goes through this.
local set_gamemode = mcl_gamemode.set_gamemode
function mcl_gamemode.set_gamemode(player, mode)
	if locked() and mode == "creative" then return false end
	return set_gamemode(player, mode)
end

function luanti_fixes.gamemode.apply_preset(player, mode)
	local name = player:get_player_name()
	local privs = core.get_player_privs(name)
	local on = (mode == "creative") or nil
	for _, p in ipairs(PRESET) do privs[p] = on end
	core.set_player_privs(name, privs)
end

-- "creative", "survival", or "custom" when the player's privileges no longer match their mode's preset (someone used /grant or /revoke).
function luanti_fixes.gamemode.label(player)
	local mode = mcl_gamemode.get_gamemode(player)
	local privs = core.get_player_privs(player:get_player_name())
	for _, p in ipairs(PRESET) do
		if (privs[p] == true) ~= (mode == "creative") then return "custom", mode end
	end
	return mode, mode
end

mcl_gamemode.register_on_gamemode_change(function(player, _, mode)
	luanti_fixes.gamemode.apply_preset(player, mode)
end)

-- A new player starts in the world's mode (Creative checkbox) with the matching privileges.
core.register_on_newplayer(function(player)
	local mode = (not locked() and previous("")) and "creative" or "survival"
	player:get_meta():set_string("gamemode", mode)
	luanti_fixes.gamemode.apply_preset(player, mode)
end)

-- Singleplayer (the launcher): the world's Creative setting (the launcher's checkbox, chosen at every start) decides the mode every time you join, so the
-- checkbox and the game always agree. A mode you switch to in game lasts for the session. On a multiplayer server the stored per-player mode stays.
function luanti_fixes.gamemode.on_join(player)
	if not core.is_singleplayer() and not locked() then return end
	luanti_fixes.gamemode.stored_at_join = player:get_meta():get_string("gamemode")   -- what the last session left (test hook)
	local want = (not locked() and previous("")) and "creative" or "survival"
	if mcl_gamemode.get_gamemode(player) ~= want then
		mcl_gamemode.set_gamemode(player, want)   -- stores the mode, runs Mineclonia's change callbacks and applies the privileges
	else
		player:get_meta():set_string("gamemode", want)
		luanti_fixes.gamemode.apply_preset(player, want)
	end
end
core.register_on_joinplayer(luanti_fixes.gamemode.on_join)
