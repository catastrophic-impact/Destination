-- Skindependence: players see each other's OWN skin and cape, chosen in the in-game screen (/skindependence).
-- Flow: the screen is a client mod (clientmods/skindependence): it lists the skins and capes the player put into the launcher's folders and,
-- on Apply, sends the choice over the mod channel "skindependence" ("SD1:<model>:<base64 png>" skin, "SD2:<base64 png>" cape, "...:none" = back to
-- the game's own). Here the server checks the image (own PNG reader, exactly 64x64 or 64x32 for skins and 64x32 for capes, size limits),
-- re-encodes it (nothing of the sender's file is passed on), names it by its content and sends it to every player as TEMPORARY media: ephemeral
-- (the server forgets the file after delivery) and client_cache = false (clients do not save it on disk). Nothing is stored between sessions;
-- the client sends its choice again at every join.
-- Mineclonia's own skin creator (/skin, mcl_skins) stays: it is the "game skin" a player has when no custom skin is chosen.
-- Needs server setting enable_mod_channels = true (the launcher sets it) and a client with client modding on. Always on (not switchable).
local modpath = core.get_modpath("skindependence")
local png = dofile(modpath .. "/png.lua")
local legacy_to_64 = dofile(modpath .. "/legacy.lua")
skindependence = { custom = {}, capes = {}, delivered = {}, png = png }

local S = core.get_translator("skindependence")
local CHANNEL = "skindependence"
local MAX_B64 = 40000       -- characters in a message
local MIN_INTERVAL = 1.5    -- seconds between two images of the same kind (skin, cape) accepted from one player
local BURST_MAX, BURST_SECONDS = 8, 2 -- messages of any kind accepted from one player per window (a join sends a skin and a cape at once)
local MAX_TRIES = 40        -- delivery attempts per queue entry (a name still in flight is retried)
-- Our own player models (tools/make_skin_model.py): Mineclonia's models with a 64x64 skin (own left arm/leg, jacket/sleeve/pants layers).
local MODEL_WIDE, MODEL_SLIM = "skindependence_character.b3d", "skindependence_character_slim.b3d"
for ours, theirs in pairs({ [MODEL_WIDE] = "mcl_armor_character.b3d", [MODEL_SLIM] = "mcl_armor_character_female.b3d" }) do
	mcl_player.player_register_model(ours, table.copy(mcl_player.registered_player_models[theirs]))
end

local skins, capes = skindependence.custom, skindependence.capes   -- player name -> { file, data (png), model (skins), ready }
local by_kind = { skin = skins, cape = capes }
local last_accept = {}                 -- player name -> { skin = time, cape = time }
local bursts = {}                      -- player name -> { window start, messages in it }
local inflight = {}                    -- file name -> true while its delivery callbacks are pending
local queue = {}                       -- { kind, file, data, to (player name or nil = everyone), owner, tries }

local function log(s) core.log("action", "[skindependence] " .. s) end

-- Showing ---------------------------------------------------------------------------------------------------------------------
-- The cape is part of the player model: a box on the model's own "Cape" bone (hinged at the shoulders, clear of chest and leg armor) that
-- uses the third texture slot. The server swings the bone with the player's movement (see swing below), so it hangs flush when standing
-- and streams back when walking, running or falling. Models: tools/make_skin_model.py --live-cape. Test rig: tests/cape_swing_shots.
-- Players on the game's own skin switch to a copy of Mineclonia's model with the same bones (skindependence_game*.b3d) while a cape is on.
local GAME_CAPE = { ["mcl_armor_character.b3d"] = "skindependence_game.b3d", ["mcl_armor_character_female.b3d"] = "skindependence_game_female.b3d" }
for ours, theirs in pairs({ ["skindependence_game.b3d"] = "mcl_armor_character.b3d", ["skindependence_game_female.b3d"] = "mcl_armor_character_female.b3d" }) do
	mcl_player.player_register_model(ours, table.copy(mcl_player.registered_player_models[theirs]))
end
local BACK_TO_GAME = { ["skindependence_game.b3d"] = true, ["skindependence_game_female.b3d"] = true }

local function set_cape_texture(owner, file)
	local pl = core.get_player_by_name(owner)
	local st = pl and mcl_player.players[pl]
	if not st or st.textures[3] == file then return end
	st.textures[3] = file
	mcl_player.player_set_skin(pl, st.textures[1])   -- sends the whole texture list again
end

local function remove_cape(owner)
	local pl = core.get_player_by_name(owner)
	capes[owner] = nil
	if not pl then return end
	set_cape_texture(owner, "blank.png")
	local st = mcl_player.players[pl]
	if st and BACK_TO_GAME[st.model] then mcl_skins.update_player_skin(pl) end   -- the game's own model again
end

local function apply_cape(owner)
	local c = capes[owner]
	local player = core.get_player_by_name(owner)
	if not (c and c.ready and player) then return end
	local st = mcl_player.players[player]
	if not st then return end
	if GAME_CAPE[st.model] then mcl_player.player_set_model(player, GAME_CAPE[st.model]) end   -- no custom skin: swap to the cape-capable copy
	set_cape_texture(owner, c.file)
end

-- Movement -> cape angle (degrees about the hinge, negative = streams out behind). Sent only when it changes by a step.
local STEP, last_angle = 3, {}
local function cape_angle(player)
	local v = player:get_velocity()
	local s = math.sqrt(v.x * v.x + v.z * v.z)
	local a = s < 0.3 and 0 or (3 + s * 3.5)
	if v.y < -3 then a = a + math.min(-v.y - 3, 15) * 1.5 end   -- falling: the cape lifts
	return -math.min(a, 55)
end
local swing_timer = 0
core.register_globalstep(function(dtime)
	swing_timer = swing_timer + dtime
	if swing_timer < 0.1 then return end
	swing_timer = 0
	for owner, c in pairs(capes) do
		local player = c.ready and core.get_player_by_name(owner)
		if player then
			local a = math.floor(cape_angle(player) / STEP + 0.5) * STEP
			if last_angle[owner] ~= a then
				last_angle[owner] = a
				player:set_bone_override("Cape", { rotation = { vec = vector.new(math.rad(a), 0, 0), absolute = false, interpolation = 0.2 } })
			end
		end
	end
end)

local function apply_skin(owner)
	local c = skins[owner]
	local player = core.get_player_by_name(owner)
	if c and c.ready and player then
		mcl_player.player_set_model(player, c.model == "slim" and MODEL_SLIM or MODEL_WIDE)
		mcl_player.player_set_skin(player, c.file) -- the whole 64x64 image (old 64x32 skins were made 64x64 by skindependence.clean)
	end
end

-- Back to the game's own skin (Mineclonia's creator), model included.
local function clear_skin(owner)
	skins[owner] = nil
	local player = core.get_player_by_name(owner)
	if player then mcl_skins.update_player_skin(player) end
end

function skindependence.clean(data, kind)
	local w, h, rgba = png.decode(data)
	if not w then return nil, h end
	if kind == "cape" then
		if w ~= 64 or h ~= 32 then return nil, "a cape must be 64x32 pixels" end
	elseif w ~= 64 or (h ~= 64 and h ~= 32) then return nil, "a skin must be 64x64 or 64x32 pixels" end
	if kind ~= "cape" and h == 32 then rgba, h = legacy_to_64(rgba), 64 end
	return core.encode_png(w, h, rgba)
end

-- Delivery queue ------------------------------------------------------------------------------------------------------------
local function enqueue(entry) queue[#queue + 1] = entry; entry.tries = 0 end

local function done(entry)
	-- the media is on the viewers' clients: show it (this also re-sends the player object, so viewers that joined just now refresh it)
	if entry.kind == "cape" then apply_cape(entry.owner) else apply_skin(entry.owner) end
end

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 0.4 or #queue == 0 then return end
	timer = 0
	for i = #queue, 1, -1 do
		local e = queue[i]
		local owner = by_kind[e.kind][e.owner]
		if not owner or owner.file ~= e.file or (e.to and not core.get_player_by_name(e.to)) then
			table.remove(queue, i)  -- the owner left or changed it, or the viewer left
		elseif not inflight[e.file] then
			local pending = 0
			for _ in pairs(e.to and { e.to } or core.get_connected_players()) do pending = pending + 1 end
			local finished = false
			local function finish()
				if finished then return end
				finished = true
				inflight[e.file] = nil
				done(e)
			end
			local ok = core.dynamic_add_media({ filename = e.file, filedata = e.data, to_player = e.to, ephemeral = true, client_cache = false }, function(pname)
				skindependence.delivered[e.file] = skindependence.delivered[e.file] or {}
				skindependence.delivered[e.file][pname] = true
				pending = pending - 1
				if pending <= 0 then finish() end
			end)
			if ok then
				inflight[e.file] = true
				table.remove(queue, i)
				-- a viewer that never answers (not fully joined yet) must not block the name or the image forever
				core.after(10, finish)
			else
				e.tries = e.tries + 1
				if e.tries >= MAX_TRIES then table.remove(queue, i); log("gave up delivering " .. e.file) end
			end
		end
	end
end)

-- Receiving ------------------------------------------------------------------------------------------------------------------
local channel = core.mod_channel_join(CHANNEL)

-- A player asks to use the game's own skin (also when they open Mineclonia's skin creator).
function skindependence.use_game_skin(name)
	if skins[name] then clear_skin(name) end
	if channel then channel:send_all("CLEARED:" .. name) end
