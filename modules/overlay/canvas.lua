-- Shared helpers for per-screen overlay canvases.
-- An entry is { canvases = { hs.canvas, ... }, hidden = boolean }.
local Canvas = {}

function Canvas.new(frame)
	local canvas = hs.canvas.new(frame)
	canvas:level(hs.canvas.windowLevels["mainMenu"])
	canvas:behavior({ "canJoinAllSpaces", "stationary" })
	return canvas
end

function Canvas.setHidden(entry, hidden)
	if entry.hidden == hidden then
		return
	end
	entry.hidden = hidden
	for _, canvas in ipairs(entry.canvases) do
		if hidden then
			canvas:hide()
		else
			canvas:show()
		end
	end
end

function Canvas.destroyAll(entries)
	for _, entry in pairs(entries) do
		for _, canvas in ipairs(entry.canvases) do
			canvas:hide()
			canvas:delete()
		end
	end
end

return Canvas
