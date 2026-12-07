require("hs.ipc")
require("yabai")
require("alttab")
require("launcher")
require("clipboard")
require("menubar")

local function isMacBook()
	local output = hs.execute("/usr/bin/pmset -g batt") or ""
	return output:find("InternalBattery", 1, true) ~= nil
end

if isMacBook() then
	require("remap.macbook")
end
