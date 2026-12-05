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
