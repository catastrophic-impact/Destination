-- The robot: model, hovering float, facing, arm swing and the tool in its hand.
local B = ...
local HOVER = -2.4 -- model units (10 = 1 node): the robot's feet hover just above the rail
local SWING = math.rad(-110) -- the arm, forward and up
local ARM = "arm_left" -- the model's name; seen in game it is the robot's right arm (+x when it faces +z)
function redalert.swing_arm(obj, down, up)
	local function turn(x, t) obj:set_bone_override(ARM, { rotation = { vec = vector.new(x, 0, 0), interpolation = t, absolute = false } }) end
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
local AIM = math.rad(-90) -- level, at the target
local function aim(e, spec)
	local up = spec.aims(e) == true
	if up == (e._ra_aiming == true) then return end
	e._ra_aiming = up
	e.object:set_bone_override(ARM, { rotation = { vec = vector.new(up and AIM or 0, 0, 0), interpolation = 0.2, absolute = false } })
end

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

-- The tool slot's item, shown in the right hand (only a picture: the real stack stays in the slot). It hangs on the arm bone, so it
-- floats, turns and swings with the arm.
local HELD = "redalert:bot_held"
core.register_entity(HELD, {
	initial_properties = { visual = "wielditem", wield_item = "mcl_core:barrier", visual_size = { x = 0.3, y = 0.3 },
		physical = false, pointable = false, static_save = false },
	on_step = function(self) if not self.object:get_attach() then self.object:remove() end end,
})
-- arm bone space: the shoulder is 0, the hand about 6 below it, +z is ahead
local GRIP = { pos = vector.new(0, -4.2, 1.8), rot = vector.new(90, 0, 90) } -- tools: head ahead and up, blade down
-- bow and crossbow pictures point to their top left: turned to point along the arm (down at rest, ahead when it shoots)
local SHOOTER = { pos = vector.new(0, -6.5, 0), rot = vector.new(90, 135, -90) }

local function hold(e)
	local st = redalert.cart_tool(e, "tool")
	local name = st and st:get_name()
	local obj = e._ra_held
	if obj and not obj:is_valid() then obj = nil end
	if obj and name == e._ra_held_name then return end
	if not name then
		if obj then obj:remove() end
		e._ra_held = nil
		return
	end
	obj = obj or core.add_entity(e.object:get_pos(), HELD)
	if not obj then return end
	obj:set_properties({ wield_item = name })
	local grip = name:find("^mcl_bows:") and SHOOTER or GRIP
	obj:set_attach(e.object, ARM, grip.pos, grip.rot)
	e._ra_held, e._ra_held_name = obj, name
end

B.look = {
	mesh = "redalert_bot.b3d",
	selectionbox = { -0.4, -0.45, -0.4, 0.4, 1.45, 0.4 },
	step = without_animation,
	after = function(spec, e, dtime) face(e, spec); animate(e, spec, dtime); aim(e, spec); hold(e) end,
}
