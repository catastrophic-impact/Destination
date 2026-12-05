-- uikit: one shared look for every screen our mods draw.
-- Theme = the tables below + the textures made by tools/make_ui_textures.py (original art). Players can change a few things in /uikit (settings.lua).
-- Use:  local fs = uikit.begin(player, 17, 10.8) .. uikit.title(17, "HQ") .. uikit.panel(0.4, 0.4, 8.4, 9.2) .. uikit.field(...) .. plain formspec elements
-- (button[], textlist[], ...) which are already styled by uikit.begin(). Line widgets up with uikit.cols() instead of typing x/width by hand.
uikit = {}
local esc = core.formspec_escape
local S = core.get_translator("uikit")
local path = core.get_modpath("uikit")

uikit.theme = {
	text_dim = "#a0a0a0",
	text_off = "#7c7c7c", -- disabled buttons
	accent   = "#ffd24a", -- the selected button of a group
	tex = { button = "uikit_button.png", hover = "uikit_button_hover.png", pressed = "uikit_button_pressed.png",
		disabled = "uikit_button_disabled.png", field = "uikit_field.png",
		panel = { glass = "uikit_panel.png", solid = "uikit_panel_solid.png" } },
	slice = 4, -- 9-slice border in texture pixels (textures are 16x16)
}
local T = uikit.theme

-- Player options: key -> { default, order = {...}, label, choices = { id = { name = shown text, ... values } } }
uikit.options = {
	{ key = "bg", label = "Background", default = "dim", choices = {
		clear = { name = "See-through", color = "#00000000" }, dim = { name = "Dimmed", color = "#00000050" }, dark = { name = "Dark", color = "#000000b4" } },
		order = { "clear", "dim", "dark" } },
	{ key = "panel", label = "Panels", default = "glass", choices = { glass = { name = "Glass" }, solid = { name = "Solid" } }, order = { "glass", "solid" } },
	{ key = "text", label = "Text color", default = "white", choices = {
		white = { name = "White", color = "#ffffff" }, soft = { name = "Light gray", color = "#d4d4d4" }, warm = { name = "Warm", color = "#ffe6a8" } },
		order = { "white", "soft", "warm" } },
	{ key = "size", label = "Text size", default = "normal", choices = {
		small = { name = "Small", size = "-2" }, normal = { name = "Normal" }, large = { name = "Large", size = "+3" } }, order = { "small", "normal", "large" } },
	{ key = "stock", label = "Other mods' screens", default = "on", choices = { on = { name = "Styled" }, off = { name = "Original" } }, order = { "on", "off" } },
}
local by_key = {}
for _, o in ipairs(uikit.options) do by_key[o.key] = o end

-- Per-player settings (player meta). Always returns a complete table of valid choices.
function uikit.get(player)
	local out = {}
	local saved = player and core.deserialize(player:get_meta():get_string("uikit:settings")) or {}
	if type(saved) ~= "table" then saved = {} end
	for _, o in ipairs(uikit.options) do
		out[o.key] = (o.choices[saved[o.key]] and saved[o.key]) or o.default
	end
	return out
end
function uikit.set(player, key, value)
	local o = by_key[key]
	if not (o and o.choices[value]) then return false end
	local s = uikit.get(player); s[key] = value
	player:get_meta():set_string("uikit:settings", core.serialize(s))
	uikit.apply_prepend(player)
	return true
