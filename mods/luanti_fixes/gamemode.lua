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

-- Gameplay commands that Mineclonia gates with "server" (a maintenance privilege) need Creative mode instead, so Creative/Survival decides who may use them
-- and "server" stays an admin privilege. Maintenance commands (shutdown, set, clearobjects, deleteblocks, emergeblocks, fixlight, remove_player, auth_reload, stop) keep "server".
local GAMEPLAY = { "gamemode", "xp", "kill", "effect", "playsound", "gamerule", "tick", "attach_elytra", "bonus_chest", "create_old_map", "explorer_map",
	"explorer_map_item", "scale_map", "spawn_cycle", "spawn_patrol_now", "mobpathfind", "awpl", "dungeon", "bees_hive", "bees_in", "bees_out", "bees_why" }

core.register_on_mods_loaded(function()
	for _, cmd in ipairs(GAMEPLAY) do
		local def = core.registered_chatcommands[cmd]
		if def then
			local original = def.func
			def.privs = {}
			def.func = function(caller, param)
				if cmd ~= "gamemode" and not core.is_creative_enabled(caller) then
					return false, "This command needs Creative mode."
				end
				if cmd == "gamemode" then
					-- changing another player's mode stays an admin job; the answer for a creative world no longer claims the mode is locked
					local target = param:split(" ")[2]
					if target and target ~= caller and not core.check_player_privs(caller, { server = true }) then
						return false, "Changing another player's game mode needs the server privilege."
					end
				end
				return original(caller, param)
			end
		end
	end
	local gm = core.registered_chatcommands["gamemode"]
	if gm then
		-- /gamemode must work from Survival too (it is how you get back): only the "creative needed" rule above would block it, so open it up again
		local inner = gm.func
		gm.func = function(caller, param)
			local mode = param:split(" ")[1]
			local target = param:split(" ")[2]
			if locked() and (mode == "creative" or mode == "c" or mode == "1") and (not target or target == caller) then
				return false, "This world is " .. world_mode() .. ": the game mode cannot be changed to Creative."
			end
			if (not target or target == caller) and (mode == "survival" or mode == "s" or mode == "0" or mode == "creative" or mode == "c" or mode == "1") then
				local player = core.get_player_by_name(caller)
				local m = ({ s = "survival", ["0"] = "survival", c = "creative", ["1"] = "creative" })[mode] or mode
				mcl_gamemode.set_gamemode(player, m)
				return true, "Gamemode for player " .. caller .. ": " .. mcl_gamemode.get_gamemode(player)
			end
			return inner(caller, param)
		end
	end
end)

-- /grant, /grantme, /revoke and /revokeme may not touch the privileges a game mode controls; Creative/Survival (/gamemode, HQ) is the only way to change them.
-- A list that names one of them is refused as a whole; "all" is rewritten to every registered privilege except those.
local managed = {}
for _, p in ipairs(PRESET) do managed[p] = true end

local function rewrite_privs(list)
	local names = {}
	for p in list:gmatch("[^,%s]+") do names[#names + 1] = p end
	if #names == 1 and names[1] == "all" then
		local keep = {}
		for p in pairs(core.registered_privileges) do if not managed[p] then keep[#keep + 1] = p end end
		table.sort(keep)
		return table.concat(keep, ",")
	end
	for _, p in ipairs(names) do
		if managed[p] then
			return nil, p .. " is controlled by the game mode (Creative/Survival). Change the mode with /gamemode or the HQ screen."
		end
	end
	return list
end

core.register_on_mods_loaded(function()
	for _, cmd in ipairs({ "grant", "revoke", "grantme", "revokeme" }) do
		local def = core.registered_chatcommands[cmd]
		if def then
			local original = def.func
			local with_target = (cmd == "grant" or cmd == "revoke")
			def.func = function(caller, param)
				local target, list = "", param
				if with_target then target, list = param:match("^(%S+)%s+(.+)$") end
				if not list then return original(caller, param) end
				local new, err = rewrite_privs(list)
				if not new then return false, err end
				return original(caller, with_target and (target .. " " .. new) or new)
			end
		end
	end
end)
