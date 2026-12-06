-- Name tags over mobs and other entities: server-wide look (text colour, background) and the colour of the health line pets show.
-- /idtags opens the screen; only the singleplayer owner or a player with the "server" privilege can change it, everyone else sees the values.
-- The tag itself is the engine's entity tag (nametag_color / nametag_bgcolor), so every player sees the same look and no client change is needed.
local S = core.get_translator("identifiable")
local id = identifiable
local storage = core.get_mod_storage()

id.TAG_COLORS = { "default", "white", "yellow", "red", "green", "blue", "aqua", "gold", "light_purple", "gray" }
id.TAG_BGS = { "default", "none", "dark", "black", "blue", "red", "green", "gold" }
local BG = { none = "#00000000", dark = "#000000A0", black = "#000000FF", blue = "#1a2a6080", red = "#60101080", green = "#10501080", gold = "#6a500080" }
local NAMES = {
	default = S("Default"), white = S("White"), yellow = S("Yellow"), red = S("Red"), green = S("Green"), blue = S("Blue"), aqua = S("Aqua"),
	gold = S("Gold"), light_purple = S("Light purple"), gray = S("Gray"), none = S("None"), dark = S("Dark"), black = S("Black"),
}
local DEFAULTS = { tag_color = "default", tag_bg = "default", hp_color = "red" }

local function get(key)
	local v = storage:get_string(key)
	return v ~= "" and v or DEFAULTS[key]
end
local function set(key, v) storage:set_string(key, v) end
id.tag_setting = get
id.tag_set = set

-- ColorSpec strings for the engine, or nil to leave the engine default.
local function tag_color()
	local c = get("tag_color")
	return id.COLORS[c] and string.format("#%06X", id.COLORS[c]) or nil
end
local function tag_bg() return BG[get("tag_bg")] end
-- "#RRGGBB" for the health line (colorize escape), used by Tameful.
function id.hp_color_hex()
	return string.format("#%06X", id.COLORS[get("hp_color")] or 0xFF5555)
end

-- Apply the look to every entity that has a tag (a scan every 2 s; a style key per entity avoids needless property updates).
local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 2 then return end
	timer = 0
	local c, b = tag_color(), tag_bg()
	local key = tostring(c) .. "|" .. tostring(b)
	local now = core.get_gametime()
	for _, ent in pairs(core.luaentities) do
		local obj = ent.object
		if obj and ent._id_tag_style ~= key and (ent._id_tag_next or 0) <= now then
			local props = obj:get_properties()
			if props and props.nametag and props.nametag ~= "" then
				-- (a false/nil colour would reset to the default: pass the engine default explicitly)
				obj:set_properties({ nametag_color = c or "#FFFFFF", nametag_bgcolor = b or "#00000080" })
				ent._id_tag_style = key
			else
				ent._id_tag_next = now + 10 -- no tag: look again in 10 s (a name tag may be added)
			end
		end
	end
end)

local function can(name) return core.is_singleplayer() or core.check_player_privs(name, { server = true }) end
local function choice_row(id_, label, list, key)
	return { type = "choice", id = id_, label = label, choices = list, names = NAMES, get = function() return get(key) end,
		set = function(_, v) set(key, v); timer = 2 end }
end
local hp_list = {}
for _, c in ipairs(id.COLOR_ORDER) do hp_list[#hp_list + 1] = c end
local hp_names = {}
for k, v in pairs(NAMES) do hp_names[k] = v end

uikit.screen({
	name = "identifiable:tags", title = S("Name tags"), width = 9,
	command = "idtags", description = S("Colours of the name tags over mobs and pets"),
	can = can, denied = S("Only the world owner or an operator can change these."),
	rows = {
		choice_row("tag_color", S("Tag text colour"), id.TAG_COLORS, "tag_color"),
		choice_row("tag_bg", S("Tag background"), id.TAG_BGS, "tag_bg"),
		{ type = "choice", id = "hp_color", label = S("Pet health line colour"), choices = hp_list, names = hp_names,
			get = function() return get("hp_color") end, set = function(_, v) set("hp_color", v) end },
		{ type = "text", text = S("Pets show their health when \"Show its health\" is on (/tameful)."), dim = true },
	},
})
