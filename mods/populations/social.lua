-- The social hours, replaced. Mineclonia runs three behaviours at the bell that each walk the villager (pace around the bell, walk up to a
-- neighbour, walk up and gossip) next to the walk to the bell: each pulled the villager out of the other's range, so they flickered between
-- standing and walking (recorded with tests/pop_twitch). Here a villager walks to the bell (Mineclonia's wander_to_bell, unchanged), then
-- stands and chats with whoever is next to it. Chatting never walks. Gossip and food sharing are Mineclonia's own functions.
local CHAT_RANGE = 3
local FOOD = { "mcl_farming:bread", "mcl_farming:potato_item", "mcl_farming:carrot_item", "mcl_farming:beetroot_item" }
populations.social_enabled = true -- tests switch it off to compare

-- what two gossiping villagers give each other (as in Mineclonia's gossip_and_trade)
local function share(self, self_pos, object)
	local other = object:get_luaentity()
	local pos = object:get_pos()
	self:gossip_with(self_pos, other)
	if self:has_surplus_food() and other:need_more_food() then self:throw_some_of(self_pos, pos, FOOD) end
	if other._profession == "farmer" and self:count_items("mcl_farming:wheat_item") > 32 then
		self:throw_some_of(self_pos, pos, { "mcl_farming:wheat_item" })
	end
	local trades = self:get_villager_trades(other)
	if #trades > 0 then self:throw_some_of(self_pos, pos, trades) end
end

local function standing(ent)
	return not ent.movement_goal and not ent.waypoints and not ent.dead and not ent.child
end

local function chat(self, self_pos, dtime)
	if self._pop_chatting then
		local target = self._interaction_target
		local t = self._pop_chatting - dtime
		if t <= 0 or not target or not target:get_pos() then
			self._pop_chatting = nil
			self._interaction_target = nil
			self._pop_chat_wait = math.random(4, 10)
			return false
		end
		self._pop_chatting = t
		self:look_at(target:get_pos())
		return true
	end
	self._pop_chat_wait = math.max(0, (self._pop_chat_wait or math.random(1, 4)) - dtime)
	if self._pop_chat_wait > 0 or not standing(self) then return false end
	self._pop_chat_wait = 1 -- nobody around: look again in a second
	for object in core.objects_inside_radius(self_pos, CHAT_RANGE) do
		local other = object ~= self.object and object:get_luaentity()
		if other and other.name == "mobs_mc:villager" and standing(other) and not other._active_activity then
			local seconds = math.random(3, 6)
			self._pop_chatting, self._interaction_target = seconds, object
			other:replace_activity("_pop_chatting")
			other._pop_chatting, other._interaction_target = seconds, self.object
			share(self, self_pos, object)
			share(other, object:get_pos(), self.object)
			return "_pop_chatting"
		end
	end
	return false
end
populations.chat = chat

-- Put chat in place of the three walking behaviours whenever the social schedule has been built (the list is rebuilt only on a schedule change).
local done = setmetatable({}, { __mode = "k" })
core.register_on_mods_loaded(function()
	local ent = core.registered_entities["mobs_mc:villager"]
	if not ent then return end
	local prev = ent.schedule or mcl_mobs.mob_class.schedule
	ent.schedule = function(self, ...)
		local r = prev(self, ...)
		local list = self.ai_functions
		if list and not done[list] then
			done[list] = true
			self._pop_at_bell = nil -- a new part of the day: walk to the bell again when it is wanted
			if self._schedule_name == "SOCIALIZE" and populations.social_enabled then
				for i = #list, 1, -1 do
					local fn = list[i]
					if fn == self.gossip_and_trade then list[i] = chat
					elseif fn == self.pace_around_bell or fn == self.socialize_at_bell then table.remove(list, i) end
				end
			end
		end
		return r
	end
end)
