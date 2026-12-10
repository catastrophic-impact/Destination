-- The Sentry Cart and the Sentry Bot: red carts (carts.lua: rails, Station Rail charging, motor, spacing in traffic.lua) that throw rocks
-- at everything on their attack list while they ride, as long as they have charge. No health: nothing hurts them. Attack list and owner
-- live in e._redalert_opts (saved with the cart and carried in the item). The bot is the same thing as the robot (redalert.register_bot).
local B = ...
local S = B.S
local EYE = 0.9

-- every monster the game has, the sometimes hostile ones (endermen, zombified piglins) too
function B.monsters()
	local list = {}
	for name, def in pairs(mcl_mobs.registered_mobs) do if def.type == "monster" then list[#list + 1] = name end end
	table.sort(list)
	return list
end
function B.default_targets()
	local t = {}
	for _, name in ipairs(B.monsters()) do t[name] = true end
	return t
end

local function opts(e) e._redalert_opts = e._redalert_opts or {}; return e._redalert_opts end
function B.cart_targets(e)
	local o = opts(e)
	o.targets = o.targets or B.default_targets()
	return o.targets
end

-- never the owner, never hurt bystanders, Conflict Resolution respected
local function wanted(e, obj)
	if not obj:is_valid() then return false end
	local owner = opts(e).owner
	local cr = rawget(_G, "conflictresolution")
	if cr and cr.blocked(obj, owner) then return false end
	local le = obj:get_luaentity()
	if le then return le.is_mob == true and not le.dead and (le.health or 0) > 0 and B.cart_targets(e)[le.name] == true end
	if not obj:is_player() then return false end
	local name = obj:get_player_name()
	return name ~= owner and obj:get_hp() > 0 and B.cart_targets(e)["player:" .. name] == true and core.settings:get_bool("enable_pvp", true)
end

local function sees(from, obj)
	local p = obj:get_pos()
	return p and core.line_of_sight(from, vector.offset(p, 0, 1, 0))
end

local function work(e, dtime)
	e._ra_owner = opts(e).owner -- the rock remembers who sent it
	e._ra_reload = (e._ra_reload or 0) - dtime
	e._ra_look = (e._ra_look or 0) - dtime
	local pos = e.object:get_pos()
	if not pos or e._redalert_charge < B.ROCK_COST then e._ra_target = nil; return false end
	local eye = vector.offset(pos, 0, EYE, 0)
	local t = e._ra_target
	if not (t and wanted(e, t) and vector.distance(pos, t:get_pos()) <= B.RANGE and sees(eye, t)) then
		t, e._ra_target = nil, nil
		if e._ra_look <= 0 then
			e._ra_look = 0.25
			local dist
			for _, obj in ipairs(core.get_objects_inside_radius(pos, B.RANGE)) do
				if wanted(e, obj) and sees(eye, obj) then
					local d = vector.distance(pos, obj:get_pos())
					if not dist or d < dist then t, dist = obj, d end
				end
			end
			e._ra_target = t
		end
	end
	if t and e._ra_reload <= 0 then
		e._ra_reload = B.ROCK_GAP
		if B.throw(e.object, eye, t) then
			redalert.cart_set_charge(e, e._redalert_charge - B.ROCK_COST)
			if redalert.carts[e.name].robot then redalert.swing_arm(e.object) end
		end
	end
	return false -- it keeps riding while it shoots
end

-- the bot faces the enemy it is throwing at, else the way it rides (carts.lua: face)
local function look_at(e)
	local t = e._ra_target
	return t and t:is_valid() and t:get_pos() or nil
end

local cart = {
	id = "sentry",
	description = S("Sentry Cart"),
	tt_help = S("Rides the rails and throws rocks at hostile mobs"),
	longdesc = S("A red cart that stands guard. Place it on a rail, right-click it, put a cart battery into it and choose what it attacks. It throws rocks at everything on its list while it has charge; a powered Station Rail charges it. Only you can open or take back your sentry cart. Nothing can hurt it."),
	slots = 1,
	recipe = { "mcl_minecarts:minecart", "mcl_farming:pumpkin_face", "mcl_core:iron_ingot", "mcl_redstone:redstone" },
	work = work,
	may = function(e, player)
		local owner = opts(e).owner
		return not owner or owner == player:get_player_name() or core.check_player_privs(player, "protection_bypass")
	end,
	on_placed = function(e, placer)
		local o = opts(e)
		o.owner = o.owner or (placer and placer:is_player() and placer:get_player_name()) or nil
		B.cart_targets(e)
	end,
	window = function(e, player) if B.show_cart_window then B.show_cart_window(e, player) end end,
}
redalert.register_cart(cart)

redalert.register_bot(cart, {
	id = "sentry_bot", item = "redalert:sentry_bot",
	description = S("Sentry Bot"),
	tt_help = S("Rides the rails and throws rocks at hostile mobs"),
	longdesc = S("It does the same job as the Sentry Cart, by the same rules, but as a hovering robot that turns to the enemy it throws at. Built at the Bot Station. Place it on a rail; it needs a cart battery. Only you can open or take it back."),
	image = "redalert_sentry_item.png",
	look_at = look_at,
})
