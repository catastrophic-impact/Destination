-- Mineclonia runs the mcl_damage "on damage" callbacks only for entity victims (mcl_util.deal_damage), never for players, so mods listening
-- there (legendary "when hurt" gear, pets defending their owner, area weapons ...) never heard of a player being hit. mcl_damage.damage_player
-- is the one function all of Mineclonia's player damage goes through: run the callbacks after it, with the health really lost. As for mobs,
-- a killing blow runs only the death callbacks (Mineclonia already does that for players).
local damage_player = mcl_damage.damage_player
function mcl_damage.damage_player(player, amount, mcl_reason)
	local meta = player:get_meta()
	local hp, before = player:get_hp(), meta:get_float("mcl_health")
	if math.ceil(before) ~= hp then before = hp end -- Mineclonia resets it the same way
	damage_player(player, amount, mcl_reason)
	if amount <= 0 or hp <= 0 or player:get_hp() <= 0 then return end
	local lost = before - meta:get_float("mcl_health")
	if lost > 0 then mcl_damage.run_damage_callbacks(player, lost, mcl_reason) end
end
