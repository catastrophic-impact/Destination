-- The two screen sizes: a Security Monitor is one block, a Large Security Monitor is four blocks placed and dug as one piece.
-- Screens never join: monitors side by side stay separate screens.
local C = ...
local hash, MONITOR, BIG =
	C.hash, C.MONITOR, C.MONITOR_BIG

-- node name -> screen size and where the block sits, counted from the viewer's bottom left block (the screen's origin)
local PARTS = { [MONITOR] = { n = 1, col = 0, row = 0 } }
for col = 0, 1 do
	for row = 0, 1 do
		local name = BIG .. ((col == 0 and row == 0) and "" or ("_" .. col .. row))
		PARTS[name] = { n = 2, col = col, row = row }
	end
end

-- every monitor block has a twin that gives a redstone signal (motion.lua swaps between the two)
local both = {}
for name, p in pairs(PARTS) do
	local on = name .. "_signal"
	both[name] = { n = p.n, col = p.col, row = p.row, off = name, on = on }
	both[on] = { n = p.n, col = p.col, row = p.row, off = name, on = on, signal = true }
end
PARTS = both

local function back_of(node) return core.facedir_to_dir(node.param2) end
local function right_of(back) return vector.new(back.z, 0, -back.x) end -- the viewer's right
local function block_at(origin, back, col, row)
	return vector.offset(vector.add(origin, vector.multiply(right_of(back), col)), 0, row, 0)
end
local function is_monitor(name) return PARTS[name] ~= nil end
local function is_origin(name) local p = PARTS[name]; return p ~= nil and p.col == 0 and p.row == 0 end

-- the screen a monitor block belongs to: { n = blocks per side, origin, members, back }
local function screen_of(pos, node)
	pos = vector.round(pos)
	node = node or core.get_node(pos)
	local back, p = back_of(node), PARTS[node.name]
	if not p or p.n == 1 then return { n = 1, origin = pos, members = { pos }, back = back } end
	local origin = block_at(pos, back, -p.col, -p.row)
	local members = {}
	for row = 0, p.n - 1 do
		for col = 0, p.n - 1 do members[#members + 1] = block_at(origin, back, col, row) end
	end
	return { n = p.n, origin = origin, members = members, back = back }
end
redalert.monitor_group = function(pos) return screen_of(pos) end

local function is_on(g) return core.get_meta(g.origin):get_int("on") == 1 end

-- one block of a screen asks for all its power: it stays the same while its back network has enough, else the block whose
-- network has the most takes over (backs on different networks are not added together)
local leaders = {} -- screen origin hash -> member
local function leader_of(g)
	if g.n == 1 then return g.origin end
	local function has(p)
		if not redalert.in_network(p) then return -1 end
		local st = redalert.net_at(p).stats
		return st and st.supply + st.charge or 0
	end
	local h = hash(g.origin)
	local old = leaders[h]
	local mine = false
	for _, p in ipairs(g.members) do mine = mine or (old ~= nil and vector.equals(p, old)) end
	if mine and has(old) >= g.n * g.n + 1 then return old end
	local best, most = g.origin, -1
	for _, p in ipairs(g.members) do
		local v = has(p)
		if v > most then best, most = p, v end
	end
	leaders[h] = best
	return best
end

C.PARTS, C.back_of, C.right_of, C.block_at, C.is_monitor, C.is_origin, C.screen_of, C.is_on, C.leader_of =
	PARTS, back_of, right_of, block_at, is_monitor, is_origin, screen_of, is_on, leader_of
