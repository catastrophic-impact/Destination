-- Creative inventory: dropping a catalog item onto an occupied slot did nothing, because a swap needs the catalog to take the old
-- item and Mineclonia's catalog refuses every put. Now the two really swap: the old item sits in that catalog slot, which is what
-- the mouse holds, until it is placed somewhere. Then the catalog entry returns. Closing the screen or changing tab while still
-- holding it puts it back into the inventory (dropped at the player when there is no room).
-- Anything else clicked into the catalog is destroyed; the catalog itself never takes an item.
local pending = {}  -- name -> true: the move being checked would be a swap
local swapping = {} -- name -> { index, original }: that swap was accepted for this catalog slot
local held = {}     -- name -> { index, original, item }: a swapped-out item lives in this catalog slot
local before = {}   -- name -> items already in the destination slot (0 for a swap)
local exact = {}    -- name -> the swapped-out item is being placed: { stack, before }
local doomed = {}   -- name -> catalog slot an inventory item is being clicked into (it gets destroyed)

-- the engine asks the catalog first (allow_put), then the player's list (take): only the latter says where the item comes from
local function destroy(player, target, info)
	local list, index, offered = info.listname, info.index, info.stack:get_count()
	local source = player:get_inventory():get_stack(list, index)
	-- a stack clicked onto its own catalog entry is offered minus what the entry already holds: destroy all of it
	if offered > 1 and source:get_name() == target:get_name() and offered + target:get_count() == source:get_stack_max() then
		offered = source:get_count()
	end
	core.after(0, function()
		if not player:is_valid() then return end
		local now = player:get_inventory():get_stack(list, index)
		if now:get_name() ~= source:get_name() then return end
		now:take_item(offered)
		player:get_inventory():set_stack(list, index, now)
	end)
end

