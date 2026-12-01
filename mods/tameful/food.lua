-- Immersive taming: every animal has foods. The same food heals it, breeds it and tames it (see pets.lua).
-- Item entries are item names, or "group:<name>". The lists are the project's own design (devnotes/tameful.md).
local seeds = { "mcl_farming:wheat_seeds", "mcl_farming:melon_seeds", "mcl_farming:pumpkin_seeds", "mcl_farming:beetroot_seeds" }
local meats = {
	"mcl_mobitems:porkchop", "mcl_mobitems:cooked_porkchop", "mcl_mobitems:beef", "mcl_mobitems:cooked_beef",
	"mcl_mobitems:mutton", "mcl_mobitems:cooked_mutton", "mcl_mobitems:chicken", "mcl_mobitems:cooked_chicken",
	"mcl_mobitems:rabbit", "mcl_mobitems:cooked_rabbit",
}
local fish = {
	"mcl_fishing:fish_raw", "mcl_fishing:salmon_raw", "mcl_fishing:clownfish_raw", "mcl_fishing:pufferfish_raw",
	"mcl_fishing:fish_cooked", "mcl_fishing:salmon_cooked",
}
local function join(...)
	local r = {}
	for _, l in ipairs({ ... }) do for _, v in ipairs(l) do r[#r + 1] = v end end
	return r
end
local WHEAT, POTATO, CARROT, APPLE, SUGAR, HAY = "mcl_farming:wheat_item", "mcl_farming:potato_item", "mcl_farming:carrot_item", "mcl_core:apple", "mcl_core:sugar", "mcl_farming:hay_block"
local equine = { APPLE, "mcl_core:apple_gold", WHEAT, CARROT, SUGAR, HAY }

tameful.FOODS = {
	["mobs_mc:chicken"] = seeds,
	["mobs_mc:cow"] = { WHEAT, POTATO, APPLE, CARROT, "mcl_farming:pumpkin", "mcl_core:reeds" },
	["mobs_mc:mooshroom"] = { WHEAT, POTATO, APPLE, CARROT, "mcl_mushrooms:mushroom_red", "mcl_mushrooms:mushroom_brown" },
	["mobs_mc:sheep"] = { WHEAT, POTATO, APPLE, CARROT },
	["mobs_mc:pig"] = { POTATO, CARROT, "mcl_farming:beetroot_item", APPLE, "mcl_mushrooms:mushroom_red", "mcl_mushrooms:mushroom_brown" },
	["mobs_mc:rabbit"] = { CARROT, "mcl_farming:carrot_item_gold", "mcl_flowers:dandelion", APPLE },
	["mobs_mc:strider"] = { "mcl_crimson:warped_fungus" },
	["mobs_mc:horse"] = equine,
	["mobs_mc:donkey"] = equine,
	["mobs_mc:mule"] = equine,
	["mobs_mc:skeleton_horse"] = { "mcl_mobitems:rotten_flesh", "mcl_mobitems:bone" },
	["mobs_mc:zombie_horse"] = { "mcl_mobitems:rotten_flesh", "mcl_mobitems:bone" },
	["mobs_mc:llama"] = { WHEAT, HAY, APPLE, CARROT },
	["mobs_mc:wolf"] = meats,
	["mobs_mc:ocelot"] = join(fish, { "mcl_mobitems:chicken", "mcl_mobitems:cooked_chicken" }),
	["mobs_mc:parrot"] = join(seeds, { APPLE, "mcl_farming:sweet_berry" }),
	["mobs_mc:bat"] = { "mcl_mobitems:spider_eye", "mcl_potions:fermented_spider_eye" },
	["mobs_mc:polar_bear"] = join(fish, meats),
	["bees:bee"] = { "group:flower", SUGAR },
}
-- variants share the foods of their base animal: Mineclonia's tamed wolf is a "dog", a baby strider and the killer bunny are entities of their own
tameful.FOODS["mobs_mc:cat"] = tameful.FOODS["mobs_mc:ocelot"]
tameful.FOODS["mobs_mc:dog"] = tameful.FOODS["mobs_mc:wolf"]
tameful.FOODS["mobs_mc:baby_strider"] = tameful.FOODS["mobs_mc:strider"]
tameful.FOODS["mobs_mc:killer_bunny"] = tameful.FOODS["mobs_mc:rabbit"]

local function matches(entry, item)
	if entry:sub(1, 6) == "group:" then return core.get_item_group(item, entry:sub(7)) > 0 end
	return entry == item
end

-- Is `item` a food of the animal `entname`? (false for animals without a list)
function tameful.is_food(entname, item)
	local list = tameful.FOODS[entname]
	if not list or item == "" then return false end
	for _, e in ipairs(list) do if matches(e, item) then return true end end
	return false
end
