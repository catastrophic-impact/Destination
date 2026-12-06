-- Mending is removed from the game (design decision: no XP repair; repair is anvil/grindstone only).
-- The registration cannot be deleted (mcl_shields, loaded later, indexes mcl_enchanting.enchantments.mending), so it is made inert instead:
-- no item type supports it (secondary = {}), it is out of the creative catalog, never tradable, and mcl_enchanting.enchant() ignores it
-- (covers the vault's "mending" book list). The XP hook in enchantments.lua then never finds an item to repair.
if mcl_enchanting and mcl_enchanting.enchantments and mcl_enchanting.enchantments.mending then
	local m = mcl_enchanting.enchantments.mending
	m.secondary, m.primary = {}, {}
	m.inv_tool_tab, m.inv_combat_tab, m.tradable, m.treasure = false, false, false, false
	local orig_enchant = mcl_enchanting.enchant
	mcl_enchanting.enchant = function(itemstack, enchantment, level)
		if enchantment == "mending" then return itemstack end
		return orig_enchant(itemstack, enchantment, level)
	end
end
