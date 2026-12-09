local colors = require("lib.colors")
local palette = colors.iceberg
local surface = colors.surface

-- One-line HUD in the center of a screen: `icon  title · detail`.
local Alert = {}

local FONT = "JetBrainsMono Nerd Font"
local FONT_SIZE = 12
local HEIGHT = 40
local PAD_X = 18
local RADIUS = 10
local DEFAULT_DURATION = 0.8

-- One canvas reused for every alert; it joins all Spaces so it is never left behind.
local canvas
local hideTimer

local function styled(str, color)
	return hs.styledtext.new(str, { font = { name = FONT, size = FONT_SIZE }, color = color })
end

local function buildText(options)
	local accent = options.color or palette.blue
	local text = styled(options.title or "", accent)
	if options.icon then
		text = styled(options.icon .. "  ", accent) .. text
	end
	if options.detail then
		text = text .. styled("  ·  " .. options.detail, surface.muted)
	end
	return text
end

local function getCanvas()
	if not canvas then
		canvas = hs.canvas.new({ x = 0, y = 0, w = 1, h = 1 })
		canvas:level(hs.canvas.windowLevels["mainMenu"])
		canvas:behavior({ "canJoinAllSpaces", "transient" })
	end
	return canvas
end

function Alert.close()
	if hideTimer then
		hideTimer:stop()
		hideTimer = nil
	end
	if canvas then
		canvas:hide()
	end
end

-- options: { title, icon?, detail?, color?, duration?, screen? }
-- `screen` defaults to the screen under the mouse.
function Alert.show(options)
	local text = buildText(options)
	local textSize = hs.drawing.getTextDrawingSize(text)
	local width = math.ceil(textSize.w) + 2 * PAD_X

	local screen = options.screen or hs.mouse.getCurrentScreen() or hs.screen.mainScreen()
	local sf = screen:frame()

	local c = getCanvas()
	c:frame({ x = sf.x + (sf.w - width) / 2, y = sf.y + (sf.h - HEIGHT) / 2, w = width, h = HEIGHT })
	c:replaceElements({
		{
			type = "rectangle",
			action = "strokeAndFill",
			fillColor = surface.background,
			strokeColor = surface.border,
			strokeWidth = 1,
			roundedRectRadii = { xRadius = RADIUS, yRadius = RADIUS },
			frame = { x = 0.5, y = 0.5, w = width - 1, h = HEIGHT - 1 },
		},
		{
			type = "text",
			text = text,
			frame = { x = PAD_X, y = (HEIGHT - textSize.h) / 2, w = width - 2 * PAD_X, h = textSize.h },
		},
	})
	c:show()

	if hideTimer then
		hideTimer:stop()
	end
	hideTimer = hs.timer.doAfter(options.duration or DEFAULT_DURATION, Alert.close)
end

return Alert
