core.register_on_joinplayer(function(player)
	core.after(6, function()
		local rows = {}
		for name, def in pairs(core.registered_chatcommands) do
			local p = {}
			for k in pairs(def.privs or {}) do p[#p + 1] = k end
			table.sort(p)
			rows[#rows + 1] = string.format("%s\t%s\t%s", name, #p > 0 and table.concat(p, ",") or "-", def.mod_origin or "?")
		end
		table.sort(rows)
		for _, r in ipairs(rows) do core.log("action", "[PRIVS_PROBE] CMD\t" .. r) end
		core.log("action", "[PRIVS_PROBE] DIAG commands=" .. #rows)
		core.log("action", "[PRIVS_PROBE] SCENARIO_DONE")
		core.request_shutdown("done")
	end)
end)
