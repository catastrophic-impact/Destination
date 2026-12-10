-- One bot per rail path, and no bot where a cart is. A path is every rail cell connected to a cell through neighbouring rails (one block up or down allowed);
-- a gap, a hopper or a chest in the line ends it. The search stops at LIMIT cells (a bigger path is not searched further).
local B = ...
local S = B.S
local LIMIT = 400
local SIDES = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local hash = core.hash_node_position

local function is_rail(pos) return core.get_item_group(core.get_node(pos).name, "rail") > 0 end

-- the cells of the path through start (a set: hash -> true)
function B.path_cells(start)
	local seen, queue, n = { [hash(start)] = true }, { start }, 1
	local i = 1
	while queue[i] and n < LIMIT do
		local c = queue[i]; i = i + 1
		for _, s in ipairs(SIDES) do
			for dy = -1, 1 do
				local p = vector.offset(c, s.x, dy, s.z)
				local h = hash(p)
				if not seen[h] and is_rail(p) then seen[h] = true; queue[#queue + 1] = p; n = n + 1 end
			end
		end
	end
	return seen
end

-- is there a vehicle on the path through pos that blocks a new one? A bot is blocked by any cart or bot; a cart only by a bot.
-- (only vehicles in loaded ground are known)
function B.path_blocked(pos, new_is_bot)
	local cells = B.path_cells(pos)
	for _, le in pairs(core.luaentities) do
		if le.name and le.name:find("minecart$") and le.object:get_pos() then
			local spec = redalert.carts[le.name]
			local is_bot = spec and spec.look ~= nil
			if new_is_bot or is_bot then
				local p = vector.round(le.object:get_pos())
				for dy = -1, 1 do if cells[hash(vector.offset(p, 0, dy, 0))] then return true end end
			end
		end
	end
	return false
end

-- called by the cart placement: may this vehicle be set down on this rail?
function redalert.can_place_vehicle(pos, placer, new_is_bot)
	if B.path_blocked(pos, new_is_bot) then
		if placer and placer:is_player() then
			core.chat_send_player(placer:get_player_name(), new_is_bot and S("There is already a cart or bot on this rail path.") or S("There is already a bot on this rail path."))
		end
		return false
	end
	return true
end