end

local function accept(name, kind, b64, model)
	local raw = core.decode_base64(b64)
	if not raw then return false, "bad encoding" end
	local clean, why = skindependence.clean(raw, kind)
	if not clean then return false, why end
	local file = "sd_" .. (kind == "cape" and "cape_" or "") .. core.sha1(clean):sub(1, 20) .. ".png"
	local cur = by_kind[kind][name]
	if cur and cur.file == file and (kind == "cape" or cur.model == model) then log(name .. " sent the " .. kind .. " it already uses (" .. file .. ")") return true, "same" end
	if cur and cur.file == file then cur.model = model; apply_skin(name); return true end -- same image, other arms
	if cur then skindependence.delivered[cur.file] = nil end -- the replaced image: do not keep its record
	by_kind[kind][name] = { file = file, data = clean, model = model, ready = true }
	enqueue({ kind = kind, file = file, data = clean, to = nil, owner = name })
	log(name .. " uses " .. kind .. " " .. file)
	return true
end

function skindependence.submit(name, message)
	if #message > MAX_B64 + 20 then return false, "message too long" end
	local now = core.get_us_time() / 1e6
	local b = bursts[name]
	if not b or now - b[1] >= BURST_SECONDS then b = { now, 0 }; bursts[name] = b end
	b[2] = b[2] + 1
	if b[2] > BURST_MAX then return false, "too many messages" end
	if message == "GAMEEDIT" then
		skindependence.use_game_skin(name)
		local player = core.get_player_by_name(name)
		if player then mcl_skins.show_formspec(player) end
		return true
	end
	local kind, rest = message:match("^SD([12]):(.*)$")
	if not kind then return false, "unknown message" end
	if rest == "none" then
		if kind == "1" then clear_skin(name) else remove_cape(name) end
		return true
	end
	local model, b64
	if kind == "1" then model, b64 = rest:match("^(%a+):([%w%+/=]+)$") else b64 = rest:match("^([%w%+/=]+)$") end
	if not b64 then return false, "unknown message" end
	local what = kind == "1" and "skin" or "cape"
	local last = last_accept[name] or {}
	last_accept[name] = last
	if last[what] and now - last[what] < MIN_INTERVAL then return false, "too fast" end
	last[what] = now
	return accept(name, what, b64, model == "slim" and "slim" or "wide")
