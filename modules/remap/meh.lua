local Meh = {}

local f18Keycode = hs.keycodes.map["f18"]
local mehActive = false
local keyHandler

local function handleKey(event)
	local keyCode = event:getKeyCode()

	if keyCode == f18Keycode then
		mehActive = (event:getType() == hs.eventtap.event.types.keyDown)
		return true
	end

	if mehActive then
		local flags = event:getFlags()
		flags.ctrl = true
		flags.alt = true
		event:setFlags(flags)
	end

	return false
end

function Meh.start()
	if keyHandler then
		return
	end
	mehActive = false
	keyHandler = hs.eventtap
		.new({ hs.eventtap.event.types.keyDown, hs.eventtap.event.types.keyUp }, handleKey)
		:start()
end

function Meh.stop()
	if keyHandler then
		keyHandler:stop()
		keyHandler = nil
	end
	mehActive = false
end

return Meh