end
function uikit.cycle(player, key)
	local o = by_key[key]; local s = uikit.get(player)
	for i, id in ipairs(o.order) do if id == s[key] then uikit.set(player, key, o.order[i % #o.order + 1]) return end end
end
local function choice(s, key) return by_key[key].choices[s[key]] end

local ctx = uikit.get(nil) -- settings of the screen being built (set by uikit.begin)

-- Style block that skins every stock element.
function uikit.styles(s)
	s = s or ctx
	local color = choice(s, "text").color
	local size = choice(s, "size").size
	local fs = size and (";font_size=" .. size) or ""
	local btn = "bgimg_middle=" .. T.slice .. ";border=false;textcolor=" .. color .. ";alpha=true" .. fs
	local out = {}
	for _, kind in ipairs({ "button", "button_exit", "item_image_button", "image_button" }) do
		out[#out + 1] = string.format("style_type[%s;bgimg=%s;%s]", kind, T.tex.button, btn)
		out[#out + 1] = string.format("style_type[%s:hovered;bgimg=%s;%s]", kind, T.tex.hover, btn)
		out[#out + 1] = string.format("style_type[%s:pressed;bgimg=%s;%s]", kind, T.tex.pressed, btn)
	end
	for _, kind in ipairs({ "field", "pwdfield", "textarea", "label" }) do
		out[#out + 1] = string.format("style_type[%s;textcolor=%s%s%s]", kind, color, kind ~= "label" and ";border=false" or "", fs)
	end
	return table.concat(out)
end

-- Select the player's settings for the helpers below without starting a screen (for hand-built headers). Returns the settings table.
function uikit.use(player) ctx = uikit.get(player); return ctx end

-- Start a screen for `player`: header + theme styles + the player's background. Optional extra = more header elements,
-- place = "position[x,y]anchor[x,y]" for a window away from the middle (the engine wants these right after size[]).
function uikit.begin(player, w, h, extra, place)
	ctx = uikit.get(player)
	-- no_prepend[] drops the game's own light window frame; the world shows behind our panels (how much: the player's Background setting).
	return string.format("formspec_version[6]size[%s,%s]%sno_prepend[]bgcolor[#00000000;true;%s]%s%s", w, h, place or "", choice(ctx, "bg").color, extra or "", uikit.styles(ctx))
end

-- A panel (glass = translucent with a thin light border, or solid).
function uikit.panel(x, y, w, h)
	return string.format("background9[%s,%s;%s,%s;%s;false;2]", x, y, w, h, T.tex.panel[ctx.panel])
end

local function text_color() return choice(ctx, "text").color end

-- Centered title across the screen width, at the top.
function uikit.title(w, text, y)
	return string.format("hypertext[0,%s;%s,0.7;;<global halign=center color=%s size=20>%s]", y or 0.15, w, text_color(), core.hypertext_escape(text))
end

-- A text block (dim = grey).
function uikit.text(x, y, w, h, text, dim)
	return string.format("hypertext[%s,%s;%s,%s;;<global halign=left color=%s>%s]", x, y, w, h, dim and T.text_dim or text_color(), core.hypertext_escape(text))
end

-- A text field with a black box and a light border behind it. close_on_enter defaults to false (our screens refresh instead of closing).
function uikit.field(x, y, w, h, name, default, close_on_enter)
	return string.format("background9[%s,%s;%s,%s;%s;false;2]field[%s,%s;%s,%s;%s;;%s]field_close_on_enter[%s;%s]",
		x, y, w, h, T.tex.field, x + 0.05, y, w - 0.1, h, name, esc(default or ""), name, close_on_enter and "true" or "false")
end

-- Make a named button look disabled (still clickable: the handler should ignore it).
function uikit.disabled(name)
	local s = "bgimg=" .. T.tex.disabled .. ";textcolor=" .. T.text_off .. ";bgimg_middle=" .. T.slice .. ";border=false"
	return string.format("style[%s;%s]style[%s:hovered;%s]style[%s:pressed;%s]", name, s, name, s, name, s)
end

-- Mark a named button as the selected one of a group (pressed-in look + accent text). Like disabled(): put it BEFORE the button.
function uikit.active(name)
	local s = "bgimg=" .. T.tex.pressed .. ";textcolor=" .. T.accent .. ";bgimg_middle=" .. T.slice .. ";border=false"
	return string.format("style[%s;%s]style[%s:hovered;%s]style[%s:pressed;%s]", name, s, name, s, name, s)
end

-- A "Label: On/Off" button (Fabric style). The caller flips the value when the button name arrives in the fields. On = gold text.
function uikit.toggle(x, y, w, h, name, label, on)
	local lit = on and string.format("style[%s;textcolor=%s]style[%s:hovered;textcolor=%s]style[%s:pressed;textcolor=%s]", name, T.accent, name, T.accent, name, T.accent) or ""
	return lit .. string.format("button[%s,%s;%s,%s;%s;%s]", x, y, w, h, name, esc(label .. ": " .. (on and S("On") or S("Off"))))
end

-- A row of tab buttons (the engine's tabheader cannot be themed). names = list of strings, selected = index; buttons are named prefix..index
-- (e.g. "tab_1"). Each tab is `tab_w` wide (default 2.6) starting at x.
function uikit.tabs(x, y, h, names, selected, prefix, tab_w)
	local out, w = {}, tab_w or 2.6
	for i, n in ipairs(names) do
		local name = prefix .. i
		if i == selected then out[#out + 1] = uikit.active(name) end
		out[#out + 1] = string.format("button[%s,%s;%s,%s;%s;%s]", x + (i - 1) * (w + 0.1), y, w, h, name, esc(n))
	end
	return table.concat(out)
end

-- New value of a boolean setting from a toggle's field: "true"/"false" set it, anything else (the button's label, i.e. a click) flips `current`.
function uikit.flip(current, f)
	if f == "true" then return true elseif f == "false" then return false end
	return not current
end

-- Thin separator line.
function uikit.rule(x, y, w) return string.format("box[%s,%s;%s,0.03;#ffffff40]", x, y, w) end

-- Layout: split the width `w` starting at `x` into columns with `gap` between them. `parts` = a count (equal columns) or a list of
-- weights, e.g. {2.5, 3, 1.8}; a weight written as a string like "0.8" is a FIXED width in formspec units. Returns { {x=, w=}, ... }
-- whose last column always ends exactly at x + w, so every row built from cols() lines up.
function uikit.cols(x, w, gap, parts)
	if type(parts) == "number" then local t = {}; for i = 1, parts do t[i] = 1 end; parts = t end
	local n, fixed, weights = #parts, 0, 0
	for _, p in ipairs(parts) do if type(p) == "string" then fixed = fixed + tonumber(p) else weights = weights + p end end
	local flex = w - gap * (n - 1) - fixed
	local out, cx = {}, x
	for i, p in ipairs(parts) do
		local cw = type(p) == "string" and tonumber(p) or flex * p / weights
		out[i] = { x = cx, w = cw }
		cx = cx + cw + gap
	end
	return out
end

uikit.row_h, uikit.gap = 0.75, 0.15 -- standard control height and spacing

dofile(path .. "/screens.lua")
dofile(path .. "/settings.lua")

-- Screens drawn by other mods and the game (formspecs without no_prepend[]) get our button/field/label styles through the player's formspec
-- prepend: no redrawing, no layout change, just the look. A screen's own style[] still wins. Turn off with the "Other mods' screens" option.
local added = {} -- the block we put into each player's prepend, so it can be replaced
function uikit.apply_prepend(player)
	local name = player:get_player_name()
	local cur = player:get_formspec_prepend() or ""
	local old = added[name]
	if old and old ~= "" and cur:sub(-#old) == old then cur = cur:sub(1, #cur - #old) end
	local s = uikit.get(player)
	-- our dark panel replaces the game's light window frame (white text needs it); fields keep their engine border so they stay visible
	local add = ""
	if s.stock == "on" then
		add = string.format("background9[1,1;1,1;%s;true;2]", T.tex.panel.solid) .. uikit.styles(s)
			.. "style_type[field;border=true;bgcolor=#101010]style_type[pwdfield;border=true;bgcolor=#101010]style_type[textarea;border=true;bgcolor=#101010]"
	end
	added[name] = add
	player:set_formspec_prepend(cur .. add)
end
core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	added[name] = nil
	-- the game sets its own prepend on join; add ours after it
	core.after(0.5, function() local p = core.get_player_by_name(name); if p then uikit.apply_prepend(p) end end)
end)
core.register_on_leaveplayer(function(player) added[player:get_player_name()] = nil end)

-- Mineclonia's own screens. Its labels are drawn in dark gray (#313131) for the light window; ours is dark, so that colour becomes light.
-- Slot, preview-frame and empty-armor-icon textures are overridden by same-named files in textures/ (mcl_formspec_itemslot.png,
-- mcl_inventory_background9.png, mcl_inventory_empty_armor_slot_*.png; uikit loads after mcl_formspec/mcl_inventory).
-- Labels: some formspecs are built at load time (before we run) with the colour already embedded, so the escape sequence is replaced where
-- formspecs leave the server: show_formspec, the inventory formspec and node-meta "formspec". Runtime-built ones use the new label_color / colorize.
local DARK, LIGHT = "#313131", "#e0e0e0"
if rawget(_G, "mcl_formspec") then mcl_formspec.label_color = LIGHT end
local function relabel(fs)
	if type(fs) ~= "string" then return fs end
	fs = fs:gsub("\27%(c@" .. DARK .. "%)", "\27(c@" .. LIGHT .. ")")
	fs = fs:gsub("\27%(c@#383838%)", "\27(c@" .. LIGHT .. ")") -- the recipe book's page counter
	-- stock text fields are drawn bright green by the engine: give each one a black box (not for formspecs built with uikit.field, which already have one)
	-- Old-style formspecs (no formspec_version / real_coordinates, e.g. the recipe book) place fields differently from images: the box is
	-- worked out with the engine's old-style formulas (guiFormSpecMenu.cpp: parseTextArea / getElementBasePos).
	local old_style = not fs:find("formspec_version[", 1, true) and not fs:find("real_coordinates[true]", 1, true)
	if old_style and not fs:find("uikit_field.png", 1, true) and not fs:find("#8B8B8BFF", 1, true) then
		fs = fs:gsub("%f[%a]field%[([%d%.%-]+),([%d%.%-]+);([%d%.%-]+),([%d%.%-]+);([^;%]]*);", function(x, y, w, h, name)
			-- boxes, not an image: in old-style forms an image is drawn OVER the field and hides what is typed
			local bx, by, bw = x - 0.38, y + h * 13 / 30 - 0.675, w - 0.12
			return string.format("box[%.4f,%.4f;%.4f,0.7;#8B8B8BFF]box[%.4f,%.4f;%.4f,0.646;#000000FF]style[%s;border=false;textcolor=#ffffff]field[%s,%s;%s,%s;%s;",
				bx, by, bw, bx + 0.025, by + 0.027, bw - 0.05, name, x, y, w, h, name)
		end)
	end
	if not old_style and not fs:find("uikit_field.png", 1, true) then
		fs = fs:gsub("%f[%a]field%[([%d%.%-]+),([%d%.%-]+);([%d%.%-]+),([%d%.%-]+);([^;%]]*);", function(x, y, w, h, name)
			return string.format("background9[%s,%s;%s,%s;%s;false;2]style[%s;border=false;textcolor=#ffffff]field[%s,%s;%s,%s;%s;",
				x, y, w, h, T.tex.field, name, x, y, w, h, name)
		end)
	end
	return fs
end
uikit.relabel = relabel
local show = core.show_formspec
core.show_formspec = function(name, formname, fs) return show(name, formname, relabel(fs)) end
local colorize = core.colorize
core.colorize = function(color, text) return colorize(color == DARK and LIGHT or color, text) end
core.register_on_joinplayer(function(player)
	-- (get_meta cannot be called while mods load, so the wraps are installed at the first join)
	local mt = getmetatable(player); mt = type(mt.__index) == "table" and mt.__index or mt
	if mt._uikit_wrapped then return end
	mt._uikit_wrapped = true
	local sif = mt.set_inventory_formspec
	mt.set_inventory_formspec = function(self, fs) return sif(self, relabel(fs)) end
	local meta = getmetatable(core.get_meta(player:get_pos())); meta = type(meta.__index) == "table" and meta.__index or meta
	local set_string = meta.set_string
	meta.set_string = function(self, key, value) if key == "formspec" then value = relabel(value) end return set_string(self, key, value) end
	player:set_inventory_formspec(player:get_inventory_formspec()) -- the game set it on join before we wrapped: relabel it now
end)
