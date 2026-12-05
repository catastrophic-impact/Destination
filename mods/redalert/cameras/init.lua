-- Red Alert security cameras. A monitor takes power from the network through its back; power wire on its other sides is a camera
-- line. A switched-on monitor costs 1 power per second, 1 more while it shows a camera. The picture is live: each player's own
-- game draws a second view of the world from the camera (object texture "[livecam:", engine patch luanti/0003) on a flat object
-- in front of the screen. A game without that patch shows "no signal".
--
-- The files here share one table C (settings, state and the functions one file offers the others):
--   camera.lua   the camera block, its turning head and wire leads
--   sizes.lua    the two screen sizes and which blocks make up a screen
--   lines.lua    which cameras are wired to a screen, and which one it shows
--   screen.lua   the live picture and the objects that show it
--   watch.lua    what players watch: engine views and keeping watched places loaded
--   motion.lua   motion detection and the outline on the screen
--   monitor.lua  the monitor block, its power and feeding the camera lines
--   menus.lua    the camera and monitor windows
local C = {
	S = core.get_translator("redalert"),
	hash = core.hash_node_position,
	CAMERA = "redalert:camera",
	MONITOR = "redalert:monitor",
	MONITOR_BIG = "redalert:monitor_big",
	NOSIGNAL = "redalert_nosignal.png",
	SIGHT = 48,           -- how far a camera sees (nodes)
	REACH = 200,          -- how far from its monitor a camera line is followed (nodes)
	NAME_MAX = 30,        -- characters in a camera's name
	PIXELS = 256,         -- the live picture: dots across (every screen size)
	RATE = 10,            -- and pictures a second
	TURN_GAP = 0.1,       -- seconds between two angles sent for a swivelling camera
	VIEW_DISTANCE = 32,   -- nobody closer than this: the camera is not watched (the client redraws within the same distance)
	MAX_VIEWS = 8,        -- cameras one player can watch at a time (engine limit)
	STEP = 15,            -- degrees of one turn or tilt
	MIN_PITCH = -75,
	MAX_PITCH = 75,
	SWINGS = { 0, 30, 45, 60, 90 }, -- degrees to each side a swivelling camera sweeps (0 = holds still)
	SWEEP = 8,            -- seconds from one side to the other
	PAUSE = 1,            -- seconds resting at each side
	VIEWS = { "normal", "wide", "zoom" },
	view_angle = { normal = 80, wide = 110, zoom = 40 }, -- degrees across the picture
	fed = {},             -- hash of a camera or wire on a fed line -> time until which it counts
	scans = {},           -- screen origin hash -> { cams, wires, cam = the chosen camera if it is on a line }
	live = {},            -- screen origin hash -> lit screen
}
function C.now() return core.get_us_time() / 1e6 end

local path = core.get_modpath("redalert") .. "/cameras/"
for _, name in ipairs({ "camera", "sizes", "lines", "screen", "watch", "motion", "monitor", "menus" }) do
	assert(loadfile(path .. name .. ".lua"))(C)
end
