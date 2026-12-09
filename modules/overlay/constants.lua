local colors = require("lib.colors")
local palette = colors.iceberg
local surface = colors.surface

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

	-- Colors: menu bar grays, Iceberg accents.
	BG = surface.background,
	ACTIVE_BG = surface.active,
	VISIBLE_BG = surface.raised,
	DIV = surface.border,
	TEXT = palette.foreground,
	MUTED = surface.muted,
	DIM = surface.dim,
	ACCENT = palette.blue,
	GOOD = palette.green,
	WARN = palette.orange,
}
