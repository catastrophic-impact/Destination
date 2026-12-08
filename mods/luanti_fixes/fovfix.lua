-- Zoom key fix. Mineclonia's playerphysics sets the player's FOV with player:set_fov(product, true) every time a "fov" factor
-- (sprinting, speed effects, ...) is added or removed, and never clears it again: after the last factor is gone the server still
-- sends fov = 1 (a multiplier of 1), which the engine counts as "the game controls the FOV" and answers the zoom key (Z) with
-- "Zoom currently disabled by game or mod". Here: when the last factor is removed and nothing else changes the FOV, clear the override.
local pp = rawget(_G, "playerphysics")
if not pp or not pp.remove_physics_factor then return end
local orig = pp.remove_physics_factor
pp.remove_physics_factor = function(player, attribute, id, ...)
	local r = orig(player, attribute, id, ...)
	if attribute == "fov" and player.is_player and player:is_player() then
		local fov, multiplier = player:get_fov()
		if multiplier and fov and math.abs(fov - 1) < 1e-4 then player:set_fov(0, false, 0.1) end
	end
	return r
end

-- Diagnostic: /fovstate tells why Z (zoom) does or does not work. The client disables Z when zoom_fov < 0.001 or the server FOV override is > 0.
core.register_chatcommand("fovstate", {
	description = "Shows why the zoom key (Z) works or not",
	func = function(name)
		local p = core.get_player_by_name(name)
		if not p then return false, "no player" end
		local fov, mult = p:get_fov()
		local zf = p:get_properties().zoom_fov or 0
		local why = {}
		if zf < 0.001 then why[#why + 1] = "zoom_fov is 0 (set by a mod)" end
		if (fov or 0) > 0 then why[#why + 1] = "the server sets the FOV to " .. tostring(fov) .. (mult and " (multiplier: sprint or an effect)" or " (absolute)") end
		return true, ("zoom_fov=%s fov=%s multiplier=%s physics=%s -> Z %s"):format(zf, tostring(fov), tostring(mult),
			p:get_meta():get_string("playerphysics:physics"), #why == 0 and "should work" or ("DISABLED: " .. table.concat(why, "; ")))
	end,
})
