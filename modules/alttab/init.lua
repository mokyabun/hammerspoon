local colors = require("lib.colors")
local icons = require("lib.icons")
local yabai = require("lib.yabai")
local palette = colors.iceberg
local surface = colors.surface

local PANEL_W = 340
local ITEM_H = 54
local ICON_SIZE = 32
local PAD_X = 14
local PAD_Y = 10
local ICON_PAD = 11
local TEXT_X = PAD_X + ICON_PAD + ICON_SIZE + 10

local CANVAS_IDX_HIGHLIGHT_FILL = 2
local CANVAS_IDX_ITEMS_START = 3
local CANVAS_ELEMENTS_PER_ITEM = 3

local windowList = {}
local selectedIndex = 1
-- nil, "loading" while the yabai query runs, or "active" once the panel is shown.
local phase = nil
local requestId = 0
-- Tab presses and the Cmd release that arrive before the query returns.
local pendingSteps = 0
local cmdReleased = false
local switcherCanvas = nil

local function toWindows(rows)
	local windows = {}
	local focusedIdx = 0
	for _, row in ipairs(rows or {}) do
		local appName = row.app
		if appName then
			if row["has-focus"] then
				focusedIdx = #windows + 1
			end
			local bundleID = icons.bundleID(appName)
			windows[#windows + 1] = {
				windowId = tostring(row.id),
				app = appName,
				title = row.title or "",
				icon = icons.load(bundleID),
			}
		end
	end
	return windows, focusedIdx
end

local function updateHighlight()
	if not switcherCanvas then
		return
	end
	local itemY = PAD_Y + (selectedIndex - 1) * ITEM_H
	local frame = { x = 0, y = itemY, w = PANEL_W, h = ITEM_H }
	switcherCanvas[CANVAS_IDX_HIGHLIGHT_FILL].frame = frame
end

local function buildCanvas()
	if switcherCanvas then
		switcherCanvas:delete()
		switcherCanvas = nil
	end
	if #windowList == 0 then
		return
	end

	local itemCount = #windowList
	local panelH = itemCount * ITEM_H + PAD_Y * 2
	local screen = hs.screen.mainScreen():frame()

	switcherCanvas = hs.canvas.new({
		x = screen.x + (screen.w - PANEL_W) / 2,
		y = screen.y + (screen.h - panelH) / 2,
		w = PANEL_W,
		h = panelH,
	})

	switcherCanvas:appendElements({
		type = "rectangle",
		action = "fill",
		fillColor = surface.background,
		frame = { x = 0, y = 0, w = PANEL_W, h = panelH },
	})

	switcherCanvas:appendElements({
		type = "rectangle",
		action = "fill",
		fillColor = surface.active,
		frame = { x = 0, y = PAD_Y, w = PANEL_W, h = ITEM_H },
	})

	for _, win in ipairs(windowList) do
		if win.icon then
			switcherCanvas:appendElements({
				type = "image",
				image = win.icon,
				imageAlpha = 1,
				frame = { x = 0, y = 0, w = ICON_SIZE, h = ICON_SIZE },
			})
		else
			switcherCanvas:appendElements({
				type = "rectangle",
				action = "skip",
				frame = { x = 0, y = 0, w = 0, h = 0 },
			})
		end
		switcherCanvas:appendElements({
			type = "text",
			text = win.app,
			textColor = palette.foreground,
			textSize = 13,
			textAlignment = "left",
			frame = { x = 0, y = 0, w = PANEL_W - TEXT_X - PAD_X, h = 18 },
		})
		switcherCanvas:appendElements({
			type = "text",
			text = win.title,
			textColor = palette.comment,
			textSize = 11,
			textAlignment = "left",
			frame = { x = 0, y = 0, w = PANEL_W - TEXT_X - PAD_X, h = 16 },
		})
	end

	for itemIndex = 1, itemCount do
		local itemY = PAD_Y + (itemIndex - 1) * ITEM_H
		local baseElem = CANVAS_IDX_ITEMS_START + (itemIndex - 1) * CANVAS_ELEMENTS_PER_ITEM
		switcherCanvas[baseElem].frame =
			{ x = PAD_X + ICON_PAD, y = itemY + (ITEM_H - ICON_SIZE) / 2, w = ICON_SIZE, h = ICON_SIZE }
		switcherCanvas[baseElem + 1].frame = { x = TEXT_X, y = itemY + 7, w = PANEL_W - TEXT_X - PAD_X, h = 18 }
		switcherCanvas[baseElem + 2].frame = { x = TEXT_X, y = itemY + 27, w = PANEL_W - TEXT_X - PAD_X, h = 16 }
	end

	updateHighlight()
	switcherCanvas:show()
end

local function destroySwitcher()
	if switcherCanvas then
		switcherCanvas:delete()
		switcherCanvas = nil
	end
	phase = nil
	windowList = {}
	selectedIndex = 1
end

local function confirmSelection()
	if phase == "loading" then
		cmdReleased = true
		return
	end
	if phase == "active" and #windowList > 0 then
		yabai.focusWindow(windowList[selectedIndex].windowId)
	end
	destroySwitcher()
end

-- The query must not block the eventtap callback: macOS disables a tap that
-- takes too long, which silently breaks Cmd+Tab until Hammerspoon reloads.
local function showSwitcher(includeAllWorkspaces)
	requestId = requestId + 1
	local id = requestId
	phase = "loading"
	pendingSteps = 0
	cmdReleased = false

	local args = includeAllWorkspaces and { "--windows" } or { "--windows", "--space" }
	yabai.queryAsync(args, function(rows)
		if id ~= requestId or phase ~= "loading" then
			return
		end
		local windows, focusedIdx = toWindows(rows)
		if #windows == 0 then
			destroySwitcher()
			return
		end
		windowList = windows
		selectedIndex = ((focusedIdx + pendingSteps) % #windows) + 1
		phase = "active"
		if cmdReleased then
			confirmSelection()
		else
			buildCanvas()
		end
	end)
end

local function step(delta)
	if phase == "loading" then
		pendingSteps = pendingSteps + delta
	elseif #windowList > 0 then
		selectedIndex = ((selectedIndex - 1 + delta) % #windowList) + 1
		updateHighlight()
	end
end

local ESCAPE_KEYCODE = 53

local AltTab = {}
local tapKeyDown
local tapFlagsChanged

local function handleKeyDown(event)
	local flags = event:getFlags()
	local chars = event:getCharacters()
	local keyCode = event:getKeyCode()

	if phase then
		if keyCode == ESCAPE_KEYCODE then
			destroySwitcher()
		elseif chars == "\t" and flags:containExactly({ "cmd" }) then
			step(1)
		elseif chars == "\t" and flags:containExactly({ "cmd", "shift" }) then
			step(-1)
		end
		return true
	end

	if chars == "\t" and flags:containExactly({ "cmd" }) then
		showSwitcher(false)
		return true
	elseif chars == "\t" and flags:containExactly({ "cmd", "shift" }) then
		showSwitcher(true)
		return true
	end

	return false
end

local function handleFlagsChanged(event)
	if phase and not event:getFlags()["cmd"] then
		confirmSelection()
	end
	return false
end

function AltTab.start()
	if tapKeyDown then
		return
	end
	tapKeyDown = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, handleKeyDown):start()
	tapFlagsChanged = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, handleFlagsChanged):start()
end

function AltTab.stop()
	if tapKeyDown then
		tapKeyDown:stop()
		tapKeyDown = nil
	end
	if tapFlagsChanged then
		tapFlagsChanged:stop()
		tapFlagsChanged = nil
	end
	destroySwitcher()
end

return AltTab
