local S = core.get_translator and core.get_translator("legendary") or function(s) return s end
local META = "legendary:data"

-- numbers (draft, tune): effect duration = DUR_BASE + DUR_PER_LEVEL * (level - 1) seconds, cooldown = COOLDOWN_FACTOR x duration (user: 3x for all)
legendary.DUR_BASE, legendary.DUR_PER_LEVEL, legendary.COOLDOWN_FACTOR = 10, 5, 3
legendary.CHANCE = 15 -- percent per hit / per time the wearer is hit (draft)
legendary.LIGHTNING_CHANCE = 20 -- the lightning proc only (user 2026-11-30); its cooldown stays 10 s
function legendary.duration(level) return legendary.DUR_BASE + legendary.DUR_PER_LEVEL * (level - 1) end

local ROMAN = { "I", "II", "III", "IV", "V" }
legendary.EFFECT_NAMES = { fire_resistance = "Fire Resistance", slow_falling = "Slow Falling", water_breathing = "Water Breathing",
	dolphin_grace = "Dolphin's Grace", conduit_power = "Conduit Power", night_vision = "Night Vision", health_boost = "Health Boost" }
local function effect_label(e) return legendary.EFFECT_NAMES[e] or (e:sub(1, 1):upper() .. e:sub(2)) end
legendary.effect_label = effect_label

