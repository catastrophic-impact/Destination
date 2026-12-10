-- The window of an armed bot: battery, bow, attack list, picking it up. Others can open it only while it is friendly, and only the owner
-- (or an admin with protection_bypass) changes the attack list and the friendly tick.
local B = ...
local S = B.S
local F = core.formspec_escape
local C = core.colorize
local FORM = "redalert:sentry"
local REACH = 6
local open = {} -- player name -> { e = cart, rows, add, sel, adding, seen }

local function owner(e) return (e._redalert_opts or {}).owner end
local function near(e, player) return e.object:is_valid() and vector.distance(e.object:get_pos(), player:get_pos()) <= REACH end

local function label_of(name)
	local player = name:match("^player:(.+)$")
	if player then return S("Player: @1", player) end
	local def = mcl_mobs.registered_mobs[name]
	return def and def.description or name
end
local function plain(text) return core.get_translated_string("", text) end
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

local function numbers(e) return e._redalert_charge or 0, e._redalert_cap or 0 end

local function lists(o)
	local t, on, off = B.targets(o.e), {}, {}
	for name, v in pairs(t) do if v then on[#on + 1] = name end end
	for _, name in ipairs(B.monsters()) do if not t[name] then off[#off + 1] = name end end
	o.rows, o.add = rows_of(on), rows_of(off)
	o.sel = math.min(o.sel or 0, #o.rows)
end

local show
local function add_formspec(pname, note)
	local o = open[pname]
	local info = core.get_player_information(pname)
	local lang = info and info.lang_code or ""
	local choices = {}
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
	local have, cap = numbers(e)
	local boss = B.boss(e, core.get_player_by_name(pname))
	o.seen = have .. "/" .. cap
	local id = redalert.cart_slots_name(e)
	return table.concat({
		"formspec_version[4]", "size[11.75,12.4]",
		label(0.375, 0.375, S("@1: @2", redalert.carts[e.name].description, S("Sentry"))),
		label(0.375, 0.9, S("Battery")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 1.15, 1, 1), "list[detached:" .. id .. ";battery;0.375,1.15;1,1;]",
		mcl_formspec.get_itemslot_bg_v4(1.7, 1.15, 1, 1), "list[detached:" .. id .. ";tool;1.7,1.15;1,1;]",
		"hypertext[3,0.8;5.2,0.8;status;" .. F("<global color=" .. (mcl_formspec.label_color or "#FFFFFF") .. ">" .. S("Status") .. ": " .. B.status(e)) .. "]",
		label(3, 1.65, cap > 0 and S("Charge: @1 / @2", have, cap) or S("No battery")),
		"button[8.4,1.15;3,0.8;pickup;" .. F(S("Pick up")) .. "]",
		label(0.375, 2.4, S("Attacks")),
		"textlist[0.375,2.65;7,3.6;list;" .. table.concat(listed, ",") .. ";" .. o.sel .. "]",
		boss and ("button[7.65,2.65;3.7,0.8;remove;" .. F(S("Remove selected")) .. "]"
			.. "button[7.65,3.75;3.7,0.8;adding;" .. F(S("Add target...")) .. "]"
			.. "checkbox[7.65,5;friendly;" .. F(S("Friendly to all players")) .. ";" .. tostring(B.friendly(e)) .. "]") or "",
		label(0.375, 6.5, note or ""),
		label(0.375, 6.9, S("Inventory")),
		mcl_formspec.get_itemslot_bg_v4(0.375, 7.15, 9, 3), "list[current_player;main;0.375,7.15;9,3;9]",
		mcl_formspec.get_itemslot_bg_v4(0.375, 11, 9, 1), "list[current_player;main;0.375,11;9,1;]",
		"listring[detached:" .. id .. ";battery]", "listring[current_player;main]",
	})
end

function show(pname, note) core.show_formspec(pname, FORM, formspec(pname, note)) end

function B.show_sentry_window(e, player)
	if not player or not player:is_player() or not near(e, player) then return end
	local pname = player:get_player_name()
	if not B.may(e, player) then core.chat_send_player(pname, S("This one belongs to @1.", owner(e) or "?")); return end
	if not redalert.cart_slots_inv(e) then return end
	if not (open[pname] and open[pname].e == e) then open[pname] = { e = e } end
	show(pname)
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORM then return end
	local pname = player:get_player_name()
	local o = open[pname]
	if not o then return true end
	local e = o.e
	if not B.may(e, player) or not near(e, player) then open[pname] = nil; core.close_formspec(pname, FORM); return true end
	local targets = B.targets(e)
	if fields.pickup then
		open[pname] = nil
		core.close_formspec(pname, FORM)
		redalert.cart_pick_up(e, player)
		return true
	end
	if fields.quit and fields.key_enter_field ~= "player" then open[pname] = nil; return true end
	if not B.boss(e, player) and (fields.remove or fields.adding or fields.addmob or fields.addplayer or fields.friendly or fields.key_enter_field) then return true end
	if fields.friendly ~= nil then
		e._redalert_opts.friendly = fields.friendly == "true"
		show(pname)
	elseif fields.list then
		local ev = core.explode_textlist_event(fields.list)
		if ev.type == "CHG" or ev.type == "DCL" then o.sel = ev.index end
	elseif fields.remove then
		local row = o.rows[o.sel or 0]
		if row then for _, name in ipairs(row.names) do targets[name] = nil end end
		show(pname)
	elseif fields.adding or fields.back then
		o.adding = fields.adding ~= nil
		show(pname)
	elseif fields.addmob then
		local row = o.add[tonumber(fields.monster) or 0]
		if row then
			for _, name in ipairs(row.names) do targets[name] = true end
			o.adding = false
			show(pname)
		end
	elseif fields.addplayer or fields.key_enter_field == "player" then
		local who = (fields.player or ""):trim()
		if who == "" then return true end
		if who == owner(e) then show(pname, S("A bot never attacks its owner."))
		elseif #who > 20 or not who:match("^[%w_-]+$") then show(pname, S("That is not a player name."))
		else
			targets["player:" .. who] = true
			o.adding = false
			local cr = rawget(_G, "conflictresolution")
			local off = not core.settings:get_bool("enable_pvp", true) or cr and not cr.get("pvp")
			show(pname, B.friendly(e) and S("Players are left alone while it is friendly.") or off and S("Players are left alone while PvP is off.") or nil)
		end
	end
	return true
end)

-- the charge in an open window follows the cart
local since = 0
core.register_globalstep(function(dtime)
	since = since + dtime
	if since < 1 then return end
	since = 0
	for pname, o in pairs(open) do
		local player = core.get_player_by_name(pname)
		if not player or player:get_hp() <= 0 or not near(o.e, player) then
			open[pname] = nil
			core.close_formspec(pname, FORM)
		elseif not o.adding then
			local have, cap = numbers(o.e)
			if o.seen ~= have .. "/" .. cap then show(pname) end
		end
	end
end)
core.register_on_leaveplayer(function(player) open[player:get_player_name()] = nil end)
B.sentry_open = open
