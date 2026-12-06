-- Taming: the lead, the food popup, adopting an animal as a pet.
local S = core.get_translator("tameful")
local roster = tameful.roster
local msg, esc = tameful.msg, core.formspec_escape
local cfg = tameful.cfg
local remember_look = tameful.remember_look

local EXCLUDED = {
	["mobs_mc:axolotl"] = true, ["mobs_mc:cod"] = true, ["mobs_mc:salmon"] = true,
	["mobs_mc:tropical_fish"] = true, ["mobs_mc:pufferfish"] = true,
	["mobs_mc:dolphin"] = true, ["mobs_mc:squid"] = true, ["mobs_mc:glow_squid"] = true,
	["mobs_mc:trader_llama"] = true,
}
tameful.EXCLUDED = EXCLUDED

----------------------------------------------------------------------------------
-- Lead item
----------------------------------------------------------------------------------
core.register_craftitem("tameful:lead", {
	description = S("Lead"),
	_doc_items_longdesc = S("Right-click an animal with a lead to tame it."),
	inventory_image = "tameful_lead.png",
	groups = { tool = 1 },
})
core.register_craft({
	output = "tameful:lead",
	recipe = {
		{ "mcl_mobitems:string", "", "" },
		{ "", "mcl_mobitems:string", "" },
		{ "", "", "mcl_mobitems:string" },
	},
})

-- Saddles from rabbit hide or wool instead of leather, and with a copper ingot instead of iron (same shape as the vanilla saddle).
do
	local hides = { "mcl_mobitems:leather", "mcl_mobitems:rabbit_hide", "group:wool" }
	local metals = { "mcl_core:iron_ingot", "mcl_copper:copper_ingot" }
	for hi, hide in ipairs(hides) do
		for mi, metal in ipairs(metals) do
			if not (hi == 1 and mi == 1) then -- that one is Mineclonia's own
				core.register_craft({
					output = "mcl_mobitems:saddle",
					recipe = { { "", hide, "" }, { hide, metal, hide } },
				})
			end
		end
	end
end


----------------------------------------------------------------------------------
-- Taming
----------------------------------------------------------------------------------
local pending = {}
tameful._pending = pending

local function tame_formspec(desc, player)
	local bc = uikit.cols(0.5, 6.0, 0.2, 2)
	return table.concat({
		uikit.begin(player, 7, 2.9),
		uikit.panel(0.2, 0.2, 6.6, 2.5),
		uikit.title(7, S("Tame this @1?", desc), 0.5),
		string.format("button_exit[%.2f,1.5;%.2f,%.2f;yes;%s]", bc[1].x, bc[1].w, uikit.row_h, esc(S("Yes"))),
		string.format("button_exit[%.2f,1.5;%.2f,%.2f;no;%s]", bc[2].x, bc[2].w, uikit.row_h, esc(S("No"))),
	})
end

