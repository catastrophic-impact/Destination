-- Hardcore worlds (world.mt game_mode = hardcore): a player who dies is a spectator for good, like Minecraft's Hardcore. The world itself is
-- not deleted here. Who is dead is written to <world>/hardcore_dead.json at the moment of death (a crash right after cannot undo it).
-- A spectator flies through everything, is invisible (scaled to nothing), cannot be hit or hit anything, takes no damage, no items, no experience, and no mob targets them.
local S = core.get_translator("luanti_fixes")
local gm = luanti_fixes.gamemode
local file = core.get_worldpath() .. "/hardcore_dead.json"
local dead = {}   -- name -> { x, y, z } where the player died
do
	local f = io.open(file, "r")
	local data = f and core.parse_json(f:read("*a") or "")
	if f then f:close() end
	if type(data) == "table" and type(data.dead) == "table" then dead = data.dead end
end

local function save()
	core.safe_file_write(file, core.write_json({ dead = dead }))
end

luanti_fixes.hardcore = {}
function luanti_fixes.hardcore.enabled() return gm.world_mode() == "hardcore" end
function luanti_fixes.hardcore.is_dead(name) return dead[name] ~= nil end
local function dead_player(obj)
	return obj and obj.is_player and obj:is_player() and dead[obj:get_player_name()] ~= nil and luanti_fixes.hardcore.enabled()
end

-- "Delete world" (singleplayer only): the game cannot delete the world it is running, so it writes this marker. The launcher removes the world
-- once Luanti has closed it (also at its next start); until then nobody can join it.
local marker = core.get_worldpath() .. "/hardcore_delete"
local function marked() local f = io.open(marker, "r"); if f then f:close() return true end return false end
luanti_fixes.hardcore.marked = marked
core.register_on_prejoinplayer(function()
	if luanti_fixes.hardcore.enabled() and marked() then
		return "This Hardcore world has ended and is being deleted. Start the launcher to finish."   -- plain text: the server does not translate refusals
	end
end)

local SPECTATOR_PRIVS = { fly = true, noclip = true, fast = true }

local function apply(player)
	local name = player:get_player_name()
	local privs = core.get_player_privs(name)
	for p in pairs(SPECTATOR_PRIVS) do privs[p] = true end
	privs.interact = nil   -- the engine refuses digging, placing, punching and using for a player without it
	core.set_player_privs(name, privs)
	-- (the engine always sends is_visible = true for players, so the model is scaled to nothing instead)
	player:set_properties({ visual_size = { x = 0, y = 0, z = 0 }, pointable = false, show_on_minimap = false })
	player:set_nametag_attributes({ color = { a = 0, r = 0, g = 0, b = 0 }, bgcolor = { a = 0, r = 0, g = 0, b = 0 } })
	player:set_armor_groups({ immortal = 1 })
end
luanti_fixes.hardcore.apply = apply

core.register_on_dieplayer(function(player)
	if not luanti_fixes.hardcore.enabled() then return end
	local name = player:get_player_name()
	if not dead[name] then
		local pos = player:get_pos()
		dead[name] = { x = pos.x, y = pos.y, z = pos.z }
		save()
	end
end)

