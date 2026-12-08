local C = require("modules.overlay.constants")
local Canvas = require("modules.overlay.canvas")

-- Rounds the corners of the desktop area (below the menu bar, left of the sidebar)
-- so it reads like a window. A few R×R canvases instead of one full-screen overlay
-- keep compositing cost negligible; they are drawn once and never redrawn.
local Corners = {}

-- entries[screen id] = { canvases, hidden }
local entries = {}

local KAPPA = 0.5523

-- Concave quarter-circle fill for the corner at (x, y), facing (left|right, top|bottom).
local function cornerCanvas(x, y, right, bottom)
	local r = C.CORNER_RADIUS
	local function pt(px, py)
		return right and r - px or px, bottom and r - py or py
	end
	local cx, cy = pt(0, 0)
	local ax, ay = pt(r, 0)
	local bx, by = pt(0, r)
	local c1x, c1y = pt(r * (1 - KAPPA), 0)
	local c2x, c2y = pt(0, r * (1 - KAPPA))

	local canvas = Canvas.new({ x = right and x - r or x, y = bottom and y - r or y, w = r, h = r })
	canvas[1] = {
		type = "segments",
		action = "fill",
		fillColor = C.BG,
		closed = true,
		coordinates = {
			{ x = cx, y = cy },
			{ x = ax, y = ay },
			{ x = bx, y = by, c1x = c1x, c1y = c1y, c2x = c2x, c2y = c2y },
		},
	}
	return canvas
end

local function createEntry(screen)
	local sf = screen:fullFrame()
	local left = sf.x
	local right = sf.x + sf.w - C.MARGIN_X - C.BAR_W
	-- The visible menu bar ends 1pt above frame().y.
	local top = screen:frame().y - 1
	local bottom = sf.y + sf.h
	return {
		canvases = {
			cornerCanvas(left, top, false, false),
			cornerCanvas(right, top, true, false),
			cornerCanvas(left, bottom, false, true),
			cornerCanvas(right, bottom, true, true),
		},
		hidden = true,
	}
end

function Corners.destroy()
	Canvas.destroyAll(entries)
	entries = {}
end

function Corners.rebuild(screens)
	Corners.destroy()
	for _, screen in ipairs(screens) do
		entries[screen:id()] = createEntry(screen)
	end
end

function Corners.refresh(state)
	for id, entry in pairs(entries) do
		Canvas.setHidden(entry, state.fullscreenByScreen[id] == true)
	end
end

return Corners
