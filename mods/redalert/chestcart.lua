-- Chest Cart: a red cart with 27 slots that sweeps up items lying within 2 blocks of the track while charged and rolling.
local S = core.get_translator("redalert")

local function work(e, dtime)
	e._redalert_look = (e._redalert_look or 0) + dtime
	if e._redalert_look >= 0.2 then
		e._redalert_look = 0
		if e._redalert_charge > 0 and vector.length(e.object:get_velocity()) > 0.3 then redalert.cart_sweep(e, e.object:get_pos()) end
	end
	return false
end

redalert.register_cart({
	id = "chest",
	description = S("Chest Cart"),
	tt_help = S("Red cart with storage that picks up items beside the track"),
	longdesc = S("A red cart with 27 slots of storage, a battery slot and a motor. While it has charge and rolls, it picks up anything lying within 2 blocks of the track; what does not fit stays. Driving with its motor costs 1 power per 5 blocks. A powered Station Rail charges it and holds it until it is full and the Power Hoppers beside it are done; Power Hoppers and ordinary hoppers load and unload it. Empty, it is an ordinary cart you can punch along. Right-click opens the storage; sneak and punch to pick it up."),
	mesh_of = "mcl_minecarts:chest_minecart",
	textures = { "mcl_chests_normal.png" },
	slots = 27,
	recipe = { "mcl_minecarts:minecart", "mcl_chests:chest", "mcl_redstone:redstone" },
	work = work,
})
