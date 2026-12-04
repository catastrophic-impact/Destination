local storage = core.get_mod_storage()
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(pos, list, item) local n = 0; for _, s in ipairs(core.get_meta(pos):get_inventory():get_list(list) or {}) do if s:get_name():find(item) then n = n + s:get_count() end end return n end
local function nm(p) return core.get_node(p).name end
local function charge(p) return core.get_meta(p):get_int("charge") end

if storage:get_int("phase") == 1 then
	-- second server run: the generator network must still work after a restart
	core.after(3, function()
		local base = core.string_to_pos(storage:get_string("base"))
		local gen, grinder, batt = vector.offset(base, 0, 1, 0), vector.offset(base, 1, 1, 0), vector.offset(base, 0, 1, -1)
		for _, p in ipairs({ gen, grinder, batt }) do core.forceload_block(p, true) end
		core.after(3, function()
			local d0, f0 = count(grinder, "dst", "dust"), core.get_meta(gen):get_int("fuel_power")
			core.after(10, function()
				local d1 = count(grinder, "dst", "dust")
				log("DIAG restart grinder " .. nm(grinder) .. " state " .. core.get_meta(grinder):get_string("redalert_state") .. " src " .. count(grinder, "src", "raw") .. " progress " .. core.get_meta(grinder):get_float("progress"))
				log(string.format("DIAG restart: dust %d -> %d, fire %d -> %d, battery %d", d0, d1, f0, core.get_meta(gen):get_int("fuel_power"), charge(batt)))
				check("after a restart the generator still runs the grinder", d1 > d0)
				check("after a restart the battery keeps its charge", charge(batt) > 0)
				log("PERSIST_DONE"); core.request_shutdown()
			end)
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 4, 8, -6))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 54 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			core.set_timeofday(0.5); core.settings:set("time_speed", "0")
			local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
			local N = function(x, z, n, p2, y) core.set_node(P(x, z, y), { name = n, param2 = p2 or 0 }) end
			local RB, W, PW, L = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f", "redalert:wire", "mcl_redstone_lamp:lamp_off"
			local G, SOL, GR, BAT, JN = "redalert:generator", "redalert:solar", "redalert:grinder", "redalert:battery_0", "redalert:junction"
			local function ore(x, z) core.get_meta(P(x, z)):get_inventory():set_stack("src", 1, "mcl_raw_ores:raw_iron 40") end
			local function lit(x, z) return nm(P(x, z)):find("lamp_on") ~= nil end
			-- A (z=0): generator + grinder, a battery behind the generator is added later (for the restart check)
			N(0, 0, G); N(1, 0, GR); ore(1, 0); core.get_meta(P(0, 0)):get_inventory():set_stack("src", 1, "mcl_core:coal_lump 5")
			-- B (z=4): one solar panel, one grinder, no battery
			N(0, 4, SOL); N(1, 4, GR); ore(1, 4)
			-- C (z=8): one panel, two grinders: take turns
			N(0, 8, GR); N(1, 8, SOL); N(2, 8, GR); ore(0, 8); ore(2, 8)
			-- D (z=10..13): three lamps wanting power, one panel
			for _, x in ipairs({ 3, 5, 7 }) do N(x, 12, L); N(x, 11, W); N(x, 10, RB) end
			for x = 3, 7 do N(x, 13, PW) end
			N(8, 13, SOL)
			-- E (z=16..19): door and lamp, one panel: the door wins
			N(5, 18, L); N(5, 17, W); N(5, 16, RB)
			N(3, 18, "mcl_doors:iron_door_b_1"); N(3, 18, "mcl_doors:iron_door_t_1", 0, 2); N(3, 17, W); N(3, 16, RB)
			for x = 3, 5 do N(x, 19, PW) end
			N(6, 19, SOL)
			-- F (z=24): wire - junction - lamp, battery on the junction
			N(0, 24, RB); N(1, 24, W); N(2, 24, W); N(3, 24, JN); N(4, 24, L); N(3, 25, BAT); redalert.set_battery(P(3, 25), 100, false)
			-- G (z=28): repeater mid-line, power only at the lamp; G2 (z=32): the same without power
			local rp = core.dir_to_fourdir(vector.new(1, 0, 0))
			for _, z in ipairs({ 28, 32 }) do N(0, z, RB); N(1, z, W); N(2, z, "mcl_repeaters:repeater_off_1", rp); N(3, z, W); N(4, z, L) end
			N(4, 29, BAT); redalert.set_battery(P(4, 29), 100, false)
			-- H (z=36): redstone block beside a lamp (no power) stays dark; a lever beside a lamp gives a short light
			N(0, 36, RB); N(1, 36, L); N(5, 36, "mcl_lever:lever_on", 1); N(6, 36, L)
			-- K (z=40): a lever drives a piston that pushes a charged battery
			N(0, 40, "mcl_lever:lever_off", 1); N(1, 40, "mcl_pistons:piston_off", core.dir_to_facedir(vector.new(-1, 0, 0))); N(2, 40, BAT); redalert.set_battery(P(2, 40), 77, false)
			-- L (z=46): station rail with only 4 power in its battery
			for x = 0, 16 do N(x, 46, "mcl_minecarts:rail") end
			N(5, 46, "redalert:station_rail"); N(5, 45, BAT); redalert.set_battery(P(5, 45), 2, false)
			local cart
			core.after(2, function() cart = core.add_entity(P(1, 46, 1.2), "mcl_minecarts:minecart"); core.after(0.5, function() mcl_minecarts:set_velocity(cart:get_luaentity(), vector.new(1, 0, 0), 5) end) end)
			local function cx() return cart:get_pos().x - base.x end
			core.after(2, function() N(0, 40, "mcl_lever:lever_on", 1); mcl_redstone.update_node(P(1, 40)) end)

			local dust0, fire0, flips, last = nil, nil, 0, nil
			core.after(4, function()
				dust0 = { count(P(1, 0), "dst", "dust"), count(P(1, 4), "dst", "dust"), count(P(0, 8), "dst", "dust"), count(P(2, 8), "dst", "dust") }
				fire0 = core.get_meta(P(0, 0)):get_int("fuel_power")
			end)
			local function watch()
				local s = (lit(3, 12) and "1" or "0") .. (lit(5, 12) and "1" or "0") .. (lit(7, 12) and "1" or "0")
				if last and s ~= last then flips = flips + 1 end
				last = s
			end
			for i = 0, 40 do core.after(6 + i * 0.25, watch) end
			local f24
			core.after(6, function() f24 = charge(P(3, 25)) end)
			core.after(14, function() log(string.format("DIAG t=14 cart x=%.2f station state '%s'", cx(), core.get_meta(P(5, 46)):get_string("redalert_state"))) end)
			core.after(15, function()
				check("L a cart stays held when its station loses power", math.abs(cx() - 5) < 0.4, string.format("x=%.2f", cx()))
				redalert.set_battery(P(5, 45), 50, false)
			end)
			core.after(21, function() check("L it is pushed on when power returns", cx() > 7, string.format("x=%.2f", cx())) end)
			core.after(24, function()
				local d = { count(P(1, 0), "dst", "dust"), count(P(1, 4), "dst", "dust"), count(P(0, 8), "dst", "dust"), count(P(2, 8), "dst", "dust") }
				local g = {}; for i = 1, 4 do g[i] = d[i] - dust0[i] end
				local burnt = fire0 - core.get_meta(P(0, 0)):get_int("fuel_power")
				log("DIAG dust in 20 s: gen " .. g[1] .. " solar " .. g[2] .. " shared " .. g[3] .. "/" .. g[4] .. "; fire used " .. burnt)
				check("A a generator runs a grinder without any battery", g[1] >= 8)
				check("A the generator burns only what is needed (about 1 per second)", burnt >= 17 and burnt <= 23, burnt)
				check("B one solar panel runs a grinder without a battery", g[2] >= 8)
				check("C two grinders on one panel take turns and both progress", g[3] >= 4 and g[4] >= 4 and g[3] <= 6 and g[4] <= 6)
				local n = (lit(3, 12) and 1 or 0) + (lit(5, 12) and 1 or 0) + (lit(7, 12) and 1 or 0)
				check("D one panel lights exactly one of three lamps", n == 1, n)
				check("D no flickering while short", flips == 0, "changes " .. flips)
				check("E the door pays once and holds, then the lamp gets the panel", mcl_doors.is_open(P(3, 18)) and lit(5, 18), tostring(mcl_doors.is_open(P(3, 18))) .. " " .. tostring(lit(5, 18)))
				local lines = {}; for _, l in ipairs(redalert.describe(P(4, 13)) or {}) do lines[#lines + 1] = core.strip_escapes(core.get_translated_string("en", l.text)) end
				log("DIAG look at wire D: " .. table.concat(lines, " | ") .. " ; wire colour " .. core.get_node(P(4, 13)).param2)
				check("J the wire reports being short and turns yellow", table.concat(lines, " "):find("SHORT by 2") ~= nil and core.get_node(P(4, 13)).param2 == 2)
				local info = identifiable.describe(player, { kind = "node", node = core.get_node(P(1, 4)), pointed = { under = P(1, 4), above = P(1, 4, 2) } }, identifiable.get(player))
				local txt = ""; for _, l in ipairs(info.lines) do txt = txt .. core.strip_escapes(core.get_translated_string("en", l.text)) .. " | " end
				log("DIAG Identifiable on grinder B: " .. txt)
				check("J Identifiable shows the network", txt:find("Power network") ~= nil and txt:find("Demand: 1") ~= nil)
				log(string.format("DIAG F junction %s lamp %s battery %d -> %d", nm(P(3, 24)), nm(P(4, 24)), f24, charge(P(3, 25))))
				check("F a lamp behind a junction costs 1 power per second", lit(4, 24) and f24 - charge(P(3, 25)) >= 15 and f24 - charge(P(3, 25)) <= 21)
				check("G a repeater passes the signal without power of its own", lit(4, 28))
				check("G the lamp after a repeater still needs power", not lit(4, 32) and nm(P(2, 32)):find("repeater_on") ~= nil)
				check("H a redstone block beside a lamp needs power", not lit(1, 36))
				check("H a lever beside a lamp only gives a short light", not lit(6, 36))
				log("DIAG K " .. nm(P(2, 40)) .. " / " .. nm(P(3, 40)) .. " charge " .. charge(P(3, 40)))
				check("K a pushed battery keeps its charge", nm(P(3, 40)):find("battery") ~= nil and charge(P(3, 40)) == 77)
				N(0, 24, "air")
				N(0, -1, BAT) -- for the restart check
			end)
			core.after(28, function()
				log("DIAG I after the source is gone: junction " .. nm(P(3, 24)) .. " lamp " .. nm(P(4, 24)))
				check("I the junction and its lamp switch off when the signal ends", nm(P(3, 24)) == JN and not lit(4, 24))
				redalert.set_battery(P(0, -1), 60, false)
				storage:set_int("phase", 1); storage:set_string("base", core.pos_to_string(base))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
