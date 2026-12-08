local C = require("modules.overlay.constants")
local Canvas = require("modules.overlay.canvas")

local Sidebar = {}

-- entries[screen id] = { canvas, canvases, h, renderKey, hidden }
local entries = {}

local DAYS = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }

local function styled(str, size, color)
	return hs.styledtext.new(str, {
		font = { name = C.FONT, size = size },
		color = color,
		paragraphStyle = { alignment = "center" },
	})
end

local function clockTexts()
	local t = os.time()
	return {
		day = styled(DAYS[tonumber(os.date("%w", t)) + 1], C.DAY_SIZE, C.DIM),
		date = styled(os.date("%m.%d", t), C.DATE_SIZE, C.MUTED),
		clock = styled(os.date("%H:%M", t), C.TIME_SIZE, C.TEXT),
	}
end

local function caffeineStatus(caffeine)
	if caffeine.display then
		return "CAF", C.GOOD
	elseif caffeine.system then
		return "SYS", C.WARN
	end
	return "IDLE", C.DIM
end

local function workspaceStatus(state, ws)
	if ws == state.focused then
		return "focused"
	elseif state.visible[ws] then
		return "visible"
	end
	return "idle"
end

local function textElement(text, size, iy, id)
	return {
		id = id,
		type = "text",
		text = text,
		frame = { x = 0, y = iy + math.floor((C.ITEM_H - size) / 2), w = C.BAR_W, h = size + 2 },
	}
end

local function rectElement(frame, color, radius)
	return {
		type = "rectangle",
		action = "fill",
		fillColor = color,
		roundedRectRadii = radius and { xRadius = radius, yRadius = radius } or nil,
		frame = frame,
	}
end

local function buildElements(h, workspaces, statuses, caffeineText, caffeineColor)
	local w = C.BAR_W
	local clock = clockTexts()

	local elements = {
		rectElement({ x = 0, y = 0, w = w, h = h }, C.BG),
	}
	local function add(element)
		elements[#elements + 1] = element
	end
	local function divLine(dy)
		add(rectElement({ x = 6, y = dy, w = w - 12, h = C.DIV_H }, C.DIV))
	end

	local top = C.PAD + C.MARGIN_Y
	add(textElement(clock.day, C.DAY_SIZE, top, "day"))
	add(textElement(clock.date, C.DATE_SIZE, top + C.ITEM_H, "date"))
	add(textElement(clock.clock, C.TIME_SIZE, top + 2 * C.ITEM_H, "clock"))

	local topDiv = top + 3 * C.ITEM_H + C.SECTION_GAP
	divLine(topDiv)

	local botDiv = h - C.PAD - C.ITEM_H - C.SECTION_GAP - C.DIV_H
	divLine(botDiv)
	add(textElement(
		styled(caffeineText, C.CAFFEINE_SIZE, caffeineColor),
		C.CAFFEINE_SIZE,
		botDiv + C.DIV_H + C.SECTION_GAP
	))

	-- Workspaces, vertically centered between the dividers.
	local midStart = topDiv + C.DIV_H + C.SECTION_GAP
	local midEnd = botDiv - C.SECTION_GAP
	local count = #workspaces
	local blockH = count * C.ITEM_H + math.max(0, count - 1) * C.ITEM_GAP
	local wsY = midStart + math.floor((midEnd - midStart - blockH) / 2)

	for i, ws in ipairs(workspaces) do
		local status = statuses[i]
		local color = C.MUTED
		if status ~= "idle" then
			local bg = status == "focused" and C.ACTIVE_BG or C.VISIBLE_BG
			add(rectElement({ x = 4, y = wsY, w = w - 8, h = C.ITEM_H }, bg, C.ACTIVE_RADIUS))
			color = status == "focused" and C.ACCENT or C.TEXT
		end
		add(textElement(styled(ws, C.WS_SIZE, color), C.WS_SIZE, wsY))
		wsY = wsY + C.ITEM_H + C.ITEM_GAP
	end

	return elements
end

local function render(entry, state)
	local workspaces = state.workspacesByScreen[entry.id] or state.workspaces
	local statuses = {}
	for i, ws in ipairs(workspaces) do
		statuses[i] = workspaceStatus(state, ws)
	end
	local caffeineText, caffeineColor = caffeineStatus(state.caffeinate)

	-- Most events touch one screen only; skip redrawing bars whose content is unchanged.
	local key = table.concat(workspaces, ",") .. "|" .. table.concat(statuses, ",") .. "|" .. caffeineText
	if key ~= entry.renderKey then
		entry.renderKey = key
		entry.canvas:replaceElements(buildElements(entry.h, workspaces, statuses, caffeineText, caffeineColor))
	end

	Canvas.setHidden(entry, state.fullscreenByScreen[entry.id] == true)
end

local function createEntry(screen)
	local sf = screen:fullFrame()
	local canvas = Canvas.new({
		x = sf.x + sf.w - C.MARGIN_X - C.BAR_W,
		y = sf.y,
		w = C.BAR_W,
		h = sf.h,
	})
	return { canvas = canvas, canvases = { canvas }, id = screen:id(), h = sf.h, hidden = true }
end

function Sidebar.destroy()
	Canvas.destroyAll(entries)
	entries = {}
end

function Sidebar.rebuild(screens)
	Sidebar.destroy()
	for _, screen in ipairs(screens) do
		local entry = createEntry(screen)
		entries[entry.id] = entry
	end
end

function Sidebar.refresh(state)
	for _, entry in pairs(entries) do
		render(entry, state)
	end
end

function Sidebar.refreshClock()
	local texts = clockTexts()
	for _, entry in pairs(entries) do
		entry.canvas["day"].text = texts.day
		entry.canvas["date"].text = texts.date
		entry.canvas["clock"].text = texts.clock
	end
end

return Sidebar
