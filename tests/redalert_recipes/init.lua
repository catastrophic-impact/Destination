local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local C, R, W, I = "mcl_copper:copper_ingot", "mcl_redstone:redstone", "redalert:wire", "mcl_core:iron_ingot"
local S = "mcl_core:stone"
local function craft(grid)
	local items = {}
	for i = 1, 9 do items[i] = ItemStack(grid[i] or "") end
	local out = core.get_craft_result({ method = "normal", width = 3, items = items }).item
	return out:get_name() .. " " .. out:get_count()
end
core.register_on_mods_loaded(function()
	core.after(1, function()
		for _, c in ipairs({
			{ "redalert:wire 4", { "", C, "", "", R } },
			{ "redalert:station_rail 1", { "", W, "", "", "mcl_minecarts:rail", "", "", R } },
			{ "redalert:frame 2", { "", W, "", S, "", S, "", R } },
			{ "redalert:junction 1", { "", W, "", "", "mcl_core:stonebrick", "", "", R } },
			{ "redalert:power_hopper 1", { "", R, "", "", "mcl_hoppers:hopper", "", "", I } },
			{ "redalert:chest_cart 1", { "", "", "", R, "mcl_chests:chest", R, "", "mcl_minecarts:minecart" } },
		}) do
			local want, grid = c[1], c[2]
			local got = craft(grid)
			check("shape crafts " .. want, got == want, got)
			local packed = {} -- the same ingredients pushed together from the first slot, upside down
			for i = 9, 1, -1 do if (grid[i] or "") ~= "" then packed[#packed + 1] = grid[i] end end
			got = craft(packed)
			check("shuffled does not craft " .. want, got ~= want, got)
		end
		log("SCENARIO_DONE"); core.request_shutdown()
	end)
end)
