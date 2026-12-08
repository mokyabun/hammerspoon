local socket = require("lib.socket")
local yabai = require("lib.yabai")
local view = require("modules.menubar.view")

local Menubar = {}
local started = false
local asleep = false

local SCREEN_SETTLE_DELAY = 0.3
-- Like sketchybar, rebuild again shortly after wake: the wake notification can
-- arrive before external displays have been re-arranged.
local WAKE_REBUILD_DELAYS = { 0.5, 3 }

local state = {
	workspaces = {},
	workspacesByScreen = {},
	fullscreenByScreen = {},
	visible = {},
	focused = nil,
	caffeinate = { display = false, system = false },
}

-- yabai display list; only re-queried when the display topology may have changed.
local displays = {}

-- yabai display ids are CGDirectDisplayIDs, the same values as hs.screen:id().
local function applyTopology(spaces)
	local workspaces, visible, fullscreenByIndex = {}, {}, {}
	for _, space in ipairs(spaces) do
		local name = tostring(space.index)
		workspaces[#workspaces + 1] = name
		if space["is-visible"] then
			visible[name] = true
			if space["is-native-fullscreen"] then
				fullscreenByIndex[space.display] = true
			end
		end
		if space["has-focus"] then
			state.focused = name
		end
	end

	local workspacesByScreen, fullscreenByScreen = {}, {}
	for _, display in ipairs(displays) do
		local names = {}
		for _, index in ipairs(display.spaces or {}) do
			names[#names + 1] = tostring(index)
		end
		workspacesByScreen[display.id] = names
		fullscreenByScreen[display.id] = fullscreenByIndex[display.index] or false
	end

	state.workspaces = workspaces
	state.visible = visible
	state.workspacesByScreen = workspacesByScreen
	state.fullscreenByScreen = fullscreenByScreen
end

local inFlight, queued, queuedWithDisplays = false, false, false
local refreshTopology

refreshTopology = function(withDisplays)
	withDisplays = withDisplays or #displays == 0
	if inFlight then
		queued = true
		queuedWithDisplays = queuedWithDisplays or withDisplays
		return
	end

	inFlight = true
	local spaces, newDisplays
	local pending = withDisplays and 2 or 1
	local function complete()
		pending = pending - 1
		if pending > 0 then
			return
		end

		inFlight = false
		if newDisplays then
			displays = newDisplays
		end
		if spaces and started then
			applyTopology(spaces)
			view.refresh(state)
		end
		if queued then
			local again = queuedWithDisplays
			queued, queuedWithDisplays = false, false
			refreshTopology(again)
		end
	end

	yabai.queryAsync("--spaces", function(data)
		spaces = data
		complete()
	end)
	if withDisplays then
		yabai.queryAsync("--displays", function(data)
			newDisplays = data
			complete()
		end)
	end
end

local function refreshCaffeinate()
	state.caffeinate = {
		display = hs.caffeinate.get("displayIdle"),
		system = hs.caffeinate.get("systemIdle"),
	}
end

-- Clock: use a new one-shot timer for every tick so delayed callbacks never
-- make the clock drift away from wall-clock minute boundaries.
local clockTimer

local function stopClock()
	if clockTimer then
		clockTimer:stop()
		clockTimer = nil
	end
end

local function scheduleClock()
	stopClock()
	local delay = 60 - (hs.timer.secondsSinceEpoch() % 60)
	clockTimer = hs.timer.doAfter(delay, function()
		view.refreshClock()
		scheduleClock()
	end)
end

local function rebuild(force)
	refreshCaffeinate()
	view.rebuild(state, force)
	refreshTopology(true)
end

local screenTimer
local wakeTimers = {}

local function cancelPendingRebuilds()
	if screenTimer then
		screenTimer:stop()
		screenTimer = nil
	end
	for _, timer in ipairs(wakeTimers) do
		timer:stop()
	end
	wakeTimers = {}
end

-- Display changes arrive in bursts; rebuild once the burst has settled.
local function onScreensChanged()
	if asleep then
		return
	end
	if screenTimer then
		screenTimer:stop()
	end
	screenTimer = hs.timer.doAfter(SCREEN_SETTLE_DELAY, function()
		screenTimer = nil
		rebuild(false)
	end)
end

local function onWake()
	asleep = false
	cancelPendingRebuilds()
	rebuild(true)
	scheduleClock()
	for _, delay in ipairs(WAKE_REBUILD_DELAYS) do
		wakeTimers[#wakeTimers + 1] = hs.timer.doAfter(delay, function()
			rebuild(true)
		end)
	end
end

local function onSleep()
	asleep = true
	cancelPendingRebuilds()
	stopClock()
end

local powerEvents = {
	[hs.caffeinate.watcher.systemWillSleep] = onSleep,
	[hs.caffeinate.watcher.systemDidWake] = onWake,
	[hs.caffeinate.watcher.screensDidWake] = onWake,
}

local caffeWatcher
local screenWatcher

-- Mark the new space as the visible one on its screen right away, so the bar does
-- not wait for the yabai query to move the highlight.
local function onWorkspace(_, workspace)
	state.focused = workspace
	for _, names in pairs(state.workspacesByScreen) do
		for _, name in ipairs(names) do
			if name == workspace then
				for _, other in ipairs(names) do
					state.visible[other] = nil
				end
				break
			end
		end
	end
	state.visible[workspace] = true
	view.refresh(state)
	refreshTopology(false)
end

local function onRefresh()
	refreshTopology(true)
end

local function onCaffeinate()
	refreshCaffeinate()
	view.refresh(state)
end

function Menubar.start()
	if started then
		return
	end
	started = true

	rebuild(true)
	scheduleClock()

	caffeWatcher = hs.caffeinate.watcher.new(function(event)
		local handler = powerEvents[event]
		if handler then
			handler()
		end
	end)
	caffeWatcher:start()

	screenWatcher = hs.screen.watcher.new(onScreensChanged)
	screenWatcher:start()

	socket
		.on("yabai", "ws", onWorkspace)
		.on("yabai", "refresh", onRefresh)
		.on("system", "caffeinate", onCaffeinate)
end

function Menubar.stop()
	if not started then
		return
	end
	started = false

	stopClock()
	cancelPendingRebuilds()
	if caffeWatcher then
		caffeWatcher:stop()
		caffeWatcher = nil
	end
	if screenWatcher then
		screenWatcher:stop()
		screenWatcher = nil
	end

	socket
		.off("yabai", "ws", onWorkspace)
		.off("yabai", "refresh", onRefresh)
		.off("system", "caffeinate", onCaffeinate)

	view.destroy()
end

return Menubar
