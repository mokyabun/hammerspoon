local hid = require("modules.remap.hid")
local meh = require("modules.remap.meh")

local Remap = {}

function Remap.start()
	hid.start()
	meh.start()
end

function Remap.stop()
	meh.stop()
	hid.stop()
end

return Remap
