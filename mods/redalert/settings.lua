-- /redalert (and the HQ shortcut): Red Alert settings of this world. Only operators (and the owner of a single-player world) change them.
local S = core.get_translator("redalert")
local function can_edit(name) return core.check_player_privs(name, "server") or core.is_singleplayer() end

redalert.settings_screen = uikit.screen({
	name = "redalert:settings", title = S("Red Alert"), width = 10,
	can = can_edit, denied = S("Only the world owner or an operator can change this."),
	rows = {
		{ type = "toggle", id = "robot_look", label = S("Show Sentry Cart as a robot"),
			get = function() return redalert.cart_look() == "bot" end,
			set = function(_, v) redalert.set_cart_look(v and "bot" or "cart") end },
		{ type = "text", text = S("Off shows a red cart. Same behaviour."), dim = true },
	},
})

core.register_chatcommand("redalert", {
	description = S("Red Alert settings"),
	func = function(name) redalert.settings_screen.show(name); return true end,
})

if core.get_modpath("hq") then
	hq.register_shortcut({ id = "redalert", name = "Red Alert", command = "redalert", icon = "redalert:battery_0", short = "RA" })
end
