-- An old 64x32 skin as a 64x64 one (same rule as the launcher's skin.js legacyTo64): the left arm and leg get the right ones mirrored, face by face.
-- rgba = raw RGBA string of a 64x32 image -> raw RGBA string of the 64x64 image.
local LIMBS = { { from = { 40, 16 }, to = { 32, 48 } }, { from = { 0, 16 }, to = { 16, 48 } } }
local FACES = {
	{ s = { 4, 0 }, d = { 4, 0 }, w = 4, h = 4 }, { s = { 8, 0 }, d = { 8, 0 }, w = 4, h = 4 },
	{ s = { 4, 4 }, d = { 4, 4 }, w = 4, h = 12 }, { s = { 12, 4 }, d = { 12, 4 }, w = 4, h = 12 },
	{ s = { 8, 4 }, d = { 0, 4 }, w = 4, h = 12 }, { s = { 0, 4 }, d = { 8, 4 }, w = 4, h = 12 },
}

return function(rgba)
	local px = {}
	for i = 0, 64 * 64 - 1 do
		px[i] = i < 64 * 32 and rgba:sub(i * 4 + 1, i * 4 + 4) or "\0\0\0\0"
	end
	for _, l in ipairs(LIMBS) do
		for _, f in ipairs(FACES) do
			for y = 0, f.h - 1 do
				for x = 0, f.w - 1 do
					px[(l.to[2] + f.d[2] + y) * 64 + l.to[1] + f.d[1] + x] = px[(l.from[2] + f.s[2] + y) * 64 + l.from[1] + f.s[1] + (f.w - 1 - x)]
				end
			end
		end
	end
	return table.concat(px, "", 0, 64 * 64 - 1)
end
