-- Loot rules (design 2026-11-30, see devnotes/loot_session/README.md).
-- Material ladder: tier 1 leather/stone, 2 copper, 3 gold or chainmail, 4 iron, 5 diamond, 6 netherite. A dungeon of tier T drops gear of
-- material 1..T (a tier-6 dungeon can drop a leather helmet), the boss chest guarantees material T.
--  * Every monster of the dungeon: 5% to drop one gear piece; that piece is legendary 2%, else carries one random property 15%, else plain.
--  * Every monster: 5% to drop 1-3 ingots of a material 1..T.
--  * Boss chest, per player inside when the boss died: 1 armor piece + 1 weapon/tool of material T (each carries a property, 10% legendary
--    instead), 1 enchanted book, 1-10 bars of material T (leather for tier 1). Plus the key for the next tier.
-- Untiered weapons (bow, crossbow, shield) are in the pool from tier 1; trident and mace from tier 4. Looting does nothing in the dungeon.
local MAT_ARMOR = { { "leather" }, { "copper" }, { "gold", "chain" }, { "iron" }, { "diamond" }, { "netherite" } }
local MAT_TOOL = { "stone", "copper", "gold", "iron", "diamond", "netherite" }
local BARS = { "mcl_mobitems:leather", "mcl_copper:copper_ingot", "mcl_core:gold_ingot", "mcl_core:iron_ingot", "mcl_core:diamond", "mcl_nether:netherite_ingot" }
local SLOTS = { "helmet", "chestplate", "leggings", "boots" }
local TOOLS = { { "mcl_tools:sword_", "sword" }, { "mcl_tools:axe_", "axe" }, { "mcl_tools:pick_", "pick" }, { "mcl_tools:shovel_", "shovel" }, { "mcl_farming:hoe_", "hoe" } }
-- Medieval weapons (mods/medieval_weapons) join the melee pool when that mod is present
for _, n in ipairs({ "saber", "rapier", "dagger", "spear", "pike", "battle_axe", "mace", "halberd", "great_sword" }) do
	TOOLS[#TOOLS + 1] = { "medieval_weapons:mw_" .. n .. "_", "mw_" .. n, true }
end
local UNTIERED = { { "mcl_bows:bow", 1 }, { "mcl_bows:crossbow", 1 }, { "mcl_shields:shield", 1 }, { "mcl_tridents:trident", 4 }, { "mcl_tools:mace", 4 } }

local PCT = { drop = 5, ingot = 5, mob_property = 15, mob_legend = 2, boss_legend = 10, side_legend = 3, side_property = 25 }
dungeoneer.LOOT_PCT = PCT -- the wiki reads this
dungeoneer.loot_pct = PCT

local function ok(n) return core.registered_items[n] and n end

-- gear names of a kind ("armor" | "weapon") for the materials list
local function gear_names(kind, mats, tier)
	local out = {}
	for _, m in ipairs(mats) do
		if kind == "armor" then
			for _, a in ipairs(MAT_ARMOR[m]) do for _, s in ipairs(SLOTS) do out[#out + 1] = ok("mcl_armor:" .. s .. "_" .. a) end end
		else
			for _, t in ipairs(TOOLS) do out[#out + 1] = ok(t[1] .. MAT_TOOL[m]) end
		end
	end
	if kind == "weapon" then for _, u in ipairs(UNTIERED) do if tier >= u[2] then out[#out + 1] = ok(u[1]) end end end
	return out
end
dungeoneer.gear_names = gear_names

local function range(a, b) local t = {}; for i = a, b do t[#t + 1] = i end return t end

-- Alter a piece: legend_pct legendary, then prop_pct a property (100 = always)
local function alter(stack, rnd, legend_pct, prop_pct, run)
	local r = rnd(1, 100)
	if r <= legend_pct then
		if legendary.make(stack, { rnd = rnd, bias = run and dungeoneer.types[run.type or "castle"].gods }) then return stack end
		r = 0
	end
	if r <= legend_pct + prop_pct then legendary.roll_property(stack, rnd) end
	return stack
end

function dungeoneer.roll_gear(tier, rnd, opts)
	opts = opts or {}
	local mats = opts.exact and { tier } or range(1, tier)
	local kind = opts.kind or ({ "armor", "weapon" })[rnd(1, 2)]
	local names = gear_names(kind, mats, tier)
	if #names == 0 then return nil end
	return ItemStack(names[rnd(1, #names)])
end

function dungeoneer.roll_bars(tier, rnd, n)
	local m = rnd(1, tier)
	return ItemStack(ok(BARS[m]) .. " " .. n)
end

-- a random enchanted book (any enchant the game still has, any level up to its max)
local function random_book(rnd)
	local names = {}
	for name, def in pairs(mcl_enchanting.enchantments) do if not def.curse then names[#names + 1] = name end end
	table.sort(names)
	local e = names[rnd(1, #names)]
	local st = ItemStack("mcl_enchanting:book_enchanted")
	mcl_enchanting.enchant(st, e, rnd(1, mcl_enchanting.enchantments[e].max_level))
	return st
end
dungeoneer.random_book = random_book

-- monsters of a dungeon drop loot
local mob_class = mcl_mobs.mob_class
local orig_drop = mob_class.item_drop
function mob_class:item_drop(cooked, looting_level, mcl_reason)
	if not self._dg_run then return orig_drop(self, cooked, looting_level, mcl_reason) end
	local r = orig_drop(self, cooked, 0, mcl_reason) -- Looting does nothing inside a dungeon
	local run = dungeoneer.runs()[tostring(self._dg_run)]
	local pos = self.object:get_pos()
	if self.name == "dungeoneer:boss" or self._dg_helper_of or not run or not pos then return r end
	local rnd = math.random
	if rnd(1, 100) <= PCT.drop then
		local st = dungeoneer.roll_gear(run.tier, rnd)
		if st then core.add_item(pos, alter(st, rnd, PCT.mob_legend, PCT.mob_property, run)) end
	end
	if rnd(1, 100) <= PCT.ingot then core.add_item(pos, dungeoneer.roll_bars(run.tier, rnd, rnd(1, 3))) end
	return r
end

-- boss chest: called when the boss dies (names = players inside)
function dungeoneer.award_loot(run, inv, count)
	local rnd = PcgRandom(run.seed + 7)
	local function r(a, b) return rnd:next(a, b) end
	for _ = 1, count do
		for _, kind in ipairs({ "armor", "weapon" }) do
			local st = dungeoneer.roll_gear(run.tier, r, { exact = true, kind = kind })
			if st then inv:add_item("main", alter(st, r, PCT.boss_legend, 100 - PCT.boss_legend, run)) end
		end
		inv:add_item("main", random_book(r))
		inv:add_item("main", ItemStack(ok(BARS[run.tier]) .. " " .. r(1, 10)))
	end
end

-- Side chest (standard loot): 4-8 stacks of bars, food, arrows and gear of any material up to the tier. Gear is altered like a mob drop but a bit
-- better (3% legendary, 25% property). Books are rare (10%).
local FOOD = { { "mcl_farming:bread", 2, 6 }, { "mcl_core:coal_lump", 4, 12 }, { "mcl_bows:arrow", 8, 24 }, { "mcl_mobitems:cooked_beef", 2, 5 } }
function dungeoneer.side_loot(run, inv, rnd)
	local function r(a, b) return rnd:next(a, b) end
	for _ = 1, r(4, 8) do
		local roll = r(1, 100)
		local st
		if roll <= 35 then st = dungeoneer.roll_bars(run.tier, r, r(1, 4))
		elseif roll <= 60 then
			st = dungeoneer.roll_gear(run.tier, r)
			if st then alter(st, r, PCT.side_legend, PCT.side_property, run) end
		elseif roll <= 70 then st = random_book(r)
		else
			local f = FOOD[r(1, #FOOD)]
			st = core.registered_items[f[1]] and ItemStack(f[1] .. " " .. r(f[2], f[3]))
		end
		if st then inv:set_stack("main", r(1, 27), st) end
	end
end
