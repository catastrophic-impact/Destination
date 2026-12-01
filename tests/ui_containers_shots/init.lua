-- Screenshot scenes of Mineclonia container screens. Edit `scenes` (max 3 per run).
local function log(s) core.log("action", "[UICONT_SHOTS] " .. s) end
local SCENES = os.getenv and nil
local scenes = {
	{ "mcl_blast_furnace:blast_furnace", "cont_blast" },
	{ "mcl_smoker:smoker", "cont_smoker" },
	{ "mcl_chests:violet_shulker_box_small", "cont_shulker" },
}
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		local base = vector.round(player:get_pos())
		local pos = vector.add(base, vector.new(0, 0, 3))
		local i = 0
		local function nxt()
			i = i + 1
			if not scenes[i] then log("SHOTS_DONE"); return core.request_shutdown("done") end
			core.close_formspec("tester", "")
			local node = scenes[i][1]
			if not core.registered_nodes[node] then log("MISSING " .. node); return nxt() end
			core.set_node(pos, { name = node, param2 = 0 })
			core.after(1.5, function()
				local def = core.registered_nodes[node]
				local n = core.get_node(pos)
				log("rightclick " .. node .. " " .. tostring(def.on_rightclick) .. " above=" .. core.get_node(vector.add(pos, vector.new(0, 1, 0))).name)
				-- like a real right-click: the node's handler first, then (engine) the node's own formspec if it has one
				if def.on_rightclick then def.on_rightclick(pos, n, player, ItemStack(""), { type = "node", under = pos, above = vector.add(pos, vector.new(0, 1, 0)) }) end
				local mfs = core.get_meta(pos):get_string("formspec")
				if mfs ~= "" then core.show_formspec("tester", "nodemeta:" .. pos.x .. "," .. pos.y .. "," .. pos.z, mfs) end
				core.after(3, function() log("SHOT_READY " .. scenes[i][2]); core.after(11, nxt) end)
			end)
		end
		nxt()
	end)
end)
