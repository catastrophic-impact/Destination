-- Creative inventory: dropping a catalog item onto an occupied slot did nothing, because a swap needs the catalog to take the old
-- item and Mineclonia's catalog refuses every put. Now the two really swap: the old item sits in that catalog slot, which is what
-- the mouse holds, until it is placed somewhere. Then the catalog entry returns. Closing the screen or changing tab while still
-- holding it puts it back into the inventory (dropped at the player when there is no room).
local pending = {}  -- name -> true: the move being checked would be a swap
local swapping = {} -- name -> { index, original }: that swap was accepted for this catalog slot
local held = {}     -- name -> { index, original, item }: a swapped-out item lives in this catalog slot
local before = {}   -- name -> items already in the destination slot (0 for a swap)
local exact = {}    -- name -> the swapped-out item is being placed: { stack, before }

core.register_allow_player_inventory_action(function(player, action, inventory, info)
	if action ~= "put" then return end
	local rest = info.listname == "main" and inventory:get_stack(info.listname, info.index)
	local full = rest and not rest:is_empty() and rest:add_item(info.stack):get_count() == info.stack:get_count()
	local name = player:get_player_name()
	pending[name] = full or nil
	before[name] = (rest and not full) and rest:get_count() or 0
end)

-- Mineclonia refills whatever is put into the inventory from the catalog to a full stack; a swapped-out item keeps its real count
core.register_on_player_inventory_action(function(player, action, inventory, info)
	local name = player:get_player_name()
	local e = exact[name]
	if action ~= "put" or not e or info.listname ~= "main" then return end
	exact[name] = nil
	local want = ItemStack(e.stack)
	want:set_count(e.stack:get_count() + e.before)
	local index = info.index
	core.after(0, function()
		if player:is_valid() and player:get_inventory():get_stack("main", index):get_name() == want:get_name() then
			player:get_inventory():set_stack("main", index, want)
		end
	end)
end)

local function catalog(name) return core.get_inventory({ type = "detached", name = "creative_" .. name }) end

local function flush(player)
	local name = player:get_player_name()
	local h = held[name]
	held[name], swapping[name], pending[name] = nil, nil, nil
	if not h then return end
	local inv = catalog(name)
	if inv and h.index <= inv:get_size("main") and inv:get_stack("main", h.index):to_string() == h.item:to_string() then
		inv:set_stack("main", h.index, h.original)
	end
	local rest = player:get_inventory():add_item("main", h.item)
	if not rest:is_empty() then core.add_item(player:get_pos(), rest) end
end

local create = core.create_detached_inventory
function core.create_detached_inventory(invname, callbacks, owner, ...)
	if invname:sub(1, 9) ~= "creative_" then return create(invname, callbacks, owner, ...) end
	local cb = table.copy(callbacks)
	cb.allow_take = function(inv, listname, index, stack, player)
		local name = player:get_player_name()
		local wants = pending[name]
		pending[name], swapping[name], exact[name] = nil, nil, nil
		local h = held[name]
		if h and h.index == index then
			if wants then swapping[name] = { index = index } end
			exact[name] = { stack = ItemStack(stack), before = before[name] or 0 }
			return stack:get_count()
		end
		local allowed = callbacks.allow_take(inv, listname, index, stack, player)
		if not wants or allowed ~= -1 then return allowed end
		if h then flush(player) end
		swapping[name] = { index = index, original = inv:get_stack(listname, index) }
		return stack:get_count()
	end
	cb.allow_put = function(inv, listname, index, stack, player)
		local s = swapping[player:get_player_name()]
		if s and s.index == index then return stack:get_count() end
		return callbacks.allow_put(inv, listname, index, stack, player)
	end
	cb.on_take = function(inv, listname, index, stack, player)
		local name = player:get_player_name()
		local h = held[name]
		if not h or h.index ~= index or swapping[name] then return end
		local now = inv:get_stack(listname, index)
		if now:is_empty() then
			inv:set_stack(listname, index, h.original)
			held[name] = nil
		else
			h.item = now
		end
	end
	cb.on_put = function(inv, listname, index, stack, player)
		local name = player:get_player_name()
		local s = swapping[name]
		if not s or s.index ~= index then return end
		swapping[name] = nil
		local h = held[name]
		if h and h.index == index then
			h.item = inv:get_stack(listname, index)
		else
			held[name] = { index = index, original = s.original, item = inv:get_stack(listname, index) }
		end
	end
	return create(invname, cb, owner, ...)
end

-- registered after mcl_inventory (optional dependency), so this runs before it rebuilds the catalog
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "" or core.explode_scrollbar_event(fields.scroll).type == "CHG" then return end
	flush(player)
end)
core.register_on_leaveplayer(flush)