end

core.register_on_modchannel_message(function(channel_name, sender, message)
	if channel_name ~= CHANNEL or sender == "" then return end
	-- data from another player: whatever goes wrong inside must never become a server error
	local called, ok, why = pcall(skindependence.submit, sender, message)
	if not called then log("error while checking a message from " .. sender .. ": " .. tostring(ok)) return end
	if not ok then log("refused a message from " .. sender .. ": " .. tostring(why)) end
end)

-- A player who joins gets the skins and capes of everyone already here (their own client sends theirs by itself).
core.register_on_joinplayer(function(player)
	local joiner = player:get_player_name()
	for kind, list in pairs(by_kind) do
		for owner, c in pairs(list) do
			if owner ~= joiner and c.ready then enqueue({ kind = kind, file = c.file, data = c.data, to = joiner, owner = owner }) end
		end
	end
end)

core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	remove_cape(name)
	for _, list in pairs(by_kind) do local c = list[name]; if c then skindependence.delivered[c.file] = nil end end -- do not grow forever
	skins[name], capes[name], last_angle[name] = nil, nil, nil   -- nothing is kept for later: a rejoin sends it again
	last_accept[name], bursts[name] = nil, nil
end)

-- A cape lost to a death or a model change comes back (checked every 3 s; apply_cape does nothing when all is in place).
local cape_timer = 0
core.register_globalstep(function(dtime)
	cape_timer = cape_timer + dtime
	if cape_timer < 3 then return end
	cape_timer = 0
	for owner, c in pairs(capes) do if c.ready then apply_cape(owner) end end
end)

function skindependence.state() local n = 0 for _ in pairs(inflight) do n = n + 1 end return #queue, n end

-- Mineclonia -----------------------------------------------------------------------------------------------------------------
-- Its own skin creator is the "game skin": it sets the skin on join and whenever the player edits it. Ours goes on top while one is chosen.
local orig_update = mcl_skins.update_player_skin
function mcl_skins.update_player_skin(player)
	orig_update(player)
	apply_skin(player:get_player_name())
	apply_cape(player:get_player_name())
end
-- Opening the creator (/skin) means the player wants to work on the game skin: switch to it, so the edits are visible.
local orig_show = mcl_skins.show_formspec
function mcl_skins.show_formspec(player)
	if player then skindependence.use_game_skin(player:get_player_name()) end
	return orig_show(player)
end

core.register_chatcommand("skindependence", {
	description = S("Open the skin and cape screen"),
	func = function(name)
		channel:send_all("OPEN:" .. name)
		return true, S("Opening the skin screen (it needs the Destination engine; otherwise type /skin for the game's own skin creator).")
	end,
})

if core.get_modpath("hq") then
	hq.register_shortcut({ id = "skindependence", name = "Skins", command = "skindependence", icon = "mcl_mobitems:leather", short = "SK" })
end

skindependence._apply_cape, skindependence._remove_cape = function(n) return apply_cape(n) end, function(n) return remove_cape(n) end   -- for tests
