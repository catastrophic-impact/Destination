-- /op <name> and /deop <name>: one command for the moderator bundle (server, kick, ban, password, rollback), like Minecraft's /op.
-- Only someone who holds "privs" can run them: the server owner (the `name` setting) and the player in singleplayer. Other privileges are not part of the bundle.
local OP = { "server", "kick", "ban", "password", "rollback" }

local function set_op(caller, param, on)
	local target = param:match("^%s*(%S+)%s*$")
	if not target then return false, "Usage: /" .. (on and "op" or "deop") .. " <player name>" end
	if not core.player_exists(target) then return false, "Unknown player: " .. target end
	local privs = core.get_player_privs(target)
	for _, p in ipairs(OP) do privs[p] = on or nil end
	core.set_player_privs(target, privs)
	local verb = on and "is now an operator" or "is no longer an operator"
	if target ~= caller and core.get_player_by_name(target) then
		core.chat_send_player(target, on and "You are now an operator." or "You are no longer an operator.")
	end
	return true, target .. " " .. verb .. " (" .. table.concat(OP, ", ") .. ")."
end

core.register_chatcommand("op", {
	params = "<player name>", description = "Make a player an operator (server, kick, ban, password, rollback)", privs = { privs = true },
	func = function(caller, param) return set_op(caller, param, true) end,
})
core.register_chatcommand("deop", {
	params = "<player name>", description = "Remove operator status (server, kick, ban, password, rollback)", privs = { privs = true },
	func = function(caller, param) return set_op(caller, param, false) end,
})
