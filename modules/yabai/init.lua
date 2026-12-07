local socket = require("lib.socket")
local colors = require("lib.colors")
local notify = require("lib.notify")
local palette = colors.dracula

local Yabai = {}

local layoutNames = { bsp = "BSP", tiling = "BSP", floating = "Floating" }
local started = false

local function showLayout(label, layout)
	notify.show({
		compact = true,
		label = label,
		value = layoutNames[layout] or layout,
		color = layout == "floating" and palette.cyan or palette.purple,
	})
end

local function onWorkspace(_, workspace)
	notify.show({
		compact = true,
		label = "Workspace",
		value = workspace,
		color = palette.purple,
	})
end

local function onLayout(_, layout)
	showLayout("Layout", layout)
end

local function onWindowLayout(_, layout)
	showLayout("Window", layout)
end

function Yabai.start()
	if started then
		return
	end
	started = true
	socket
		.on("yabai", "ws", onWorkspace)
		.on("yabai", "layout", onLayout)
		.on("yabai", "window-layout", onWindowLayout)
end

function Yabai.stop()
	if not started then
		return
	end
	started = false
	socket
		.off("yabai", "ws", onWorkspace)
		.off("yabai", "layout", onLayout)
		.off("yabai", "window-layout", onWindowLayout)
end

return Yabai
