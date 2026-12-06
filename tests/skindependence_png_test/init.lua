local function log(s) core.log("action", "[SDPNG_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_mods_loaded(function()
	core.after(1, function()
		local png = skindependence.png
		local rnd = PcgRandom(4242)
		local function image(w, h, kind)
			local px = {}
			for y = 0, h - 1 do for x = 0, w - 1 do
				if kind == "random" then px[#px + 1] = string.char(rnd:next(0, 255), rnd:next(0, 255), rnd:next(0, 255), rnd:next(0, 255))
				elseif kind == "gradient" then px[#px + 1] = string.char((x * 4) % 256, (y * 4) % 256, (x + y) % 256, 255)
				else px[#px + 1] = string.char(40, 120, 200, (x < 32) and 255 or 0) end -- flat colour, half transparent
			end end
			return table.concat(px)
		end
		-- round trips: the engine's encoder chooses filters per row, so these cover the unfilter code
		for _, case in ipairs({ { 64, 64, "random" }, { 64, 64, "gradient" }, { 64, 32, "gradient" }, { 64, 32, "flat" }, { 16, 16, "random" } }) do
			local w, h, kind = case[1], case[2], case[3]
			local rgba = image(w, h, kind)
			local enc = core.encode_png(w, h, rgba)
			local dw, dh, drgba = png.decode(enc)
			check(("round trip %dx%d %s"):format(w, h, kind), dw == w and dh == h and drgba == rgba, dw and ("got " .. dw .. "x" .. dh) or tostring(dh))
		end
		-- real game textures of every colour type (gray, RGB, palette, gray+alpha, RGBA): they decode to the right amount of data with real colours in it
		local bad, decoded = {}, 0
		local base = core.get_modpath("mobs_mc") .. "/textures/"
		for _, name in ipairs({ "mobs_mc_wither.png", "mcl_potions_effect_levitation.png", "mobs_mc_wolf_striped_angry.png", "mobs_mc_wither_invulnerable.png", "mcl_particles_dragon_breath_2.png", "mobs_mc_helmet_mask.png" }) do
			local f = io.open(base .. name, "rb")
			if not f then bad[#bad + 1] = name .. ": file missing" else
				local d = f:read("*a"); f:close()
				local w, h, rgba = png.decode(d)
				if not w then bad[#bad + 1] = name .. ": " .. tostring(h)
				elseif #rgba ~= w * h * 4 then bad[#bad + 1] = name .. ": wrong length"
				else
					local seen, count = {}, 0
					for i = 1, #rgba, 4 do local k = rgba:sub(i, i + 3); if not seen[k] then seen[k] = true; count = count + 1 end end
					if count < 2 then bad[#bad + 1] = name .. ": only " .. count .. " colour(s)" else decoded = decoded + 1 end
				end
			end
		end
		check("real game textures of 6 colour types decode with real colours", #bad == 0 and decoded == 6, table.concat(bad, "; ") .. " decoded=" .. decoded)
		-- the check a skin has to pass
		local good = core.encode_png(64, 64, image(64, 64, "gradient"))
		check("a 64x64 skin passes", skindependence.clean(good) ~= nil)
		check("a 64x32 skin passes", skindependence.clean(core.encode_png(64, 32, image(64, 32, "flat"))) ~= nil)
		-- an old 64x32 skin becomes 64x64: top half unchanged, left arm/leg = the right ones mirrored face by face
		do
			local rgba = image(64, 32, "gradient")
			local out = skindependence.clean(core.encode_png(64, 32, rgba))
			local ow, oh, orgba = png.decode(out)
			local function at(data, x, y) local i = (y * 64 + x) * 4 + 1; return data:sub(i, i + 3) end
			check("legacy skin is 64x64 with the old top half", ow == 64 and oh == 64 and orgba:sub(1, 64 * 32 * 4) == rgba)
			-- right arm front (x 44..47, y 20..31) -> left arm front (x 36..39, y 52..63), flipped; right arm right face (40..43) -> left arm left face (40..43 at +8: x 40..43)
			check("left arm front is the right arm front mirrored", at(orgba, 36, 52) == at(rgba, 47, 20) and at(orgba, 39, 63) == at(rgba, 44, 31))
			check("left arm faces swap sides", at(orgba, 32, 52) == at(rgba, 51, 20) and at(orgba, 40, 52) == at(rgba, 43, 20))
			check("left leg front is the right leg front mirrored", at(orgba, 20, 52) == at(rgba, 7, 20) and at(orgba, 23, 63) == at(rgba, 4, 31))
		end
		local c, why = skindependence.clean(core.encode_png(16, 16, image(16, 16, "random")))
		check("a 16x16 image is refused", c == nil and why:find("64x64", 1, true) ~= nil, tostring(why))
		check("a 128x128 image is refused", skindependence.clean(core.encode_png(128, 128, image(128, 128, "flat"))) == nil)
		-- hostile input
		check("random bytes are refused", skindependence.clean(string.rep("x", 500)) == nil)
		check("empty input is refused", skindependence.clean("") == nil)
		check("a truncated PNG is refused", skindependence.clean(good:sub(1, #good - 40)) == nil)
		-- corrupt the compressed data inside: flip bytes in the middle
		local mid = math.floor(#good / 2)
		local broken = good:sub(1, mid) .. string.rep("\255", 20) .. good:sub(mid + 21)
		check("corrupt image data is refused", skindependence.clean(broken) == nil)
		-- a PNG that claims a huge size
		local head = good:sub(1, 16) .. "\0\0\39\16\0\0\39\16" .. good:sub(25)
		check("a PNG claiming 10000x10000 is refused before inflating", skindependence.clean(head) == nil)
		-- the output is clean: re-encoded, so a smuggled text chunk does not survive
		local text = "tEXtComment\0secret"
		local len = string.char(0, 0, 0, #text - 4)
		local with_chunk = good:sub(1, 33) .. len .. text .. "\0\0\0\0" .. good:sub(34)
		local cleaned = skindependence.clean(with_chunk)
		check("extra chunks are dropped (re-encoded)", cleaned ~= nil and not cleaned:find("secret", 1, true))
		-- the submit path: format and limits
		local b64 = core.encode_base64(good)
		local ok1 = skindependence.submit("alice", "SD1:wide:" .. b64)
		check("a valid message is accepted", ok1 == true)
		local ok2, why2 = skindependence.submit("alice", "SD1:wide:" .. b64)
		check("a second one at once is refused (too fast)", ok2 == false and why2 == "too fast", tostring(why2))
		local ok3 = skindependence.submit("bob", "SD1:wide:" .. string.rep("A", 50000))
		check("an oversized message is refused", ok3 == false)
		local ok4 = skindependence.submit("carol", "HELLO")
		check("a message in the wrong format is refused", ok4 == false)
		-- a join sends the skin and the cape at once: both must be accepted (each kind has its own rate limit)
		local function flat(w, h, r) return core.encode_base64(core.encode_png(w, h, string.rep(string.char(r, 0, 0, 255), w * h))) end
		local okc, whyc = skindependence.submit("alice", "SD2:" .. flat(64, 32, 20))
		check("a cape right after a skin is accepted", okc == true and skindependence.capes.alice ~= nil, tostring(whyc))
		-- a message flood is cut off whatever the kind
		local refused = 0
		for _ = 1, 20 do local ok, why = skindependence.submit("dave", "SD1:none"); if not ok and why == "too many messages" then refused = refused + 1 end end
		check("a flood of messages is cut off", refused >= 10, refused .. " refused of 20")
		-- replacing an image drops the record of the old file
		local f_old = skindependence.capes.alice.file
		skindependence.delivered[f_old] = { alice = true }
		core.after(1.6, function()
			skindependence.submit("alice", "SD2:" .. flat(64, 32, 99))
			check("a replaced image is forgotten", skindependence.capes.alice.file ~= f_old and skindependence.delivered[f_old] == nil)
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
		check("the skin is remembered for alice only", skindependence.custom.alice ~= nil and skindependence.custom.bob == nil and skindependence.custom.carol == nil)
	end)
end)