-- the death screen of a Hardcore world: become a spectator (the builtin handler of this formspec respawns the player) or, in singleplayer, delete the world
local show_death_screen = core.show_death_screen
function core.show_death_screen(player, reason)
	if not luanti_fixes.hardcore.enabled() then return show_death_screen(player, reason) end
	local F = core.formspec_escape
	local solo = core.is_singleplayer()
	local fs = {
		"formspec_version[2]", "size[14.25,7.275,true]", "bgcolor[#320000b4;true]",
		"style_type[label;halign=center;valign=center]",
		"label[3.5,1.5;7.25,0.8;" .. F(S("You died")) .. "]",
		"label[1.5,2.4;11.25,0.8;" .. F(S("This is a Hardcore world.")) .. "]",
		"button_exit[4.625,3.6;5,0.8;btn_respawn;" .. F(S("Become a spectator")) .. "]",
	}
	if solo then fs[#fs + 1] = "button[4.625,4.7;5,0.8;btn_delete;" .. F(S("Delete world")) .. "]" end
	core.show_formspec(player:get_player_name(), "__builtin:death", table.concat(fs))
end

local confirm_form = "luanti_fixes:hardcore_delete"
core.register_on_player_receive_fields(function(player, formname, fields)
	if not luanti_fixes.hardcore.enabled() or not core.is_singleplayer() or player:get_hp() > 0 then return end
	local F = core.formspec_escape
	if formname == "__builtin:death" and fields.btn_delete then
		core.show_formspec(player:get_player_name(), confirm_form, table.concat({
			"formspec_version[2]", "size[14.25,7.275,true]", "bgcolor[#320000b4;true]",
			"style_type[label;halign=center;valign=center]",
			"label[1.5,1.5;11.25,0.8;" .. F(S("Delete this world for good?")) .. "]",
			"label[1.5,2.4;11.25,0.8;" .. F(S("Everything in it is lost. This cannot be undone.")) .. "]",
			"button[2.5,4;4.5,0.8;btn_back;" .. F(S("Back")) .. "]",
			"button_exit[7.25,4;4.5,0.8;btn_confirm;" .. F(S("Delete world")) .. "]",
		}))
	elseif formname == confirm_form and fields.btn_back then
		core.show_death_screen(player)
	elseif formname == confirm_form and fields.btn_confirm then
		core.safe_file_write(marker, "dead\n")
		core.log("action", "[luanti_fixes] Hardcore world marked for deletion (the launcher removes it after Luanti has closed)")
		local msg = "The Hardcore world is being deleted."
		core.kick_player(player:get_player_name(), msg)
		core.request_shutdown(msg, false, 0)
	end
end)

-- after the respawn: back where the player died (not in the void), as a spectator
core.register_on_respawnplayer(function(player)
	if dead_player(player) then
		core.after(0.2, function()
			if not player:is_valid() then return end
			local p = dead[player:get_player_name()]
			if p and p.y > -50 then player:set_pos(vector.new(p.x, p.y + 0.5, p.z)) end
			apply(player)
		end)
	end
	return false   -- the other respawn handlers (Mineclonia's spawn) still run
end)

core.register_on_joinplayer(function(player)
	if dead_player(player) and player:get_hp() > 0 then core.after(0.5, function() if player:is_valid() then apply(player) end end) end
end)

-- other mods rewrite player properties now and then (skins, respawn): look again every second
local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 1 or not next(dead) then return end
	timer = 0
	if not luanti_fixes.hardcore.enabled() then return end
	for _, player in ipairs(core.get_connected_players()) do
		if dead_player(player) and player:get_hp() > 0 and (player:get_properties().visual_size.x ~= 0 or core.check_player_privs(player, { interact = true })) then
			apply(player)
		end
	end
end)

-- no damage, however it comes (fall, drowning, hunger, mobs, lava)
mcl_damage.register_modifier(function(obj, damage)
	if dead_player(obj) then return 0 end
end, -1000)   -- Mineclonia runs the lowest priority first

-- nobody can pick up, trade or move items; nothing is picked up from the ground; no experience
core.register_allow_player_inventory_action(function(player)
	if dead_player(player) then return 0 end
end)
local item_entity = core.registered_entities["__builtin:item"]
local pickup = item_entity.pickup
item_entity.pickup = function(self, player, ...)
	if dead_player(player) then return end
	return pickup(self, player, ...)
end
local add_xp = mcl_experience.add_xp
function mcl_experience.add_xp(player, xp, ...)
	if dead_player(player) then return end
	return add_xp(player, xp, ...)
end

-- mobs never pick a spectator as a target
local is_valid_target = mcl_mobs.mob_class.is_valid_target
function mcl_mobs.mob_class:is_valid_target(obj)
	if dead_player(obj) then return false end
	return is_valid_target(self, obj)
end
