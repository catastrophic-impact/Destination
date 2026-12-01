-- Effects: small visual and sound effects. Each effect is its own file and has its own switch, OFF by default.
-- The switches are per world (mod storage), changed in the /effects screen by the owner (singleplayer) or players with the `server` privilege.
if destination_features and not destination_features.enabled("effects") then return end -- switched off for this world (launcher: world features)
local S = core.get_translator("effects")
local storage = core.get_mod_storage()
effects = { list = {} }

-- effects.register{ id, label, tooltip }: adds a switch to the screen. File order = screen order.
function effects.register(def) effects.list[#effects.list + 1] = def end
function effects.enabled(id) return storage:get_string("on_" .. id) == "true" end -- unset = off
function effects.set_enabled(id, on) storage:set_string("on_" .. id, on and "true" or "false") end

local path = core.get_modpath("effects")
dofile(path .. "/splash.lua")
dofile(path .. "/waterfall.lua")

local function can_edit(name) return core.is_singleplayer() or core.check_player_privs(name, { server = true }) end
local rows = {}
for _, def in ipairs(effects.list) do
	rows[#rows + 1] = { type = "toggle", id = "fx_" .. def.id, label = def.label, tooltip = def.tooltip,
		get = function() return effects.enabled(def.id) end, set = function(_, v) effects.set_enabled(def.id, v) end }
end
rows[#rows + 1] = { type = "text", text = S("Off until switched on. Applies to the whole world."), dim = true }

effects.screen = uikit.screen({
	name = "effects:main", title = S("Effects"), command = "effects", description = S("Open the Effects switches"),
	can = can_edit, denied = S("Only the owner or a server admin can change these."),
	rows = rows,
})

if core.get_modpath("hq") then
	hq.register_shortcut({ id = "effects", name = "Effects", command = "effects", icon = "mcl_core:water_source", short = "FX" })
end
