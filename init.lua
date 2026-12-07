require("hs.ipc")

local host = require("lib.host")
local socket = require("lib.socket")

local active = {
	require("modules.yabai"),
	require("modules.alttab"),
	require("modules.launcher"),
	require("modules.clipboard"),
	require("modules.menubar"),
}

if host.isMacBook() then
	active[#active + 1] = require("modules.remap")
end

for _, mod in ipairs(active) do
	mod.start()
end

socket.start()
