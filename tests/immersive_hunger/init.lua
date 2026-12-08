-- ~40 s. Run: lt test immersive_hunger --no-restart --conf "enable_damage = true"
local function log(s) core.log("action", "[IMMH_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local n = "tester"
		local F = "immersive_survival:starving"
		log("difficulty=" .. tostring(mcl_vars.difficulty) .. " creative=" .. tostring(core.is_creative_enabled(n)) .. " hunger.active=" .. tostring(mcl_hunger.active))
		-- hunger 10: heals
		mcl_hunger.set_hunger(p, 10); mcl_hunger.set_saturation(p, 0); p:set_hp(10)
		core.after(5.5, function()
			check("hunger 10: healed 1 hp in ~5 s", mcl_damage.get_hp(p) >= 11, tostring(mcl_damage.get_hp(p)))
			check("hunger 10: no speed penalty", playerphysics.get_physics_factor(p, "speed", F) == nil)
			-- hunger 1: still heals
			mcl_hunger.set_hunger(p, 3); mcl_hunger.set_saturation(p, 0); p:set_hp(10)
			core.after(5.5, function()
				check("hunger 3: heals", mcl_damage.get_hp(p) >= 11, tostring(mcl_damage.get_hp(p)))
				-- hunger 0: no healing, speed halved
				mcl_hunger.set_hunger(p, 0); p:set_hp(10)
				core.after(5.5, function()
					check("hunger 0: speed factor 0.5", playerphysics.get_physics_factor(p, "speed", F) == 0.5, tostring(playerphysics.get_physics_factor(p, "speed", F)))
					check("hunger 0: hp unchanged (not healed, not starved)", mcl_damage.get_hp(p) == 10, tostring(mcl_damage.get_hp(p)))
					local r = mcl_damage.run_modifiers(p, 5, { type = "starve", flags = {} })
					check("starve damage modifier gives 0", r == 0, tostring(r))
					local r2 = mcl_damage.run_modifiers(p, 5, { type = "fall", flags = {} })
					check("other damage unchanged", r2 > 0, tostring(r2))
					mcl_hunger.set_hunger(p, 15)
					core.after(1, function()
						check("fed again: speed factor gone", playerphysics.get_physics_factor(p, "speed", F) == nil)
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
