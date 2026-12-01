-- Storm Citadel lightning flashes: every 6-20 s a player inside a storm dungeon sees the whole place light up (a double flash) and hears thunder a
-- moment later. The dungeon is dark by day/night ratio 0 but every interior air node carries a day light bank of 14 (see generator night vision),
-- so a ratio of 1 for a split second lights it all up. Purely visual and audible: no damage.
function dungeoneer.storm_flash(player, hold)
	if not player or not player:is_valid() then return end
	local name = player:get_player_name()
	local hud
	local function on()
		local p = core.get_player_by_name(name)
		if not p then return end
		p:override_day_night_ratio(1)
		if not hud then hud = p:hud_add({ type = "image", position = { x = 0.5, y = 0.5 }, scale = { x = -100, y = -100 }, text = "dungeoneer_flash.png", alignment = { x = 0, y = 0 }, z_index = -400 }) end
	end
	local function off()
		local p = core.get_player_by_name(name)
		if not p then return end
		multiversatile.refresh_look(p)
		if hud then p:hud_remove(hud); hud = nil end
	end
	on()
	if hold then return end -- tests: stay lit until refresh_look
	core.after(0.12, off)
	core.after(0.3, on)
	core.after(0.38, off)
	core.after(0.9 + math.random() * 0.8, function()
		local p = core.get_player_by_name(name)
		if p then core.sound_play({ name = "lightning_thunder", gain = 1.2 }, { to_player = name }, true) end
	end)
end

local next_flash = {}
local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 1 then return end
	timer = 0
	local now = core.get_us_time() / 1e6
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		if mcl_worlds.pos_to_dimension(player:get_pos()) == "dungeon" then
			local run = dungeoneer.run_at(player:get_pos())
			if run and run.type == "storm" then
				next_flash[name] = next_flash[name] or (now + 6 + math.random() * 14)
				if now >= next_flash[name] then
					dungeoneer.storm_flash(player)
					next_flash[name] = now + 6 + math.random() * 14
				end
			else next_flash[name] = nil end
		else next_flash[name] = nil end
	end
end)
core.register_on_leaveplayer(function(player) next_flash[player:get_player_name()] = nil end)
