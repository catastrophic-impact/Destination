-- Far walks (to the job site, bell, home; Mineclonia's generate_wander_to) go in hops of up to 15 blocks. When a hop target cannot be reached
-- (no route is found) the session keeps retrying the same target (5 retries, seconds apart) and phase 0 only reacts to "arrived": the villager stood
-- still until the 60 s timeout and then gave up its job site (found by recording a village: tests/pop_sim STUCK with act=_wandering_to_job_site,
-- route=nil, path_requested=3). Here a hop whose first route search failed is dropped so the next step picks another hop target.
populations.hop_fix_enabled = true -- tests switch it off to compare
populations.hops_dropped = 0
core.register_on_mods_loaded(function()
	local ent = core.registered_entities["mobs_mc:villager"]
	if not ent then return end
	for _, spec in ipairs({ { "wander_to_job_site", "_wandering_to_job_site" }, { "wander_to_bell", "_wander_to_bell" }, { "wander_home", "_wander_home" } }) do
		local fname, activity = spec[1], spec[2]
		local orig = ent[fname] or mcl_mobs.mob_class[fname]
		if orig then
			ent[fname] = function(self, self_pos, dtime)
				local s = self._navigation_session
				if populations.hop_fix_enabled and self[activity] == 0 and s and s.path_requested and s.path_requested >= 1
						and not self.waypoints and not self.pathfinding_context then
					self._navigation_session = nil
					populations.hops_dropped = populations.hops_dropped + 1
				end
				return orig(self, self_pos, dtime)
			end
		end
	end
end)
