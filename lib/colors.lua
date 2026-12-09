-- Iceberg (dark) accents: https://github.com/cocopon/iceberg.vim
-- Backgrounds come from `surface` instead of Iceberg's navy, to match the menu bar.
-- All values are normalized 0–1 floats.

local function rgb(r, g, b)
	return { red = r / 255, green = g / 255, blue = b / 255, alpha = 1 }
end

local M = {}

M.iceberg = {
	foreground = rgb(0xc6, 0xc8, 0xd1),
	comment = rgb(0x6b, 0x70, 0x89),
	blue = rgb(0x84, 0xa0, 0xc6),
	cyan = rgb(0x89, 0xb8, 0xc2),
	green = rgb(0xb4, 0xbe, 0x82),
	orange = rgb(0xe2, 0xa4, 0x78),
	red = rgb(0xe2, 0x78, 0x78),
	purple = rgb(0xa0, 0x93, 0xc7),
}

-- Neutral grays matching the macOS dark menu bar, for overlays that sit next to it.
-- hs.canvas renders these brighter than given; 24 shows up as the menu bar's ~30.
local function gray(v)
	return rgb(v, v, v)
end

M.surface = {
	background = gray(24),
	raised = gray(36),
	active = gray(50),
	border = gray(40),
	muted = gray(150),
	dim = gray(110),
}

return M
