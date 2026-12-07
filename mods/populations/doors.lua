-- Two ways villagers got stuck jumping at doors for good (found by recording them, tests/pop_sim JAM lines, desert village):
-- 1. Off the middle of an open door they touch the frame and Mineclonia makes them jump. No steering in the air, so they drift past the gap and
--    jump again. A doorway cannot be jumped over: on level ground next to a door they keep walking and steer into the gap.
-- 2. Some doors stand ACROSS the passage while marked open: villagers took them for open and ran against them. Such a door is swung and its mark
--    corrected.
local function is_door(p) return core.get_item_group(core.get_node(p).name, "door") ~= 0 end
local function solid(p)
	local def = core.registered_nodes[core.get_node(p).name]
	return not def or def.walkable
end

local function at_doorway(pos)
	local c = vector.new(math.floor(pos.x + 0.5), math.floor(pos.y + 0.6), math.floor(pos.z + 0.5))
	for dx = -1, 1 do for dz = -1, 1 do
		if is_door(vector.offset(c, dx, 0, dz)) then return true end
	end end
	return false
end

-- Does the door leaf stand across the passage? The passage is the axis without wall beside the door; unclear places count as not blocked.
function populations.door_blocks(door)
	local wall_x = solid(vector.offset(door, 1, 0, 0)) and solid(vector.offset(door, -1, 0, 0))
	local wall_z = solid(vector.offset(door, 0, 0, 1)) and solid(vector.offset(door, 0, 0, -1))
	if wall_x == wall_z then return false end
	local box = core.get_node_boxes("collision_box", door)[1]
	if not box then return false end
	local thin_x, thin_z = box[4] - box[1] < 0.5, box[6] - box[3] < 0.5
	if wall_x then return thin_z else return thin_x end
end

core.register_on_mods_loaded(function()
	local ent = core.registered_entities["mobs_mc:villager"]
	if not ent then return end
	local mob_class = mcl_mobs.mob_class

	local check_jump = ent.check_jump or mob_class.check_jump
	ent.check_jump = function(self, self_pos, moveresult)
		local target = self.movement_target
		if target and target.y - self_pos.y < 0.5 and at_doorway(self_pos) then return false end
		return check_jump(self, self_pos, moveresult)
	end

	local open_door = ent.gwp_open_and_memorize_door or mob_class.gwp_open_and_memorize_door
	ent.gwp_open_and_memorize_door = function(self, door, dtime)
		open_door(self, door, dtime)
		local p = mcl_util.get_nodepos(door)
		local node = core.get_node(p)
		if core.get_item_group(node.name, "door") == 0 or core.get_item_group(node.name, "door_iron") ~= 0 then return end
		if mcl_doors.is_open(p) and populations.door_blocks(p) then
			core.registered_nodes[node.name].on_rightclick(vector.new(p), node, self) -- swings the leaf and marks it closed...
			for dy = 0, 1 do core.get_meta(vector.offset(p, 0, dy, 0)):set_int("is_open", 1) end -- ...but it is open now
		end
	end
end)
