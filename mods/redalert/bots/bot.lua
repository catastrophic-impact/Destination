-- The bot: one red cart type shown as the robot (look.lua). The item in its tool slot decides the job (B.add_job, one file per job);
-- empty it is the loot bot. The item is only looked at: it never changes, wears or gets used up. The bot runs on its cart battery.
local B = ...
local S = B.S
local jobs = {}
-- like the working bots it does nothing until it has stopped at a powered Station Rail once
local loot = { id = "loot", name = S("Loot"), work = function(e, dtime)
	if e._redalert_found then return redalert.cart_loot(e, dtime) end
	return false
end }
function B.add_job(job) jobs[#jobs + 1] = job; jobs[job.id] = job end

local function job_for(item) -- the job a game item gives, or nil
	if not item:find("^mcl_") then return end
	for _, job in ipairs(jobs) do if job.accepts(item) then return job end end
end
function B.job(e)
	local st = redalert.cart_tool(e, "tool")
	return st and job_for(st:get_name()) or loot
end

-- the item was swapped: end what the old job was doing, ride on if it stood still for it
local function leave(e, old)
	local doing = e._redalert_job
	if old.interrupt then old.interrupt(e) end
	e._redalert_job, e._redalert_home, e._redalert_cell, e._ra_target = nil, nil, nil, nil
	if doing and doing.dir and vector.length(e.object:get_velocity()) < 0.1 then redalert.cart_drive_on(e, doing.dir) end
end

local function work(e, dtime)
	local job = B.job(e)
	if e._ra_kind ~= job.id then
		if e._ra_kind then leave(e, jobs[e._ra_kind] or loot) end
		e._ra_kind = job.id
	end
	if (e._redalert_cap or 0) > 0 and (e._redalert_charge or 0) <= 0 then -- out of power: no work, it crawls
		if job.suspend then job.suspend(e) end
		B.drive(e, dtime)
		return false
	end
	local busy = job.work(e, dtime)
	if busy then return true end
	return B.drive(e, dtime) == true -- true while it slows down for a stop rail (motor off)
end

local function owner(e) return (e._redalert_opts or {}).owner end
-- A bot belongs to whoever set it down (boss; admins count). "Friendly to all players": anyone may use it and it never shoots a player.
-- Until the owner ticks or unticks it, an armed bot is not friendly and the others are.
local function boss(e, player)
	return not owner(e) or owner(e) == player:get_player_name() or core.check_player_privs(player, "protection_bypass")
end
local function friendly(e)
	local f = (e._redalert_opts or {}).friendly
	if f == nil then return B.job(e).id ~= "sentry" end
	return f
end
local function may(e, player) return friendly(e) or boss(e, player) end
B.boss, B.friendly, B.may = boss, friendly, may

local function window(e, player)
	if not player or not player:is_player() or not redalert.cart_slots_inv(e) then return end
	local pname = player:get_player_name()
	if not may(e, player) then core.chat_send_player(pname, S("This one belongs to @1.", owner(e) or "?")); return end
	local job = B.job(e)
	if job.id == "sentry" then return B.show_sentry_window(e, player) end
	B.sentry_open[pname] = nil
	local F, bg = core.formspec_escape, mcl_formspec.get_itemslot_bg
	local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(core.colorize("#313131", text)) .. "]" end
	local list = "list[detached:" .. redalert.cart_slots_name(e) .. ";"
	local fs = label(1.5, 0.5, S("Tool")) .. list .. "tool;1.5,0.9;1,1;]" .. bg(1.5, 0.9, 1, 1)
	if job.track then fs = fs .. label(3, 0.5, S("Track")) .. list .. "track;3,0.9;1,1;]" .. bg(3, 0.9, 1, 1) end
	if job.check then
		fs = fs .. "checkbox[" .. (job.track and "2.5,2.05" or "3,0.9") .. ";" .. job.check.key .. ";" .. F(job.check.label) .. ";"
			.. tostring((e._redalert_opts or {})[job.check.key] == true) .. "]"
	end
	if boss(e, player) then fs = fs .. "checkbox[5,-0.15;friendly;" .. F(S("Friendly to all players")) .. ";" .. tostring(friendly(e)) .. "]" end
	fs = fs .. "hypertext[6.2,0.45;2.7,1.5;status;" .. F("<global color=" .. (mcl_formspec.label_color or "#FFFFFF") .. ">" .. S("Status") .. ": " .. B.status(e)) .. "]"
	redalert.cart_form(e, player, S("@1: @2", S("Bot"), job.name), fs)
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if type(formname) ~= "string" or formname:sub(1, 11) ~= "entity_inv_" then return end
	local e = mcl_entity_invs.get_entity_by_invname(formname)
	local spec = e and redalert.carts[e.name]
	if not (spec and spec.entity == B.ENTITY and redalert.cart_near(e, player)) then return end
	if fields.friendly ~= nil and boss(e, player) then
		e._redalert_opts = e._redalert_opts or {}
		e._redalert_opts.friendly = fields.friendly == "true"
	end
	local check = B.job(e).check
	if not may(e, player) then return end
	if check and fields[check.key] ~= nil then
		e._redalert_opts = e._redalert_opts or {}
		e._redalert_opts[check.key] = fields[check.key] == "true"
		if B.job(e).restart then B.job(e).restart(e) end
	end
end)

