-- The robot: model, hovering float, facing and arm swing.
local B = ...
local HOVER = -2.4 -- model units (10 = 1 node): the robot's feet hover just above the rail
local SWING = math.rad(-110) -- the arm, forward and up
function redalert.swing_arm(obj, down, up)
	local function turn(x, t) obj:set_bone_override("arm_right", { rotation = { vec = vector.new(x, 0, 0), interpolation = t, absolute = false } }) end
	turn(SWING, down or 0.12)
	core.after((down or 0.12) + 0.06, function() if obj:is_valid() then turn(0, up or 0.25) end end)
end

-- The robot (bone "body") faces the way it rides, or what it works on (spec.look_at(e) -> position) while riding
-- on. The cart object keeps its own rail yaw, so the bone holds the difference. Carts never turn.
local TAU = 2 * math.pi
local function face(e, spec)
	local v, pos = e.object:get_velocity(), e.object:get_pos()
	if math.abs(v.x) + math.abs(v.z) > 0.1 then e._ra_face = vector.new(v.x, 0, v.z) end
	local at = spec.look_at(e)
	local dir = at and vector.subtract(at, pos) or e._ra_face
	local yaw = e.object:get_yaw()
	local turn = dir and (yaw - core.dir_to_yaw(dir)) % TAU or 0
	local old = e._ra_turn
	if old and math.abs((turn - old + math.pi) % TAU - math.pi) < 0.05 then return end
	-- smooth, except when the cart itself just turned (a corner): then the bone must follow at once
	local smooth = old and yaw == e._ra_yaw and 0.2 or 0
	e._ra_turn, e._ra_yaw = turn, yaw
	e.object:set_bone_override("body", { position = { vec = vector.new(0, HOVER, 0), interpolation = 0, absolute = false },
		rotation = { vec = vector.new(0, turn, 0), interpolation = smooth, absolute = false } })
end

-- The float is the model's own animation, started once and played smoothly by each player's game; at work the arm swings slowly.
local function animate(e, spec, dtime)
	if not e._ra_floating then
		e._ra_floating = true
		e.object:set_animation({ x = 0, y = 60 }, 20, 0, true)
	end
	if not (spec.swings(e) and spec.look_at(e)) then return end
	e._ra_swing = (e._ra_swing or 0) - dtime
	if e._ra_swing <= 0 then
		e._ra_swing = 1
		redalert.swing_arm(e.object, 0.35, 0.45)
	end
end

-- The stock cart step sets the animation as it rides (the tilt frames of the cart model), which would stop the float. While that step
-- runs for a bot, its object ignores set_animation; every other call goes to the real object.
local function without_animation(step, self, dtime)
	local real = self.object
	self.object = setmetatable({}, { __index = function(_, k)
		if k == "set_animation" then return function() end end
		return function(_, ...) return real[k](real, ...) end
	end })
	local ok, err = pcall(step, self, dtime)
	self.object = real
	if not ok then error(err, 0) end
end

B.look = {
	mesh = "redalert_bot.b3d",
	selectionbox = { -0.4, -0.45, -0.4, 0.4, 1.45, 0.4 },
	step = without_animation,
	after = function(spec, e, dtime) face(e, spec); animate(e, spec, dtime) end,
}
