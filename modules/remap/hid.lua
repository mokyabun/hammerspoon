local FRemap = require("lib.foundation_remapping")

local Hid = {}
local remapper

local MAPPINGS = {
	{ from = "rcmd", to = "f19" },
	{ from = "capslock", to = "f18" },
}

function Hid.start()
	if remapper then
		return
	end
	remapper = FRemap.new()
	for _, mapping in ipairs(MAPPINGS) do
		remapper:remap(mapping.from, mapping.to)
	end
	remapper:register()
end

function Hid.stop()
	if not remapper then
		return
	end
	remapper:unregister()
	remapper = nil
end

return Hid
