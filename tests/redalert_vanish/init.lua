-- A sentry bot survives its area unloading: the player leaves and returns, the same bot is there. The black box logs every way a bot leaves.
local function log(s) core.log("action", "[VANISH_TEST] " .. s) end
local B = redalert.bots
local function where(e)
	local p = e.object and e.object:get_pos()
	return p and core.pos_to_string(p, 1) or "no-pos"
end
local function trace() return (debug.traceback("", 3):gsub("%s+", " "):gsub("%S*/mods/", ""):sub(1, 600)) end
---------------------------------------------------------------- black box
core.register_on_mods_loaded(function()
	local def = core.registered_entities[B.SENTRY]
	for _, name in ipairs({ "on_deactivate", "on_die", "safe_remove", "kill_me", "on_death" }) do
		local f = def[name] or mcl_mobs.mob_class[name]
		if f then
			def[name] = function(self, a, ...)
				log(("BOX %s arg=%s at %s health=%s rig=%s %s"):format(name, (type(a) == "table" and "table" or tostring(a)), where(self), tostring(self.health), tostring(self._vanish_rig), trace()))
				return f(self, a, ...)
			end
		end
	end
end)
local hooked = false
local function hook_remove(obj)
	if hooked then return end
	hooked = true
	local mt = getmetatable(obj)
	local f = mt.remove
	mt.remove = function(o, ...)
		local l = o:get_luaentity()
		if l and l.name == B.SENTRY then log("BOX remove() health=" .. tostring(l.health) .. " rig=" .. tostring(l._vanish_rig) .. " " .. trace()) end
		return f(o, ...)
	end
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local home = vector.round(player:get_pos())
		local post = vector.offset(home, 3, 0, 3)
		local o = B.deploy(ItemStack(B.ITEM), post, "tester")
		hook_remove(o)
		local e = o:get_luaentity()
		B.set_battery(e, redalert.cell_set(ItemStack("redalert:cell_gold"), 123))
		e.health, e._vanish_rig = 31, 1
		core.after(3, function()
			player:set_pos(vector.offset(home, 400, 5, 0))
			core.after(15, function()
				log((e.object:get_pos() == nil and "PASS " or "FAIL ") .. "player away: the old reference to the bot is dead")
				player:set_pos(home)
				core.after(10, function()
					local found = {}
					for _, obj in ipairs(core.get_objects_inside_radius(post, 12)) do local l = obj:get_luaentity(); if l and l.name == B.SENTRY then found[#found + 1] = l end end
					local f = found[1]
					log(((#found == 1 and B.charge(f) == 123 and f.health == 31 and f._ra_owner == "tester") and "PASS " or "FAIL ")
						.. "player back: the same bot is there (count " .. #found .. (f and (" charge " .. B.charge(f) .. " health " .. f.health) or "") .. ")")
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
