-- Minimal PNG reader for skins (no engine support for decoding exists in Luanti 5.18, only core.encode_png).
-- decode(data) -> width, height, rgba_string  | nil, reason.  8-bit gray / gray+alpha / RGB / RGBA / palette, NOT interlaced.
-- Hardened for data from other players: limits are checked BEFORE anything is inflated; the result is re-encoded by the caller
-- (core.encode_png), so nothing of the sender's file (chunks, metadata) is ever passed on.
local png = {}

local MAX_IDAT = 24000   -- compressed bytes; a 64x64 RGBA image is 16 KB raw
local MAX_DIM = 256

local function u32(s, i)
	local a, b, c, d = s:byte(i, i + 3)
	if not d then return nil end
	return ((a * 256 + b) * 256 + c) * 256 + d
end

local CHANNELS = { [0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4 }

function png.decode(data)
	if type(data) ~= "string" or #data < 60 or data:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, "not a PNG" end
	local pos, w, h, depth, ctype, interlace = 9
	local idat, idat_len, plte, trns = {}, 0, nil, nil
	while pos + 8 <= #data + 1 do
		local len, kind = u32(data, pos), data:sub(pos + 4, pos + 7)
		if not len or len > #data then return nil, "bad chunk" end
		local body = data:sub(pos + 8, pos + 7 + len)
		if #body ~= len then return nil, "truncated" end
		if kind == "IHDR" then
			if len ~= 13 then return nil, "bad header" end
			w, h, depth, ctype, interlace = u32(body, 1), u32(body, 5), body:byte(9), body:byte(10), body:byte(13)
			if not w or w < 1 or h < 1 or w > MAX_DIM or h > MAX_DIM then return nil, "size not allowed" end
			if depth ~= 8 or not CHANNELS[ctype] then return nil, "only 8-bit images are accepted" end
			if interlace ~= 0 then return nil, "interlaced images are not accepted" end
		elseif kind == "PLTE" then plte = body
		elseif kind == "tRNS" then trns = body
		elseif kind == "IDAT" then
			idat_len = idat_len + len
			if idat_len > MAX_IDAT then return nil, "too much image data" end
			idat[#idat + 1] = body
		elseif kind == "IEND" then break end
		pos = pos + 12 + len
	end
	if not w or #idat == 0 then return nil, "incomplete PNG" end
	if ctype == 3 and not plte then return nil, "palette missing" end
	local ch = CHANNELS[ctype]
	local stride = w * ch
	-- core.decompress RAISES an error on corrupt data: an error inside a message callback would take the server down
	local okz, raw = pcall(core.decompress, table.concat(idat), "deflate")
	if not okz or type(raw) ~= "string" or #raw ~= h * (stride + 1) then return nil, "bad image data" end

	-- unfilter
	local rows, prev = {}, {}
	for i = 1, stride do prev[i] = 0 end
	local p = 1
	for y = 1, h do
		local f = raw:byte(p); p = p + 1
		local cur = { raw:byte(p, p + stride - 1) }
		p = p + stride
		if f == 1 then
			for i = ch + 1, stride do cur[i] = (cur[i] + cur[i - ch]) % 256 end
		elseif f == 2 then
			for i = 1, stride do cur[i] = (cur[i] + prev[i]) % 256 end
		elseif f == 3 then
			for i = 1, stride do
				local left = i > ch and cur[i - ch] or 0
				cur[i] = (cur[i] + math.floor((left + prev[i]) / 2)) % 256
			end
		elseif f == 4 then
			for i = 1, stride do
				local a = i > ch and cur[i - ch] or 0
				local b = prev[i]
				local c = i > ch and prev[i - ch] or 0
				local pa, pb, pc = math.abs(b - c), math.abs(a - c), math.abs(a + b - 2 * c)
				local pr = (pa <= pb and pa <= pc) and a or (pb <= pc and b or c)
				cur[i] = (cur[i] + pr) % 256
			end
		elseif f ~= 0 then return nil, "bad filter" end
		rows[y] = cur
		prev = cur
	end

	-- to RGBA
	local out = {}
	for y = 1, h do
		local r = rows[y]
		for x = 0, w - 1 do
			local o = x * ch
			local R, G, B, A
			if ctype == 6 then R, G, B, A = r[o + 1], r[o + 2], r[o + 3], r[o + 4]
			elseif ctype == 2 then R, G, B, A = r[o + 1], r[o + 2], r[o + 3], 255
			elseif ctype == 0 then R, G, B, A = r[o + 1], r[o + 1], r[o + 1], 255
			elseif ctype == 4 then R, G, B, A = r[o + 1], r[o + 1], r[o + 1], r[o + 2]
			else
				local idx = r[o + 1]
				R, G, B = plte:byte(idx * 3 + 1, idx * 3 + 3)
				if not B then return nil, "bad palette index" end
				A = trns and trns:byte(idx + 1) or 255
			end
			out[#out + 1] = string.char(R, G, B, A)
		end
	end
	return w, h, table.concat(out)
end

skindependence_png = png
return png
