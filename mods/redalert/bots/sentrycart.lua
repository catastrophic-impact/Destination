-- The Sentry Cart: the hovering sentry robot riding the rails like a red cart (carts.lua: rails, Station Rail charging, motor, spacing in
-- traffic.lua). It throws rocks at everything on its attack list while it rides, as long as it has charge. No health: nothing hurts it.
-- Its attack list and owner live in e._redalert_opts (saved with the cart and carried in the item).
local B = ...
local S = B.S
local DOWN = -2.4 -- model units (10 = 1 node): the robot's feet hover just above the rail
local EYE = 0.9
local TURN = math.rad(-90) -- the model looks across the cart's direction; this turns it to look along the rail

local function opts(e) e._redalert_opts = e._redalert_opts or {}; return e._redalert_opts end
function B.cart_targets(e)
	local o = opts(e)
	o.targets = o.targets or B.default_targets()
	return o.targets
end

-- same rules as the walking bot: never the owner, never hurt bystanders, Conflict Resolution respected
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
			B.swing_arm(e.object)
		end
	end
	return false -- it keeps riding while it shoots
end

-- the robot hovers (a bone offset, lost when the cart unloads) and keeps its slow bob going; the cart step would freeze the frame
local function animate(e, dtime)
	if not e._ra_posed then
		e._ra_posed = true
		e.object:set_bone_override("body", { position = { vec = vector.new(0, DOWN, 0), interpolation = 0, absolute = false },
			rotation = { vec = vector.new(0, TURN, 0), interpolation = 0, absolute = false } })
	end
	e._ra_anim = (e._ra_anim or 0) - dtime
	if e._ra_anim <= 0 then
		e._ra_anim = 1
		e.object:set_animation({ x = 0, y = 60 }, 20, 0, true)
	end
end

redalert.register_cart({
	id = "sentry",
	description = S("Sentry Cart"),
	tt_help = S("Rides the rails and throws rocks at hostile mobs"),
	longdesc = S("The sentry robot on rails. Place it on a rail, right-click it, put a cart battery into it and choose what it attacks. It rides like a red cart and throws rocks at everything on its list while it has charge; a powered Station Rail charges it. Only you can open or take back your sentry cart. Nothing can hurt it."),
	mesh = "redalert_bot.b3d",
	textures = { "redalert_bot.png" },
	plain = true,
	image = "redalert_sentry_item.png",
	selectionbox = { -0.4, -0.45, -0.4, 0.4, 1.45, 0.4 },
	slots = 1,
	recipe = { "mcl_minecarts:minecart", "mcl_farming:pumpkin_face", "mcl_core:iron_ingot", "mcl_redstone:redstone" },
	work = work,
	animate = animate,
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
})
