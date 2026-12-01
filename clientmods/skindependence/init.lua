-- Skindependence, client part: the skin screen and sending the chosen skin / cape to the server.
-- The launcher writes skin_data.lua next to this file (all skins and capes the player put into the launcher's folders):
--   return { skins = { { name, model = "wide"|"slim", h = 64|32, png = <base64 of an 8-bit RGBA PNG> }, ... }, capes = { { name, png }, ... } }
-- The screen opens with the chat command .skindependence (or /skindependence on the server, which asks this mod to open it).
-- Nothing is worn until Apply. The choice is remembered in this mod's storage and sent again at every join.
-- Messages on the mod channel "skindependence" (see mods/skindependence on the server):
--   to server:  SD1:<wide|slim>:<base64 png> (skin)   SD1:none (game skin)   SD2:<base64 png> (cape)   SD2:none   GAMEEDIT (open Mineclonia's skin editor)
--   to client:  OPEN:<player>   CLEARED:<player>   T:<player>:<command> (test hooks, only with the setting skindependence_test_hooks = true)
local CHANNEL = "skindependence"
local FORM = "skindependence:main"
local path = core.get_modpath(core.get_current_modname())
local ok, data = pcall(dofile, path .. "skin_data.lua")
if not ok or type(data) ~= "table" then data = {} end
data.skins = type(data.skins) == "table" and data.skins or {}
data.capes = type(data.capes) == "table" and data.capes or {}
local real_store = core.get_mod_storage()
local mem -- test hook 'memory': keep the choices in memory (two clients started from one folder share one storage database)
local store = {}
function store:get_string(k)
	if mem then return mem[k] or "" end
	local ok, v = pcall(real_store.get_string, real_store, k)
	return ok and v or ""
end
function store:set_string(k, v)
	if mem then mem[k] = v return end
	pcall(real_store.set_string, real_store, k, v) -- a locked or failing storage must never take the client down
end
function store:keys()
	if mem then local t = {} for k in pairs(mem) do t[#t + 1] = k end return t end
	local ok, t = pcall(real_store.to_table, real_store)
	local out = {}
	if ok and t and t.fields then for k in pairs(t.fields) do out[#out + 1] = k end end
	return out
end
local esc = core.formspec_escape

local function myname() return core.localplayer and core.localplayer:get_name() or "" end
local function by_name(list, name) for i, e in ipairs(list) do if e.name == name then return e, i end end end

-- What is worn (applied) -----------------------------------------------------------------------------------------------------
local function applied_skin() local e = by_name(data.skins, store:get_string("skin")); return e end
local function applied_cape() local e = by_name(data.capes, store:get_string("cape")); return e end
local function arms_of(e)
	local o = store:get_string("arms_" .. e.name)
	if o == "wide" or o == "slim" then return o end
	return e.model == "slim" and "slim" or "wide"
end

-- Channel ---------------------------------------------------------------------------------------------------------------------
local channel, joined = nil, false
local function send(msg)
	if channel and channel:is_writeable() then channel:send_all(msg) return true end
	return false
end
local function send_skin(e)
	if not e then return send("SD1:none") end
	return send("SD1:" .. arms_of(e) .. ":" .. e.png)
end
local function send_cape(e) return send(e and ("SD2:" .. e.png) or "SD2:none") end
local sent_on_join = false
local function send_all_choices()
	if sent_on_join then return end
	sent_on_join = true
	local s, c = applied_skin(), applied_cape()
	if s then send_skin(s) end
	if c then send_cape(c) end
end

-- The screen ------------------------------------------------------------------------------------------------------------------
local ui = { tab = "skins", search = "", sel = 0, back = false, rows = {} }

-- Texture string of a skin for the preview: the whole 64x64 image (the launcher makes old 64x32 skins 64x64).
local function skin_tex(e)
	if not e then return "character.png" end
	return "[png:" .. e.png
end

local function filtered(list)
	local out, q = {}, ui.search:lower()
	for i, e in ipairs(list) do
		if q == "" or e.name:lower():find(q, 1, true) then out[#out + 1] = e end
	end
	return out
end

local function formspec()
	local skins = ui.tab == "skins"
	local list = skins and data.skins or data.capes
	ui.rows = filtered(list)
	if ui.sel > #ui.rows then ui.sel = #ui.rows end
	local cur = ui.rows[ui.sel]
	local worn = skins and applied_skin() or applied_cape()
	local items = {}
	for i, e in ipairs(ui.rows) do
		items[i] = esc((worn and worn.name == e.name and "* " or "") .. e.name)
	end
	local fs = {
		"formspec_version[6]size[15.4,10.4]",
		"no_prepend[]bgcolor[#00000000;true]",
		"box[0,0;15.4,10.4;#1e1e1ef0]",
		"style_type[button;bgcolor=#3a3a3a]style_type[textlist;bgcolor=#101010]style_type[field;bgcolor=#202020;textcolor=#ffffff]",
		"label[0.5,0.6;Skindependence]",
		-- left: the preview
		"box[0.4,1.0;5.6,7.6;#00000080]",
	}
	if skins then
		local slim = (cur or worn) and arms_of(cur or worn) == "slim"
		local shown = cur or worn   -- nothing chosen: the game skin on Mineclonia's own model (our model needs a 64x64 skin)
		local mesh = shown and (slim and "skindependence_character_slim.b3d" or "skindependence_character.b3d") or "mcl_armor_character.b3d"
		fs[#fs + 1] = string.format("model[0.4,1.0;5.6,7.6;preview;%s;%s,blank.png,blank.png;%s;false;true;0,79]", mesh,
			esc(skin_tex(shown)), ui.back and "-10,20" or "-10,200")
		fs[#fs + 1] = "button[0.4,8.8;2.7,0.8;turn;Turn Around]"
		if cur then fs[#fs + 1] = string.format("button[3.3,8.8;2.7,0.8;arms;Arms: %s]", slim and "Slim" or "Wide") end
	else
		if cur then
			fs[#fs + 1] = string.format("model[0.4,1.0;5.6,7.6;preview;skindependence_cape.obj;%s;%s;false;true]", esc("[png:" .. cur.png), ui.back and "0,20" or "0,200")
			fs[#fs + 1] = "button[0.4,8.8;2.7,0.8;turn;Turn Around]"
		else
			fs[#fs + 1] = "label[0.8,4.6;Pick a cape from the list]"
		end
	end
	-- right: tabs, search, list
	fs[#fs + 1] = string.format("style[tab_skins;bgcolor=%s]style[tab_capes;bgcolor=%s]", skins and "#5a8f3a" or "#3a3a3a", skins and "#3a3a3a" or "#5a8f3a")
	fs[#fs + 1] = "button[6.4,0.3;2.4,0.7;tab_skins;Skins]button[8.9,0.3;2.4,0.7;tab_capes;Capes]"
	fs[#fs + 1] = "field_close_on_enter[search;false]"
	-- the engine draws text fields bright green: a black box behind, the field itself without its own background
	fs[#fs + 1] = "box[6.4,1.5;6.2,0.8;#000000]style[search;border=false;textcolor=#ffffff]"
	fs[#fs + 1] = string.format("field[6.4,1.5;6.2,0.8;search;;%s]", esc(ui.search))
	fs[#fs + 1] = "button[12.7,1.5;1.0,0.8;dosearch;Find]button[13.8,1.5;1.0,0.8;clear;X]"
	fs[#fs + 1] = string.format("textlist[6.4,2.5;8.4,5.4;list;%s;%d;false]", table.concat(items, ","), ui.sel)
	local what = skins and "skins" or "capes"
	local hint
	if #list == 0 then
		hint = "No " .. what .. " yet: add .png files in the launcher (Folders tab), then start the world again."
	elseif #ui.rows == 0 then
		hint = "Nothing matches the search."
	else
		hint = string.format("%d %s. Apply or double-click to wear. * = worn", #ui.rows, what)
	end
	fs[#fs + 1] = string.format("label[6.4,8.2;%s]", esc(hint))
	if skins then
		fs[#fs + 1] = "button[6.4,8.8;2.6,0.8;apply;Apply]button[9.1,8.8;2.7,0.8;game;Game Skin]button[11.9,8.8;2.9,0.8;editgame;Edit Game Skin]"
	else
		fs[#fs + 1] = "button[6.4,8.8;2.6,0.8;apply;Apply]button[9.1,8.8;2.7,0.8;nocape;No Cape]"
	end
	fs[#fs + 1] = "button_exit[12.9,0.3;2.0,0.7;close;Close]"
	return table.concat(fs)
end

local function show() core.show_formspec(FORM, formspec()) end

local function apply_selected()
	local e = ui.rows[ui.sel]
	if not e then return end
	if ui.tab == "skins" then
		store:set_string("skin", e.name)
		send_skin(e)
	else
		store:set_string("cape", e.name)
		send_cape(e)
	end
end

local function handle(fields)
	if fields.tab_skins then ui.tab, ui.sel, ui.back = "skins", 0, false
	elseif fields.tab_capes then ui.tab, ui.sel, ui.back = "capes", 0, true
	elseif fields.dosearch or fields.key_enter_field == "search" then ui.search, ui.sel = fields.search or "", 0
	elseif fields.clear then ui.search, ui.sel = "", 0
	elseif fields.turn then ui.back = not ui.back
	elseif fields.arms then
		local e = ui.rows[ui.sel]
		if e then store:set_string("arms_" .. e.name, arms_of(e) == "slim" and "wide" or "slim") end
	elseif fields.apply then apply_selected()
	elseif fields.game then store:set_string("skin", ""); send_skin(nil)
	elseif fields.nocape then store:set_string("cape", ""); send_cape(nil)
	elseif fields.editgame then store:set_string("skin", ""); send("GAMEEDIT"); core.show_formspec(FORM, "") return
	elseif fields.list then
		local kind, n = fields.list:match("^(%a+):(%d+)$")
		if kind then
			ui.sel = tonumber(n)
			if kind == "DCL" then apply_selected() end
		end
	elseif fields.quit then return end
	if fields.search and not fields.dosearch and fields.key_enter_field ~= "search" and not fields.clear then ui.search = fields.search end
	show()
end

core.register_on_formspec_input(function(formname, fields)
	if formname ~= FORM then return false end
	handle(fields)
	return true
end)

core.register_chatcommand("skindependence", { description = "Open the skin screen", func = function() show() return true end })
core.register_chatcommand("sk", { description = "Open the skin screen", func = function() show() return true end })

-- Server messages ------------------------------------------------------------------------------------------------------------
local hooks = core.settings:get_bool("skindependence_test_hooks", false)
core.register_on_modchannel_message(function(name, sender, message)
	if hooks then core.log("action", "[skindependence-cm] " .. myname() .. " got \"" .. message:sub(1, 40) .. "\" from \"" .. tostring(sender) .. "\"") end
	if name ~= CHANNEL or sender ~= "" then return end -- only the server mod speaks to us
	local who, rest = message:match("^[A-Z]+:([^:]*)(.*)$")
	local verb = message:match("^(%u+)")
	if (verb == "OPEN" or verb == "CLEARED") and who == myname() then
		if verb == "OPEN" then show() else store:set_string("skin", "") end
	elseif hooks and verb == "T" then
		local target, cmd = message:match("^T:([^:]*):(.+)$")
		if target ~= myname() then return end
		local c1, c2 = cmd:match("^(%a+):?(.*)$")
		if c1 == "open" then show()
		elseif c1 == "tab" then handle({ ["tab_" .. c2] = "x" })
		elseif c1 == "sel" then ui.sel = tonumber(c2) or 0; show()
		elseif c1 == "apply" then handle({ apply = "x" })
		elseif c1 == "turn" then handle({ turn = "x" })
		elseif c1 == "arms" then handle({ arms = "x" })
		elseif c1 == "game" then handle({ game = "x" })
		elseif c1 == "edit" then handle({ editgame = "x" })
		elseif c1 == "close" then core.show_formspec(FORM, "")
		elseif c1 == "reset" then
			for _, k in ipairs(store:keys()) do if k == "skin" or k == "cape" or k:find("^arms_") then store:set_string(k, "") end end
		elseif c1 == "memory" then mem = {}
		elseif c1 == "info" then
			send("T:" .. myname() .. ":info:" .. #data.skins .. "," .. #data.capes .. "," .. store:get_string("skin") .. "," .. store:get_string("cape"))
		end
	end
end)

core.register_on_modchannel_signal(function(name, signal)
	if name == CHANNEL and signal == 0 then joined = true; send_all_choices() end -- join_ok
end)

core.after(2, function()
	if hooks then core.log("action", "[skindependence-cm] started as " .. myname() .. ", hooks on, " .. #data.skins .. " skins") end
	channel = core.mod_channel_join(CHANNEL)
	core.after(4, function() if channel and channel:is_writeable() then send_all_choices() end end) -- fallback when the join acknowledgement was missed
end)
