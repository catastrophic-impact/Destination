-- Destination features: which toggleable parts of the game are on in THIS world.
-- The launcher writes `mc_feature_<id> = false` into the world's world.mt (the list of features is features.json next to this file).
-- A missing line means "on", so old worlds and servers keep everything. minetest.conf can set the same key (used by tests and servers).
-- Toggleable mods start with:  if destination_features and not destination_features.enabled("<id>") then return end
destination_features = {}
local cache = {}
local world_mt
function destination_features.enabled(id)
	if cache[id] ~= nil then return cache[id] end
	if not world_mt then world_mt = Settings(core.get_worldpath() .. "/world.mt") end
	local key = "mc_feature_" .. id
	local v = world_mt:get(key)
	if v == nil then v = core.settings:get(key) end
	cache[id] = not (v == "false" or v == "0")
	return cache[id]
end