-- at a powered Station Rail it empties its storage into the chests (and barrels) beside the rail, keeping what hoppers leave it
local BESIDE = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local function unload(pos, e, keep)
	local cargo, moved
	for _, d in ipairs(BESIDE) do
		local p = vector.add(pos, d)
		local kind = core.get_item_group(core.get_node(p).name, "container")
		if kind >= 2 and kind <= 6 and not core.is_protected(p, "") then
			local chest = core.get_meta(p):get_inventory()
			cargo = cargo or mcl_entity_invs.load_inv(e, e._inv_size)
			local held = 0
			for i = 1, cargo:get_size("main") do
				local stack = cargo:get_stack("main", i)
				local name = stack:get_name()
				local stays = 0
				if core.get_item_group(name, keep.group) > 0 then
					stays = math.min(stack:get_count(), keep.count - held)
					held = held + stays
				end
				-- a shulker box does not go into a shulker box
				if not stack:is_empty() and stack:get_count() > stays and not (kind == 3 and core.get_item_group(name, "shulker_box") > 0) then
					local out = stack:take_item(stack:get_count() - stays)
					local left = chest:add_item("main", out)
					if left:get_count() < out:get_count() then moved = true end
					stack:add_item(left)
					cargo:set_stack("main", i, stack)
				end
			end
		end
	end
	if moved then mcl_entity_invs.save_inv(e) end
end

local keep = { group = "sapling", count = 16 }
local spec = {
	id = "bot", item = "redalert:bot",
	description = S("Bot"),
	tt_help = S("Rides the rails. What it does depends on the tool you give it"),
	longdesc = S("A hovering robot that rides the rails and works. Built at the Bot Station. Set it on a rail, right-click it and give it a cart battery. What it does depends on the one item in its tool slot: nothing = it picks up items within 2 blocks of the track; an axe = it chops natural trees beside the track and replants them; a hoe = it harvests and replants crops beside the track (and tills, if ticked); a pickaxe and rails = it digs a tunnel at the end of its track; a bow or crossbow = it shoots energy bolts at what is on its attack list, without arrows. The item is never changed or worn. Bots other than the sentry do nothing until they have stopped at a powered Station Rail once; it also charges them. There they empty their storage into hoppers and into chests beside the rail, keeping up to 16 saplings. Whoever set it down owns it and can tick Friendly to all players: then anyone may use it and it never shoots a player. An armed bot starts not friendly (only its owner opens or takes it back), the others start friendly. Sneak and punch to pick it up."),
	image = "redalert_bot_item.png",
	textures = { "redalert_bot.png" },
	look = B.look,
	slots = 27,
	tools = {
		{ list = "tool", accepts = function(item) return job_for(item) ~= nil end },
		{ list = "track", size = 1, accepts = function(item) return item == "mcl_minecarts:rail" end },
	},
	keep = keep,
	work = work,
	interrupt = function(e) local job = B.job(e); if job.interrupt then job.interrupt(e) end end,
	look_at = function(e) local job = B.job(e); return job.look_at and job.look_at(e) end,
	swings = function(e) return B.job(e).swings end,
	aims = function(e) local job = B.job(e); return job.aims and job.aims(e) end,
	lines = function(e) return { S("Job: @1", B.job(e).name), S("Status: @1", B.status(e)) } end,
	may = may,
	on_placed = function(e, placer)
		e._redalert_opts = e._redalert_opts or {}
		if placer and placer:is_player() then e._redalert_opts.owner = placer:get_player_name() end
		B.targets(e)
	end,
	window = window,
	on_slots = function(e, player)
		local job = B.job(e)
		if job.restart then job.restart(e) end
		if player then window(e, player) end
	end,
	at_station = function(pos, e) unload(pos, e, keep) end,
}
redalert.register_cart(spec)
B.ENTITY = spec.entity
B.bots[1] = { name = spec.description, item = spec.item }
