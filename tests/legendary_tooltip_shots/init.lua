-- A legendary sword and a legendary chestplate in the inventory; used with `lt scene` + `lt ptr move` to see the tooltip (the mod keeps running).
local function log(s) core.log("action", "[LEGTIP] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(14, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		local inv = player:get_inventory()
		local sword = legendary.make(ItemStack("mcl_tools:sword_diamond"), { theme = "zeus" })
		local chest = legendary.make(ItemStack("mcl_armor:chestplate_iron"), { theme = "thor" })
		log("made " .. tostring(sword and legendary.get(sword).name) .. " / " .. tostring(chest and legendary.get(chest).name))
		inv:set_stack("main", 1, sword); inv:set_stack("main", 2, chest)
		core.show_formspec("tester", "", player:get_inventory_formspec())
		core.after(3, function() log("SHOT_READY legtip") end)
	end)
end)