-- Immersive taming: the popup for a healthy wild adult fed its food: Breed / Tame / Cancel (Tame only with a free pet slot).
local adopt
local pending_food = {}
tameful._pending_food = pending_food
local function food_formspec(desc, player, can_breed, can_tame)
	local H = uikit.row_h
	local btns = {}
	if can_breed then btns[#btns + 1] = { "breed", S("Breed") } end
	if can_tame then btns[#btns + 1] = { "tame", S("Tame") } end
	btns[#btns + 1] = { "cancel", S("Cancel") }
	local w, gap = 1.9, 0.15 -- three buttons end at x 6.5, inside the panel (0.2..6.8)
	local x = 0.5
	local t = { uikit.begin(player, 7, 2.9), uikit.panel(0.2, 0.2, 6.6, 2.5), uikit.title(7, S("What to do with this @1?", desc), 0.5) }
	for _, b in ipairs(btns) do
		t[#t + 1] = string.format("button_exit[%.2f,1.5;%.2f,%.2f;%s;%s]", x, w, H, b[1], esc(b[2]))
		x = x + w + gap
	end
	return table.concat(t)
end

local function has_free_slot(pname)
	local max = cfg.get("max_tames")
	return max <= 0 or tameful.owner_count(pname) < max
end

-- A player right-clicks `ent` holding one of its foods. Returns true when handled here (false = leave it to the mob's own code).
function tameful.food_click(ent, clicker)
	local pname = clicker:get_player_name()
	local hp_max = ent.object:get_properties().hp_max
	if ent._tameful_id then -- a pet: food only heals it, pets never breed
		if ent.health < hp_max then ent:feed_tame(clicker, 4, false, false) end
		return true
	end
	if ent.tamed and ent.owner and ent.owner ~= "" then return false end -- someone else's vanilla pet
	if ent.child or ent.health < hp_max then ent:feed_tame(clicker, 4, false, false); return true end -- a baby grows, a hurt animal heals: no question asked
	if ent:is_breeding() then return true end
	local can_breed = ent:breeding_possible()
	local can_tame = cfg.get("immersive_taming") and not EXCLUDED[ent.name] and has_free_slot(pname)
	if not can_tame then
		if can_breed then ent:feed_tame(clicker, 4, true, false) end
		return true
	end
	pending_food[pname] = ent.object
	core.show_formspec(pname, "tameful:food", food_formspec(tameful.kind_description(ent.name), clicker, can_breed, true))
	return true
end

-- The answer to that popup (called from ui.lua).
function tameful.food_answer(player, fields)
	local pname = player:get_player_name()
	local obj = pending_food[pname]
	pending_food[pname] = nil
	if not (obj and obj:is_valid()) or not (fields.breed or fields.tame) then return end
	local ent = obj:get_luaentity()
	if not ent or ent.tamed or vector.distance(obj:get_pos(), player:get_pos()) >= 8 then return end
	if not tameful.is_food(ent.name, player:get_wielded_item():get_name()) then return end
	if fields.breed then
		if ent:breeding_possible() then ent:feed_tame(player, 4, true, false) end
	elseif has_free_slot(pname) and adopt(ent, pname) then
		if not core.is_creative_enabled(pname) then
			local item = player:get_wielded_item()
			item:take_item()
			player:set_wielded_item(item)
		end
	end
end

-- Make `ent` a Tameful pet of `pname` (record + stats). Returns false when the owner is at max_tames.
function adopt(ent, pname, quiet)
	local max = cfg.get("max_tames")
	if max > 0 and tameful.owner_count(pname) >= max then
		if not quiet then msg(pname, S("You already have @1 pets (limit).", max)) end
		return false
	end
	local id = tameful.new_id()
	local desc = tameful.kind_description(ent.name)
	ent.tamed = true
	ent.owner = pname
	ent.order = ent.order == "sit" and "sit" or ""
	ent._tameful_id = id
	ent._tameful_epoch = 0
	tameful.apply_stats(ent, true)
	local pos = ent.object:get_pos()
	local props = ent.object:get_properties()
	roster[pname] = roster[pname] or {}
	roster[pname][id] = {
		id = id, kind = ent.name, name = desc, status = "out", epoch = 0,
		pos = pos, dim = mcl_worlds.pos_to_dimension(pos), loaded = true,
		hp = ent.health, hp_max = props and props.hp_max, order = ent.order,
	}
	remember_look(roster[pname][id], ent)
	tameful.save()
	tameful.refresh_tag(ent)
	msg(pname, S("@1 is now your pet.", desc))
	local max_out = cfg.get("max_summoned")
	if max_out > 0 and tameful.out_count(pname) > max_out then
		-- the world already holds as many pets as allowed: the new one goes to the stable
		local rec = roster[pname][id]
		rec.snapshot = nil
		tameful.stable(id, false)
		msg(pname, S("@1 went to the stable (summon limit).", desc))
	end
	return true
end
tameful.adopt = adopt

local function do_tame(ent, player)
	local pname = player:get_player_name()
	if not adopt(ent, pname) then return false end
	if cfg.get("consume_lead") and not core.is_creative_enabled(pname) then
		local item = player:get_wielded_item()
		if item:get_name() == "tameful:lead" then
			item:take_item()
			player:set_wielded_item(item)
		end
	end
	return true
end
tameful._do_tame = do_tame
tameful.tame_formspec = tame_formspec
