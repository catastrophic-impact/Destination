local function log(s) core.log("action", "[SKINCACHE_PROBE] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function()
		-- unique content every run (random pixels): game textures are already in the client cache, which would prove nothing
		local rnd = PcgRandom(os.time() + math.random(1, 1e6))
		local function random_png()
			local px = {}
			for i = 1, 8 * 8 do px[#px + 1] = string.char(rnd:next(0, 255), rnd:next(0, 255), rnd:next(0, 255), 255) end
			return core.encode_png(8, 8, table.concat(px))
		end
		local a, b = random_png(), random_png()
		local ha, hb = core.sha1(a), core.sha1(b)
		log("DIAG cached_true sha1=" .. ha)
		log("DIAG cached_false sha1=" .. hb)
		local got = 0
		local function done(which) return function(name) got = got + 1; log("DIAG delivered " .. which .. " to " .. name) end end
		core.dynamic_add_media({ filename = "skinprobe_cached.png", filedata = a, to_player = "tester", ephemeral = true, client_cache = true }, done("cached"))
		core.dynamic_add_media({ filename = "skinprobe_nocache.png", filedata = b, to_player = "tester", ephemeral = true, client_cache = false }, done("nocache"))
		local t = 0
		local function wait()
			t = t + 1
			if got >= 2 or t > 20 then
				-- use both as textures on an entity-less check: just confirm the engine accepted them
				log("DIAG delivered count " .. got .. " after " .. t .. " s"); log("SCENARIO_DONE"); core.request_shutdown()
				return
			end
			core.after(1, wait)
		end
		wait()
	end)
end)
