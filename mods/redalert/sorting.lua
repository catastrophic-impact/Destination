-- Power Hopper sorting. Five sample slots (list "filter") mark which items the hopper takes in; empty = everything. A sample is
-- only a mark (the item name, so wear does not matter): nothing is used up or handed out. It filters what the hopper pulls from
-- its mouth (containers and carts) and what other hoppers push into it; players put in anything by hand.
local M = {}
local SLOTS = 5

function M.filtering(pos) return not core.get_meta(pos):get_inventory():is_empty("filter") end
function M.accepts(pos, name)
	local inv = core.get_meta(pos):get_inventory()
	return inv:is_empty("filter") or inv:contains_item("filter", name)
end

-- the first matching stack of a list that fits into the hopper at pos
local function slot_for(pos, sinv, list)
	local hinv = core.get_meta(pos):get_inventory()
	for i = 1, sinv:get_size(list) do
		local stack = sinv:get_stack(list, i)
		if not stack:is_empty() and M.accepts(pos, stack:get_name()) and hinv:room_for_item("main", stack:peek_item()) then return i end
	end
end

-- the node positions holding the items of a container (both halves of a large chest)
local function halves(from, node, ctype)
	if ctype ~= 5 and ctype ~= 6 then return { from } end
	local other = mcl_util.get_double_container_neighbor_pos(from, node.param2, ctype == 5 and "left" or "right")
	return { from, other }
end

-- where a filtering hopper at pos would take from the container at from: position and list and slot, or "composter"
local function source(from, pos)
	local node = core.get_node(from)
	local ctype = core.get_item_group(node.name, "container")
	if core.get_item_group(node.name, "composter") > 0 then
		local hinv = core.get_meta(pos):get_inventory()
		if node.name == "mcl_composters:composter_ready" and M.accepts(pos, "mcl_bone_meal:bone_meal") and hinv:room_for_item("main", "mcl_bone_meal:bone_meal") then return "composter" end
		return nil
	end
	local lists
	if ctype == 4 then
		lists = { "dst" }
		if not mcl_util.is_fuel(core.get_meta(from):get_inventory():get_stack("fuel", 1)) then lists[2] = "fuel" end -- an emptied bucket
	elseif core.get_item_group(node.name, "brewing_stand") > 0 then lists = { "stand" }
	elseif ctype == 2 or ctype == 3 or ctype == 5 or ctype == 6 then lists = { "main" }
	else return nil end -- containers with rules of their own (chiseled bookshelf) are left alone while filtering
	for _, p in ipairs(halves(from, node, ctype)) do
		local sinv = core.get_meta(p):get_inventory()
		for _, list in ipairs(lists) do
			local slot = slot_for(pos, sinv, list)
			if slot then return p, list, slot end
		end
	end
end
function M.can_pull(from, pos) return source(from, pos) ~= nil end
-- take one matching item out of the container at from
function M.pull(from, pos)
	local p, list, slot = source(from, pos)
	if not p then return false end
	local def = core.registered_nodes[core.get_node(from).name]
	if p == "composter" then def._on_hopper_out(from, pos) return true end
	local ok = mcl_util.move_item(core.get_meta(p):get_inventory(), list, slot, core.get_meta(pos):get_inventory(), "main")
	if ok then
		mcl_redstone.update_comparators(vector.copy(p))
		if def._after_hopper_out then def._after_hopper_out(from) end
	end
	return ok
end

-- other hoppers pushing in (they ask _mcl_allow_hopper_in first, then _on_hopper_in; without samples the usual move runs)
function M.allow_hopper_in(from, pos)
	return not M.filtering(pos) or slot_for(pos, core.get_meta(from):get_inventory(), "main") ~= nil
end
function M.on_hopper_in(from, pos)
	if not M.filtering(pos) then return false end
	local sinv = core.get_meta(from):get_inventory()
	local slot = slot_for(pos, sinv, "main")
	return slot ~= nil and mcl_util.move_item(sinv, "main", slot, core.get_meta(pos):get_inventory(), "main")
end

---------------------------------------------------------------- the sample slots in the window
local function mark(pos, index, stack)
	core.get_meta(pos):get_inventory():set_stack("filter", index, stack and ItemStack(stack:get_name()) or ItemStack())
end
local function allowed(pos, player)
	if not core.is_protected(pos, player:get_player_name()) then return true end
	core.record_protection_violation(pos, player:get_player_name())
	return false
end
function M.allow_put(pos, listname, index, stack, player)
	if not allowed(pos, player) then return 0 end
	if listname ~= "filter" then return stack:get_count() end
	mark(pos, index, stack)
	return 0
end
function M.allow_take(pos, listname, index, stack, player)
	if not allowed(pos, player) then return 0 end
	if listname ~= "filter" then return stack:get_count() end
	mark(pos, index)
	return 0
end
function M.allow_move(pos, from_list, from_index, to_list, to_index, count, player)
	if not allowed(pos, player) then return 0 end
	if from_list == to_list then return count end
	if to_list == "filter" then mark(pos, to_index, core.get_meta(pos):get_inventory():get_stack(from_list, from_index))
	else mark(pos, from_index) end
	return 0
end
function M.setup(meta) meta:get_inventory():set_size("filter", SLOTS) end

return M
