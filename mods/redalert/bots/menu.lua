-- The sentry bot's window: battery, the Follow and Guard here switches, the attack list, picking it up. Only the owner (or an admin with
-- protection_bypass) can open it.
local B = ...
local S = B.S
local F = core.formspec_escape
local C = core.colorize
local FORM = "redalert:sentry"
local REACH = 10
local open = {}  -- player name -> { e = bot, rows = list rows, add = monsters that can be added, sel = row, adding = page, seen = numbers shown }
local invs = {}  -- inventory name -> bot

local function may(e, player)
	local name = player:get_player_name()
	return name == e._ra_owner or core.check_player_privs(name, "protection_bypass")
end
local function near(e, player)
	return e.object:is_valid() and not e.dead and not e._ra_gone and vector.distance(e.object:get_pos(), player:get_pos()) <= REACH
end
local function allowed(inv, player)
	local e = invs[inv:get_location().name]
	return e and may(e, player) and near(e, player) and e
end

local show -- (pname, note), below

-- a battery put in or taken out: the bot takes it and the open window shows it at once
local function slot_used(inv, player)
	local e = invs[inv:get_location().name]
	if not e then return end
	e._ra_battery = inv:get_stack("battery", 1):to_string()
	local pname = player:get_player_name()
	if open[pname] and open[pname].e == e then show(pname) end
end

local callbacks = {
	allow_put = function(inv, _, _, stack, player) return allowed(inv, player) and redalert.cell_capacity(stack:get_name()) and 1 or 0 end,
	allow_take = function(inv, _, _, stack, player) return allowed(inv, player) and stack:get_count() or 0 end,
	allow_move = function() return 0 end,
	on_put = function(inv, _, _, _, player) slot_used(inv, player) end,
	on_take = function(inv, _, _, _, player) slot_used(inv, player) end,
}

local function inv_name(e)
	if not e._ra_id then e._ra_id = ("%08x%04x"):format(core.get_us_time() % 0xffffffff, math.random(0, 0xffff)) end
	return "redalert_bot_" .. e._ra_id
end

function B.slot_changed(e)
	if not e._ra_id then return end
	local name = "redalert_bot_" .. e._ra_id
	if invs[name] ~= e then return end
	local inv = core.get_inventory({ type = "detached", name = name })
	if inv then inv:set_stack("battery", 1, ItemStack(e._ra_battery or "")) end
end

function B.closed(e)
	if not e._ra_id then return end
	local name = "redalert_bot_" .. e._ra_id
	invs[name] = nil
	core.remove_detached_inventory(name)
	for player, o in pairs(open) do if o.e == e then open[player] = nil; core.close_formspec(player, FORM) end end
end

local function label_of(name)
	local player = name:match("^player:(.+)$")
	if player then return S("Player: @1", player) end
	local def = mcl_mobs.registered_mobs[name]
	return def and def.description or name
end

local function plain(text) return core.get_translated_string("", text) end