core.register_allow_player_inventory_action(function(player, action, inventory, info)
	local target = doomed[player:get_player_name()]
	if action == "take" and target then
		doomed[player:get_player_name()] = nil
		destroy(player, target, info)
		return 0
	end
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

-- The engine sends nothing when a held item is clicked onto the slot it lives in. So while an item is held, that slot is cut out of
-- the screen and a button showing the catalog entry takes its place; the mouse keeps the item.
local hidden = {} -- name -> { orig, shown }: the inventory formspec without and with the cut
local scroll = {} -- name -> last catalog scrollbar value (a rebuilt formspec must not jump back to the top)

local function scrolled(name, fs)
	return (fs:gsub("(scrollbar%[[^%]]-;vertical;scroll;)%d+%]", "%1" .. (scroll[name] or 0) .. "]"))
end

local function cut(name, index, entry, fs)
	local found
	local pattern = "list%[detached:creative_" .. name:gsub("%W", "%%%0") .. ";main;([%d.]+),([%d.]+);9,(%d+);(%d*)%]"
	fs = fs:gsub(pattern, function(x, y, rows, start)
		x, y, rows, start = tonumber(x), tonumber(y), tonumber(rows), tonumber(start) or 0
		local n = index - 1 - start
		local r, c = math.floor(n / 9), n % 9
		if n < 0 or r >= rows then return nil end
		found = true
		local out = {}
		local function list(col, row, w, h)
			if w > 0 and h > 0 then
				out[#out + 1] = ("list[detached:creative_%s;main;%g,%g;%d,%d;%d]"):format(name, x + col * 1.25, y + row * 1.25, w, h, start + row * 9 + col)
			end
		end
		list(0, 0, 9, r)
		list(0, r, c, 1)
		list(c + 1, r, 8 - c, 1)
		list(0, r + 1, 9, rows - r - 1)
		out[#out + 1] = ("style[__cswap;border=false]item_image_button[%g,%g;1,1;%s;__cswap;]"):format(x + c * 1.25, y + r * 1.25, entry:get_name())
		return table.concat(out)
	end)
	return found and fs
end

local function unhide(player)
	local name = player:get_player_name()
	local f = hidden[name]
	hidden[name] = nil
	if f and player:get_inventory_formspec() == f.shown then player:set_inventory_formspec(scrolled(name, f.orig)) end
end

local function hide(player, index, entry)
	unhide(player)
	local name = player:get_player_name()
	local orig = player:get_inventory_formspec()
	local shown = cut(name, index, entry, scrolled(name, orig))
	if not shown then return end
	hidden[name] = { orig = orig, shown = shown }
	player:set_inventory_formspec(shown)
end

-- Empty the slot the mouse is holding for a moment, which makes the client let go; then show the catalog entry again. The slot is
-- covered meanwhile, so nothing is seen blinking. predicted: the stack the client expects here after clicking another slot (it
-- assumes a swap and refuses every further swap until it has seen that stack arrive).
local function let_go(player, inv, index, entry, predicted)
	local function step(delay, stack)
		core.after(delay, function()
			if index <= inv:get_size("main") then inv:set_stack("main", index, stack) end
		end)
	end
	core.after(0, function() if player:is_valid() then hide(player, index, entry) end end)
	local t = 0.05
	if predicted then step(t, predicted); t = t + 0.15 end
	step(t, "")
	step(t + 0.15, entry)
	core.after(t + 0.2, function()
		if player:is_valid() and not held[player:get_player_name()] then unhide(player) end
	end)
end

local function flush(player)
	local name = player:get_player_name()
	local h = held[name]
	held[name], swapping[name], pending[name] = nil, nil, nil
	unhide(player)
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
	-- a catalog item (or a swapped-out one) clicked onto another catalog slot: let go of it
	cb.allow_move = function(inv, _, from_index, _, to_index, _, player)
		local name = player:get_player_name()
		if not core.is_creative_enabled(name) then return 0 end
		local h = held[name]
		local entry
		if h and h.index == from_index then
			entry, held[name] = h.original, nil
		else
			entry = inv:get_stack("main", from_index)
		end
		local target = inv:get_stack("main", to_index)
		if not entry:is_empty() then
			let_go(player, inv, from_index, entry, not target:is_empty() and target:get_name() ~= entry:get_name() and target or nil)
		end
		return 0
	end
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
		local name = player:get_player_name()
		local s = swapping[name]
		if s and s.index == index then return stack:get_count() end
		if not core.is_creative_enabled(name) then return callbacks.allow_put(inv, listname, index, stack, player) end
		doomed[name] = inv:get_stack(listname, index)
		core.after(0, function() doomed[name] = nil end)
		return 0
	end
	cb.on_take = function(inv, listname, index, stack, player)
		local name = player:get_player_name()
		local h = held[name]
		if not h or h.index ~= index or swapping[name] then return end
		local now = inv:get_stack(listname, index)
		if now:is_empty() then
			inv:set_stack(listname, index, h.original)
			held[name] = nil
			unhide(player)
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
			core.after(0, function()
				if player:is_valid() and held[name] and held[name].index == index then hide(player, index, held[name].original) end
			end)
		end
	end
	return create(invname, cb, owner, ...)
end

-- The catalog list only has as many slots as there are items, so the blank squares after a short search take no click (and a search
-- without results gave a zero-height list, which the client rejects); and picking an item up empties its square (the client does that
-- on its own, the server hears nothing). So: pad the list to a full grid, and draw every item a second time behind its slot, where it
-- stays visible while the mouse holds one.
if core.get_modpath("mcl_player") and mcl_player.set_inventory_formspec then
	local set = mcl_player.set_inventory_formspec
	function mcl_player.set_inventory_formspec(player, formspec, priority)
		local name = player:get_player_name()
		local inv = catalog(name)
		if inv and type(formspec) == "string" then
			local pattern = "list%[detached:creative_" .. name:gsub("%W", "%%%0") .. ";main;([%d.]+),([%d.]+);9,(%d+);(%d*)%]"
			formspec = formspec:gsub(pattern, function(x, y, rows, start)
				x, y, rows, start = tonumber(x), tonumber(y), math.max(tonumber(rows), 5), tonumber(start) or 0
				if inv:get_size("main") < start + rows * 9 then inv:set_size("main", start + rows * 9) end
				local out = {}
				for n = 0, rows * 9 - 1 do
					local stack = inv:get_stack("main", start + n + 1)
					if not stack:is_empty() then
						out[#out + 1] = ("item_image[%g,%g;1,1;%s]"):format(x + n % 9 * 1.25, y + math.floor(n / 9) * 1.25, core.formspec_escape(stack:to_string()))
					end
				end
				out[#out + 1] = ("list[detached:creative_%s;main;%g,%g;9,%d;%d]"):format(name, x, y, rows, start)
				return table.concat(out)
			end)
		end
		return set(player, formspec, priority)
	end
end

-- registered after mcl_inventory (optional dependency), so this runs before it rebuilds the catalog
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "" then return end
	local name = player:get_player_name()
	local bar = core.explode_scrollbar_event(fields.scroll)
	if bar.type == "CHG" then
		scroll[name] = bar.value
		return
	end
	if fields.__cswap then
		local h, inv = held[name], catalog(name)
		held[name] = nil
		if h and inv then let_go(player, inv, h.index, h.original) end
		return true
	end
	flush(player)
	scroll[name] = nil
end)
core.register_on_leaveplayer(function(player)
	flush(player)
	scroll[player:get_player_name()] = nil
end)
