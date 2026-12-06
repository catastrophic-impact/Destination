-- Name tags of the people: name, job and health in three centred lines, shown within NAME_RANGE blocks of a player.
local NAME_RANGE = 32 -- name tags show up to this many blocks from a player

local function full_name(p) return p.first .. " " .. p.last end
populations.full_name = full_name

local function job_of(self)
	if self._profession and self._profession ~= "nitwit" and self.description then
		-- descriptions are translation escape sequences: use the plain text (also what the width measure needs)
		return core.get_translated_string("en", self.description)
	end
end

-- Luanti draws multi-line name tags left aligned: pad the shorter lines with spaces so every line is centered on the longest.
-- Widths are Helvetica-like estimates (1/1000 em); a space is 278.
local NARROW = { i = 222, l = 222, j = 222, I = 278, f = 278, t = 278, r = 333, [" "] = 278, ["/"] = 278, ["."] = 278, ["'"] = 191, ["-"] = 333 }
local WIDE = { m = 833, w = 722, M = 833, W = 944 }
local function text_width(str)
	local w = 0
	for i = 1, #str do
		local c = str:sub(i, i)
		if NARROW[c] then w = w + NARROW[c]
		elseif WIDE[c] then w = w + WIDE[c]
		elseif c:match("%d") then w = w + 556
		elseif c:match("%u") then w = w + 667
		else w = w + 540 end
	end
	return w
end
local function center_lines(lines)
	local widest = 0
	for _, l in ipairs(lines) do widest = math.max(widest, text_width(l)) end
	local out = {}
	for i, l in ipairs(lines) do
		local pad = math.floor((widest - text_width(l)) / 2 / 278 + 0.5)
		out[i] = string.rep(" ", pad) .. l
	end
	return table.concat(out, "\n")
end
populations._center_lines = center_lines

-- A player's name tag renames the villager; our own tag text is never mistaken for one.
local function refresh_tag(self)
	local p = self._pop
	if not p then return end
	local shown = self.nametag
	if shown and shown ~= "" and shown ~= self._pop_tag and shown ~= full_name(p) and not shown:find("\n", 1, true) then
		self._pop_custom = shown
	end
	local lines = { self._pop_custom or full_name(p) }
	local job = job_of(self)
	if job then lines[#lines + 1] = job end
	local props = self.object:get_properties()
	local max = self._pop_hp_max or (props and props.hp_max) or 20
	lines[#lines + 1] = string.format("%d/%d", math.ceil(self.health or max), math.ceil(max))
	local tag = center_lines(lines)
	-- Luanti draws name tags at any distance; the spec says 32 blocks: hide the tag while no player is that close.
	local pos = self.object:get_pos()
	local near = false
	for _, player in ipairs(core.get_connected_players()) do
		if vector.distance(player:get_pos(), pos) <= NAME_RANGE then near = true; break end
	end
	if tag ~= self._pop_tag or near ~= self._pop_near then
		self._pop_tag = tag
		self._pop_near = near
		self.nametag = tag
		self:update_tag()
	end
end
populations.refresh_tag = refresh_tag
