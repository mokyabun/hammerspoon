local socket = require("lib.socket")
local yabai = require("lib.yabai")
local view = require("modules.menubar.view")

local Menubar = {}
local started = false

local state = {
	workspaces = {},
	workspacesByMonitorName = {},
	fullscreenByMonitorName = {},
	focused = nil,
	layout = "tiling",
	caffeinate = { display = false, system = false },
}

local function applyTopology(spaces, displays)
	spaces = spaces or {}
	displays = displays or {}

	local workspaces = {}
	local workspacesByMonitorName = {}
	local fullscreenByMonitorName = {}
	local fullscreenByDisplay = {}
	for _, space in ipairs(spaces) do
		if space["is-visible"] and space["is-native-fullscreen"] then
			fullscreenByDisplay[space.display] = true
		end
		if space["has-focus"] then
			state.focused = tostring(space.index)
		end
	end

	if #displays > 0 then
		for _, display in ipairs(displays) do
			local monitorName = display.uuid or tostring(display.index)
			fullscreenByMonitorName[monitorName] = fullscreenByDisplay[display.index] or false
			local names = {}
			for _, space in ipairs(display.spaces or {}) do
				names[#names + 1] = tostring(space)
			end

			if #names > 0 then
				workspacesByMonitorName[monitorName] = names
			end
			for _, name in ipairs(names) do
				workspaces[#workspaces + 1] = name
			end
		end
	end

	if #workspaces == 0 then
		for _, space in ipairs(spaces) do
			workspaces[#workspaces + 1] = tostring(space.index)
		end
	end

	state.workspaces = workspaces
	state.workspacesByMonitorName = workspacesByMonitorName
	state.fullscreenByMonitorName = fullscreenByMonitorName
end

local topologyRefreshInFlight = false
local topologyRefreshQueued = false
local refreshTopology

refreshTopology = function()
	if topologyRefreshInFlight then
		topologyRefreshQueued = true
		return
	end

	topologyRefreshInFlight = true
	local results = {}
	local pending = 2
	local function complete(name, data)
		results[name] = data
		pending = pending - 1
		if pending > 0 then
			return
		end

		topologyRefreshInFlight = false
		if results.spaces or results.displays then
			applyTopology(results.spaces, results.displays)
			view.refresh(state)
		end
		if topologyRefreshQueued then
			topologyRefreshQueued = false
			refreshTopology()
		end
	end

	yabai.queryAsync("--spaces", function(data)
		complete("spaces", data)
	end)
	yabai.queryAsync("--displays", function(data)
		complete("displays", data)
	end)
end

local function refreshCaffeinate()
	state.caffeinate = {
		display = hs.caffeinate.get("displayIdle"),
		system = hs.caffeinate.get("systemIdle"),
	}
end

local function refreshView()
	refreshCaffeinate()
	view.refresh(state)
end

-- Clock: use a new one-shot timer for every tick so delayed callbacks never
-- make the clock drift away from wall-clock minute boundaries.
local clockTimer

local function scheduleClock()
	if clockTimer then
		clockTimer:stop()
	end
	local delay = 60 - (hs.timer.secondsSinceEpoch() % 60)
	clockTimer = hs.timer.doAfter(delay, function()
		view.refreshClock()
		scheduleClock()
	end)
end

-- Display changes arrive in bursts after wake. Coalesce normal screen events,
-- then reload once after the external displays have had time to settle.
local screenRefreshTimer
local wakeReloadTimer

local function refreshScreens()
	refreshCaffeinate()
	view.init(state)
	refreshTopology()
end

local function scheduleScreenRefresh(delay)
	if screenRefreshTimer then
		screenRefreshTimer:stop()
	end
	screenRefreshTimer = hs.timer.doAfter(delay or 1, function()
		screenRefreshTimer = nil
		refreshScreens()
	end)
end

local function scheduleWakeReload()
	if wakeReloadTimer then
		wakeReloadTimer:stop()
	end
	wakeReloadTimer = hs.timer.doAfter(10, function()
		wakeReloadTimer = nil
		hs.reload()
	end)
end

local caffeWatcher
local screenWatcher

local function onWorkspace(_, workspace)
	state.focused = workspace
	view.refresh(state)
	refreshTopology()
end

local function onRefresh()
	refreshTopology()
end

local function onLayout(_, layout)
	state.layout = layout
	refreshView()
end

local function onCaffeinate()
	refreshView()
end

function Menubar.start()
	if started then
		return
	end
	started = true

	refreshCaffeinate()
	view.init(state)
	refreshTopology()
	scheduleClock()

	-- Wake from sleep: refresh immediately, then perform one clean reload 10 seconds
	-- after the latest wake event. Both wake events may fire for the same resume.
	caffeWatcher = hs.caffeinate.watcher.new(function(event)
		if event == hs.caffeinate.watcher.systemDidWake or event == hs.caffeinate.watcher.screensDidWake then
			refreshView()
			scheduleClock()
			scheduleWakeReload()
		end
	end)
	caffeWatcher:start()

	-- Screen layout changes: wait for the current burst of display events to settle.
	screenWatcher = hs.screen.watcher.new(function()
		scheduleScreenRefresh()
	end)
	screenWatcher:start()

	socket
		.on("yabai", "ws", onWorkspace)
		.on("yabai", "refresh", onRefresh)
		.on("yabai", "layout", onLayout)
		.on("system", "caffeinate", onCaffeinate)
end

function Menubar.stop()
	if not started then
		return
	end
	started = false

	if clockTimer then
		clockTimer:stop()
		clockTimer = nil
	end
	if screenRefreshTimer then
		screenRefreshTimer:stop()
		screenRefreshTimer = nil
	end
	if wakeReloadTimer then
		wakeReloadTimer:stop()
		wakeReloadTimer = nil
	end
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
		.off("yabai", "layout", onLayout)
		.off("system", "caffeinate", onCaffeinate)

	view.destroy()
end

return Menubar
