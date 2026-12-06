local function log(s) core.log("action", "[PQ_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function popup(player) for _, h in pairs(player:hud_get_all()) do if h.name == "award_bg" then return true end end return false end
local sounds = 0
local later = {} -- registered after peaceandquiet loaded: must still run while popups are hidden
awards.register_on_unlock(function(_, def) later[#later + 1] = def.name or true end)
local xp = 0
local orig_xp = mcl_experience.throw_xp
mcl_experience.throw_xp = function(pos, n) xp = xp + n return orig_xp(pos, n) end
local orig = core.sound_play
core.sound_play = function(s, p, ...) if type(s) == "table" and (s.name == "awards_ui_toast_in" or s.name == "awards_challenge_complete") then sounds = sounds + 1 end return orig(s, p, ...) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(18, function()
		local n = "tester"
		check("default: advancement popups hidden", peaceandquiet.hides_advancements(n) == true)
		awards.unlock(n, "mcl:buildPickaxe")
		check("hidden: award still unlocked", mcl_achievements.award_unlocked(n, "mcl:buildPickaxe"))
		check("hidden: no popup and no sound", not popup(player) and sounds == 0, tostring(sounds))
		check("hidden: callbacks registered after ours still run", #later == 1, tostring(#later))
		awards.unlock(n, "mcl:snipeSkeleton") -- a Challenge with 50 xp
		check("hidden challenge: no popup and no sound", not popup(player) and sounds == 0, tostring(sounds))
		check("hidden challenge: xp reward still given", xp == 50, tostring(xp))
		for _, f in ipairs(core.registered_on_player_receive_fields) do f(player, "peaceandquiet:main", { hide_adv = "false" }) end
		check("screen turns it off", peaceandquiet.hides_advancements(n) == false)
		awards.unlock(n, "mcl:buildFurnace")
		check("shown: popup appears and sound plays", popup(player) and sounds == 1, tostring(sounds))
		for _, f in ipairs(core.registered_on_player_receive_fields) do f(player, "peaceandquiet:main", { hide_adv = "true" }) end
		check("screen turns it back on", peaceandquiet.hides_advancements(n) == true)
		check("screen builds", core.registered_chatcommands["peaceandquiet"].func(n, "") == true)
		log("SCENARIO_DONE"); core.request_shutdown("done")
	end)
end)
