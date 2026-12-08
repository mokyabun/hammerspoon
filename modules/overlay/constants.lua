local colors = require("lib.colors")
local palette = colors.dracula

local function gray(v)
	return { red = v / 255, green = v / 255, blue = v / 255, alpha = 1 }
end

return {
	-- Layout
	BAR_W = 48,
	MARGIN_X = 0,
	MARGIN_Y = 15,
	PAD = 8,
	ITEM_H = 28,
	ITEM_GAP = 2,
	SECTION_GAP = 6,
	DIV_H = 1,
	-- macOS window radius (~16) + yabai window_gap (7): bsp windows sit concentric.
	CORNER_RADIUS = 23,
	ACTIVE_RADIUS = 6,

	-- Typography
	FONT = "JetBrainsMono Nerd Font",
	WS_SIZE = 12,
	TIME_SIZE = 13,
	DATE_SIZE = 11,
	DAY_SIZE = 10,
	CAFFEINE_SIZE = 10,

	-- Colors: neutral grays matching the macOS dark menu bar, Dracula accents.
	-- hs.canvas renders these brighter than given; 24 shows up as the menu bar's ~30.
	BG = gray(24),
	ACTIVE_BG = gray(50),
	VISIBLE_BG = gray(36),
	DIV = gray(40),
	TEXT = palette.foreground,
	MUTED = gray(150),
	DIM = gray(110),
	ACCENT = palette.purple,
	GOOD = palette.green,
	WARN = palette.yellow,
}