-- which classes an item belongs to (an axe is both melee and tool)
function legendary.classes_of(itemname)
	local g = function(n) return core.get_item_group(itemname, n) > 0 end
	local out = {}
	if g("armor_head") or g("armor_torso") or g("armor_legs") or g("armor_feet") then out[#out + 1] = "armor" end
	if g("shield") then out[#out + 1] = "shield" end
	if g("sword") or g("axe") or g("mace") or g("trident") then out[#out + 1] = "melee" end
	if g("bow") or g("crossbow") then out[#out + 1] = "ranged" end
	if g("pickaxe") or g("shovel") or g("axe") or g("hoe") then out[#out + 1] = "tool" end
	return out
end

-- valid property candidates of a theme for an item (enchants must be supported by the item)
local function candidates(theme, itemname)
	local out, seen = {}, {}
	for _, cls in ipairs(legendary.classes_of(itemname)) do
		for _, p in ipairs(theme[cls] or {}) do
			local key = p[1] .. ":" .. p[2]
			if not seen[key] then
				local ok = true
				if p[1] == "ench" then
					ok = mcl_enchanting.enchantments[p[2]] ~= nil and mcl_enchanting.item_supports_enchantment(itemname, p[2]) and true or false
				elseif p[1] == "hit" and p[2] == "lightning" then
					ok = mcl_lightning ~= nil
				end
				if ok then seen[key] = true; out[#out + 1] = p end
			end
		end
	end
	return out
end
function legendary.eligible_themes(itemname)
	local out = {}
	for _, id in ipairs(legendary.theme_order) do
		if #candidates(legendary.themes[id], itemname) >= 2 then out[#out + 1] = id end
	end
	return out
end

function legendary.get(stack)
	if not stack or stack:is_empty() then return nil end
	local raw = stack:get_meta():get_string(META)
	if raw == "" then return nil end
	return core.deserialize(raw)
end

local function property_line(p)
	if p[1] == "ench" then return nil end
	local lvl = ROMAN[p[3]] or tostring(p[3])
	local label = p[2] == "lightning" and "Lightning" or (effect_label(p[2]) .. " " .. lvl)
	if p[1] == "on" then return "While held/worn: " .. label end
	local d = legendary.duration(p[3])
	if p[2] == "lightning" then return "On hit (" .. legendary.LIGHTNING_CHANCE .. "%): " .. label .. ", cooldown 10 s" end
	return (p[1] == "hit" and "On hit" or "When hit") .. " (" .. legendary.CHANCE .. "%): " .. label .. ", " .. d .. " s, cooldown " .. d * legendary.COOLDOWN_FACTOR .. " s"
end

-- Turn a stack into a legendary. opts: theme (id), rnd (function(a, b) -> integer). Returns the stack, or nil + reason.
function legendary.make(stack, opts)
	opts = opts or {}
	local rnd = opts.rnd or math.random
	local itemname = stack:get_name()
	if legendary.get(stack) then return nil, "already legendary" end
	local id = opts.theme
	if id then
		if not legendary.themes[id] or #candidates(legendary.themes[id], itemname) < 2 then return nil, "theme does not fit this item" end
	else
		local el = legendary.eligible_themes(itemname)
		if #el == 0 then return nil, "no theme fits this item" end
		local pickfrom = {}
		local fav = {}
		for _, g in ipairs(opts.bias or {}) do fav[g] = true end
		for _, g in ipairs(el) do for _ = 1, fav[g] and 5 or 1 do pickfrom[#pickfrom + 1] = g end end -- bias gods are 5x as likely
		id = pickfrom[rnd(1, #pickfrom)]
	end
	local theme = legendary.themes[id]
	local pool = candidates(theme, itemname)
	local props = {}
	for _ = 1, 2 do
		local i = rnd(1, #pool)
		local p = pool[i]; table.remove(pool, i)
		if p[1] == "ench" then
			local def = mcl_enchanting.enchantments[p[2]]
			props[#props + 1] = { "ench", p[2], rnd(1, def.max_level) }
		else
			props[#props + 1] = { p[1], p[2], rnd(1, 5) }
		end
	end
	local base_desc = core.strip_escapes((stack:get_definition().description or itemname):gsub("\n.*", ""))
	local data = { theme = id, name = base_desc .. " of " .. theme.name, props = props }
	-- enchants go through Mineclonia (Unbreaking always; a legendary never repairs itself, so it gets a level 1-3 roll)
	local enchants = {}
	for _, p in ipairs(props) do if p[1] == "ench" then enchants[#enchants + 1] = p end end
	local unb = { "ench", "unbreaking", rnd(1, 3) }
	if mcl_enchanting.item_supports_enchantment(itemname, "unbreaking") then
		props[#props + 1] = unb; enchants[#enchants + 1] = unb
	end
	for _, p in ipairs(enchants) do mcl_enchanting.enchant(stack, p[2], p[3]) end
	if #enchants > 0 then mcl_enchanting.load_enchantments(stack) end
	local meta = stack:get_meta()
	meta:set_string(META, core.serialize(data))
	meta:set_string("name", core.colorize("#FFAA00", data.name))
	tt.reload_itemstack_description(stack)
	return stack, data
end

-- Gear with ONE random property (an enchant or a potion property), no god, no name change. Used for ordinary drops that are "altered".
-- The pool is every property any theme offers for the item. Returns the stack, or nil when nothing fits.
function legendary.roll_property(stack, rnd)
	rnd = rnd or math.random
	if legendary.get(stack) then return nil, "already legendary" end
	local itemname, pool, seen = stack:get_name(), {}, {}
	for _, id in ipairs(legendary.theme_order) do
		for _, p in ipairs(candidates(legendary.themes[id], itemname)) do
			local key = p[1] .. ":" .. p[2]
			if not seen[key] and p[2] ~= "unbreaking" then seen[key] = true; pool[#pool + 1] = p end
		end
	end
	if #pool == 0 then return nil, "no property fits" end
	local p = pool[rnd(1, #pool)]
	local prop
	if p[1] == "ench" then
		prop = { "ench", p[2], rnd(1, mcl_enchanting.enchantments[p[2]].max_level) }
		mcl_enchanting.enchant(stack, p[2], prop[3])
		mcl_enchanting.load_enchantments(stack)
	else
		prop = { p[1], p[2], rnd(1, 5) }
	end
	stack:get_meta():set_string(META, core.serialize({ rolled = true, props = { prop } }))
	tt.reload_itemstack_description(stack)
	return stack, prop
end

-- tooltip: god + properties that are not enchants (enchants are listed by Mineclonia)
tt.register_snippet(function(_, _, stack)
	local d = legendary.get(stack)
	if not d then return end
	local lines = {}
	if d.theme then lines[1] = core.colorize("#FFAA00", "Legendary - " .. legendary.themes[d.theme].name .. ", god of " .. legendary.themes[d.theme].desc) end
	for _, p in ipairs(d.props) do
		local l = property_line(p)
		if l then lines[#lines + 1] = core.colorize("#55FFFF", l) end
	end
	if #lines == 0 then return end
	return table.concat(lines, "\n"), false
end)
