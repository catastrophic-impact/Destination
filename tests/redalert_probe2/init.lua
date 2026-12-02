local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end

local d = table.copy(core.registered_nodes["mcl_minecarts:rail"])
d.name = nil; d.description = "Slow test rail"; d._rail_acceleration = -1.5
core.register_node("redalert_probe2:slow", d)
log("DIAG plain rail groups: " .. dump(core.registered_nodes["mcl_minecarts:rail"].groups):gsub("%s+", " "))

local function count(inv) local n = 0 for i = 1, inv:get_size("main") do n = n + inv:get_stack("main", i):get_count() end return n end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 40 do for y = 0, 8 do for z = -3, 24 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			-- A: load. rail at (0,1,0); hopper above it (0,2,0); chest above that (0,3,0) full of cobble; chest cart on the rail
			core.set_node(P(0, 1, 0), { name = "mcl_minecarts:rail" })
			core.set_node(P(0, 2, 0), { name = "mcl_hoppers:hopper" })
			core.set_node(P(0, 3, 0), { name = "mcl_chests:chest_small" })
			core.get_meta(P(0, 3, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble 20"))
			local cart = core.add_entity(P(0, 1.2, 0), "mcl_minecarts:chest_minecart")
			-- B: unload. rail at (6,2,0) on top of a hopper (6,1,0) over a chest (6,0.. no: chest at (6,1,... use y levels) 
			core.set_node(P(6, 1, 0), { name = "mcl_hoppers:hopper" })
			core.set_node(P(6, 0, 0), { name = "mcl_chests:chest_small" }) -- replaces the stone floor cell
			core.set_node(P(6, 2, 0), { name = "mcl_minecarts:rail" })
			local cart2 = core.add_entity(P(6, 2.2, 0), "mcl_minecarts:chest_minecart")
			local le2 = cart2 and cart2:get_luaentity()
			if le2 then
				local inv2 = mcl_entity_invs.load_inv(le2, 27); inv2:set_stack("main", 1, ItemStack("mcl_core:cobble 20")); mcl_entity_invs.save_inv(le2)
			end
			-- C: speed. strip z=10 plain (x 0..30); strip z=14 plain 0..9, slow 10..19, plain 20..30
			for x = 0, 30 do
				core.set_node(P(x, 1, 10), { name = "mcl_minecarts:rail" })
				core.set_node(P(x, 1, 14), { name = (x >= 10 and x <= 19) and "redalert_probe2:slow" or "mcl_minecarts:rail" })
			end
			local c1 = core.add_entity(P(0, 1.2, 10), "mcl_minecarts:minecart")
			local c2 = core.add_entity(P(0, 1.2, 14), "mcl_minecarts:minecart")
			core.after(1, function()
				mcl_minecarts:set_velocity(c1:get_luaentity(), vector.new(1, 0, 0), 5)
				mcl_minecarts:set_velocity(c2:get_luaentity(), vector.new(1, 0, 0), 5)
			end)
			core.after(8, function()
				local p1, p2 = c1:get_pos(), c2:get_pos()
				log(string.format("DIAG speed: plain strip stopped at x=%.1f, mixed strip (slow 10..19) stopped at x=%.1f", p1.x - base.x, p2.x - base.x))
				check("slow rail makes the cart stop earlier", p2.x < p1.x - 1)
				check("a cart rode over plain->slow->plain rails without derailing", p2.x > 10 - 0.5)
				local le = cart:get_luaentity()
				local inv = mcl_entity_invs.load_inv(le, 27)
				local n = count(inv)
				local chestinv = core.get_meta(P(0, 3, 0)):get_inventory()
				log("DIAG load: chest cart holds " .. n .. ", source chest holds " .. count(chestinv))
				check("hopper above a rail fills a chest cart", n > 0)
				local inv2 = mcl_entity_invs.load_inv(cart2:get_luaentity(), 27)
				local out = core.get_meta(P(6, 0, 0)):get_inventory()
				log("DIAG unload: cart2 holds " .. count(inv2) .. ", target chest holds " .. count(out) .. ", rail node=" .. core.get_node(P(6, 2, 0)).name)
				check("hopper below a rail empties a chest cart", count(out) > 0)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
