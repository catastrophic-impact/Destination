-- Arm pose of the people: arms hang down unless the villager holds something, and swing against the legs while walking.
-- (the body is the zombie's, see zombie.lua; the swing is done here because the zombie's walk cycle keeps its arms still)
populations.ARM_SWING_SIGN = -1 -- verified by screenshot (tests/pop_arm_shots): +1 swung each arm WITH its same-side leg

core.register_on_mods_loaded(function()
	local ent = core.registered_entities["mobs_mc:villager"]
	if not ent then return end
	-- Arms hang down unless the villager holds something (the zombie's forward arms suit a held sword).
	local ARM_DOWN = { rotation = { vec = vector.apply(vector.new(-90, 0, 0), math.rad), absolute = false } }
	local function set_pose(self, down)
		if self._pop_arms_down == down then return end
		self._pop_arms_down = down
		for _, bone in ipairs({ "arm.left", "arm.right" }) do
			if down then self.object:set_bone_override(bone, ARM_DOWN) else self.object:set_bone_override(bone, {}) end
		end
	end
	populations.set_pose = set_pose
	local orig_custom = ent.do_custom
	ent.do_custom = function(self, dtime)
		local r = orig_custom and orig_custom(self, dtime)
		if self._pop then
			local w = self.get_wielditem and self:get_wielditem()
			local down = not w or w:is_empty()
			local anim = self._current_animation
			if down and (anim == "walk" or anim == "run") then
				-- The zombie's walk cycle keeps its arms still: swing them against the legs (leg curve measured from the b3d: left leg +33 .. -46 degrees, period 40 frames).
				local ph = self._pop_phase
				if not ph then ph = 1; self._pop_arms_down = "swing" end
				self._pop_arm_t = (self._pop_arm_t or 0) + dtime
				if self._pop_arm_t >= 0.1 then
					local _, fps = self.object:get_animation()
					local ahead = ph + (fps or 24) * self._pop_arm_t
					self._pop_phase = ahead % 40
					local leg = -40 * math.sin(2 * math.pi * (ahead - 21) / 40)
					local sw = populations.ARM_SWING_SIGN * leg * 0.9
					local function rot(v) return { rotation = { vec = vector.apply(vector.new(v, 0, 0), math.rad), absolute = false, interpolation = 0.1 } } end
					self.object:set_bone_override("arm.left", rot(-90 - sw))
					self.object:set_bone_override("arm.right", rot(-90 + sw))
					self._pop_arm_t = 0
				end
			else
				self._pop_phase = nil
				set_pose(self, down)
			end
		end
		return r
	end
end)
