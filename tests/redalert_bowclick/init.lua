-- scene: a netherite power bow in hand; once a shot is paid for, a netherite power crossbow. Logs the wielded item on every change.
local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		local function weapon(n) return redalert.gear_set(ItemStack("redalert:power_" .. n), 100) end
		local inv = player:get_inventory()
		inv:set_list("main", {})
		inv:set_stack("main", 1, weapon("bow_netherite"))
		for i, n in ipairs({ "bow_copper", "bow_iron", "bow_gold", "bow_diamond", "crossbow_copper", "crossbow_iron", "crossbow_gold", "crossbow_netherite" }) do inv:set_stack("main", i + 1, weapon(n)) end
		player:set_look_vertical(0); player:set_look_horizontal(0)
		local last, swapped = "", false
		local function watch()
			local w = player:get_wielded_item()
			local now = w:get_name() .. " " .. redalert.gear_charge(w)
			if now ~= last then last = now; log("WIELD " .. now) end
			if not swapped and redalert.gear_charge(w) == 98 then
				swapped = true
				core.after(3, function() player:set_wielded_item(weapon("crossbow_netherite")) end)
			end
			core.after(0.1, watch)
		end
		watch()
		local lastanim = ""
		local function anim() -- the pose the server gave the player's body while the right button is held
			local c = player:get_player_control()
			local r, sp = player:get_animation()
			local a = ("RMB=%s item=%s anim=%s-%s speed=%s"):format(tostring(c.place or c.RMB), player:get_wielded_item():get_name(), tostring(r and r.x), tostring(r and r.y), tostring(sp))
			if a ~= lastanim then lastanim = a; log("ANIM " .. a) end
			core.after(0.2, anim)
		end
		anim()
		core.after(2, function() log("SHOT_READY bows") end)
	end)
end)