-- list rows grouped by what the player reads: { text, names = {...} }
local function rows_of(names)
	local by, rows = {}, {}
	for _, name in ipairs(names) do
		local text = label_of(name)
		if not by[text] then by[text] = { text = text, names = {} }; rows[#rows + 1] = by[text] end
		table.insert(by[text].names, name)
	end
	table.sort(rows, function(a, b) return plain(a.text) < plain(b.text) end)
	return rows
end

local function label(x, y, text) return "label[" .. x .. "," .. y .. ";" .. F(C(mcl_formspec.label_color, text)) .. "]" end

-- the numbers the window shows; it is sent again when they change
local function numbers(e)
	local have, cap = B.charge(e)
	return have, cap, math.ceil(e.health), (e._ra_nopad and "nopad" or "") .. (e._ra_order or "")
end

-- the attack list and what can still be added to it
local function lists(o)
	local e, on, off = o.e, {}, {}
	for name, v in pairs(e._ra_targets) do if v then on[#on + 1] = name end end
	for _, name in ipairs(B.monsters()) do if not e._ra_targets[name] then off[#off + 1] = name end end
	o.rows, o.add = rows_of(on), rows_of(off)
	o.sel = math.min(o.sel or 0, #o.rows)
end

-- the adding page has the text field and the dropdown: it is never refreshed on its own, which would wipe typing
local function add_formspec(pname, note)
	local o = open[pname]
	local info = core.get_player_information(pname)
	local lang = info and info.lang_code or ""
	local choices = {}
	-- dropdown entries cannot carry translation markers
	for i, r in ipairs(o.add) do choices[i] = F(core.get_translated_string(lang, r.text)) end
	return table.concat({
		"formspec_version[4]", "size[11.75,5]",
		label(0.375, 0.375, S("Add target")),
		#choices > 0 and (label(0.375, 1.05, S("Monster")) .. "dropdown[0.375,1.3;6,0.8;monster;" .. table.concat(choices, ",") .. ";1;true]button[6.6,1.3;1,0.8;addmob;+]")
			or label(0.375, 1.7, S("Every monster is already on the list.")),
		"field[0.375,2.75;6,0.8;player;" .. F(S("Player name")) .. ";]field_close_on_enter[player;false]",
		"button[6.6,2.75;1,0.8;addplayer;+]",
		label(0.375, 3.9, note or ""),
		"button[8.4,3.85;3,0.8;back;" .. F(S("Back")) .. "]",
	})
end

local function formspec(pname, note)
	local o = open[pname]
	local e = o.e
	lists(o)
	if o.adding then return add_formspec(pname, note) end
	local listed = {}
	for i, r in ipairs(o.rows) do listed[i] = F(r.text) end
	local have, cap, health, state = numbers(e)
	o.seen = have .. "/" .. cap .. "/" .. health .. state
	local id = inv_name(e)
	return table.concat({
		"formspec_version[4]", "size[11.75,14.2]",
		label(0.375, 0.375, S("Sentry Bot")),
		label(0.375, 0.9, S("Battery")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 1.15, 1, 1), "list[detached:" .. id .. ";battery;0.375,1.15;1,1;]",
		label(1.7, 1.4, cap > 0 and S("Charge: @1 / @2", have, cap) or S("No battery")),
		label(1.7, 1.9, S("Health: @1 / @2", health, B.HEALTH)),
		"button[8.4,1.15;3,0.8;pickup;" .. F(S("Pick up")) .. "]",
		"button[0.375,2.45;3.7,0.8;follow;" .. F(e._ra_order == "follow" and S("Follow: On") or S("Follow: Off")) .. "]",
		"button[4.35,2.45;3.7,0.8;guard;" .. F(e._ra_order == "guard" and S("Guard here: On") or S("Guard here: Off")) .. "]",
		label(0.375, 3.45, e._ra_nopad and S("(No charging pad found)") or ""),
		label(0.375, 3.8, S("Attacks")),
		"textlist[0.375,4.05;7,3.6;list;" .. table.concat(listed, ",") .. ";" .. o.sel .. "]",
		"button[7.65,4.05;3.7,0.8;remove;" .. F(S("Remove selected")) .. "]",
		"button[7.65,5.15;3.7,0.8;adding;" .. F(S("Add target...")) .. "]",
		label(0.375, 8.1, note or ""),
		label(0.375, 8.7, S("Inventory")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 8.95, 9, 3), "list[current_player;main;0.375,8.95;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 12.8, 9, 1), "list[current_player;main;0.375,12.8;9,1;]",
		"listring[detached:" .. id .. ";battery]", "listring[current_player;main]",
	})
end

function show(pname, note) core.show_formspec(pname, FORM, formspec(pname, note)) end

function B.show_window(e, player)
	if not player or not player:is_player() or not near(e, player) then return end
	local pname = player:get_player_name()
	if not may(e, player) then core.chat_send_player(pname, S("This sentry bot belongs to @1.", e._ra_owner or "?")); return end
	local name = inv_name(e)
	if invs[name] ~= e then
		invs[name] = e
		local inv = core.create_detached_inventory(name, callbacks)
		inv:set_size("battery", 1)
		B.slot_changed(e)
	end
	open[pname] = { e = e }
	show(pname)
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORM then return end
	local pname = player:get_player_name()
	local o = open[pname]
	if not o then return true end
	local e = o.e
	if not may(e, player) or not near(e, player) then
		open[pname] = nil
		core.close_formspec(pname, FORM)
		return true
	end
	if fields.pickup then
		local stack = B.pack(e, B.ITEM)
		e._ra_gone = true
		B.release(e)
		B.closed(e)
		core.close_formspec(pname, FORM)
		local pos = e.object:get_pos()
		e.object:remove()
		local left = player:get_inventory():add_item("main", stack)
		if not left:is_empty() then core.add_item(pos, left) end
		return true
	end
	if fields.quit and fields.key_enter_field ~= "player" then open[pname] = nil; return true end
	if fields.list then
		local ev = core.explode_textlist_event(fields.list)
		if ev.type == "CHG" or ev.type == "DCL" then o.sel = ev.index end
	elseif fields.follow then
		local ok = B.set_order(e, e._ra_order ~= "follow" and "follow" or nil)
		show(pname, not ok and S("No powered Charging Pad within 48 blocks of you.") or nil)
	elseif fields.guard then
		B.set_order(e, e._ra_order ~= "guard" and "guard" or nil)
		show(pname)
	elseif fields.remove then
		local row = o.rows[o.sel or 0]
		if row then for _, name in ipairs(row.names) do e._ra_targets[name] = nil end end
		show(pname)
	elseif fields.adding or fields.back then
		o.adding = fields.adding ~= nil
		show(pname)
	elseif fields.addmob then
		local row = o.add[tonumber(fields.monster) or 0]
		if row then
			for _, name in ipairs(row.names) do e._ra_targets[name] = true end
			o.adding = false
			show(pname)
		end
	elseif fields.addplayer or fields.key_enter_field == "player" then
		local who = (fields.player or ""):trim()
		if who == "" then return true end
		if who == e._ra_owner then show(pname, S("A bot never attacks its owner."))
		elseif #who > 20 or not who:match("^[%w_-]+$") then show(pname, S("That is not a player name."))
		else
			e._ra_targets["player:" .. who] = true
			o.adding = false
			local cr = rawget(_G, "conflictresolution")
			local off = not core.settings:get_bool("enable_pvp", true) or cr and not cr.get("pvp")
			show(pname, off and S("Players are left alone while PvP is off.") or nil)
		end
	end
	return true
end)

-- charge and health in an open window follow the bot
local since = 0
core.register_globalstep(function(dtime)
	since = since + dtime
	if since < 1 then return end
	since = 0
	for pname, o in pairs(open) do
		local player, e = core.get_player_by_name(pname), o.e
		if not player or player:get_hp() <= 0 or not near(e, player) then
			open[pname] = nil
			core.close_formspec(pname, FORM)
		elseif not o.adding then
			local have, cap, health, nopad = numbers(e)
			if o.seen ~= have .. "/" .. cap .. "/" .. health .. nopad then show(pname) end
		end
	end
end)
core.register_on_leaveplayer(function(player) open[player:get_player_name()] = nil end)

-- for tests
B.may, B.open, B.slot_callbacks = may, open, callbacks
