local chooserLib = require("lib.chooser")
local yabai = require("lib.yabai")
local config = require("modules.launcher.constants")
local db = require("modules.launcher.db")
local apps = require("modules.launcher.apps")
local frecency = require("modules.launcher.frecency")
local commands = require("modules.launcher.commands")

local Launcher = {}
local chooser
local appWatcher
local hotkey
local started = false
local registry = {}
local pendingLaunches = {}

local function openApp(path, bundleId)
	-- Avoid recording the same launch twice when the application watcher fires.
	if not hs.application.get(bundleId) then
		pendingLaunches[bundleId] = true
	end
	hs.task.new("/usr/bin/open", nil, { path }):start()
end

local function launchOrFocusApp(handler)
	local app = hs.application.get(handler.bundleId)
	if not app then
		openApp(handler.path, handler.bundleId)
		return
	end

	local window = app:mainWindow() or app:focusedWindow()
	if not window then
		local windows = app:allWindows()
		window = windows[1]
	end
	if not window then
		openApp(handler.path, handler.bundleId)
		return
	end

	yabai.focusWindow(window:id(), function(succeeded)
		if not succeeded then
			openApp(handler.path, handler.bundleId)
		end
	end)
end

local function buildChoices()
	registry = {}

	local runningApps = {}
	for _, app in ipairs(hs.application.runningApplications()) do
		local bundleId = app:bundleID()
		if bundleId then
			runningApps[bundleId] = true
		end
	end

	local appList = {}
	for _, app in ipairs(apps.cache) do
		appList[#appList + 1] = app
	end
	frecency.sort(appList)

	local choices = {}

	for _, app in ipairs(appList) do
		local key = "app:" .. app.bundleId
		registry[key] = { kind = "app", path = app.path, bundleId = app.bundleId }
		choices[#choices + 1] = {
			text = app.name,
			subText = runningApps[app.bundleId] and "Running" or "",
			image = app.icon,
			uuid = key,
		}
	end

	for index, command in ipairs(commands) do
		local key = "cmd:" .. index
		registry[key] = { kind = "cmd", fn = command.fn }
		choices[#choices + 1] = {
			text = command.text,
			subText = type(command.subText) == "function" and command.subText() or (command.subText or ""),
			image = command.icon,
			uuid = key,
		}
	end

	return choices
end

local function onChoice(item)
	if not item then
		return
	end
	local handler = registry[item.uuid]
	if not handler then
		return
	end
	if handler.kind == "cmd" then
		handler.fn()
	else
		frecency.record(handler.bundleId)
		launchOrFocusApp(handler)
	end
end

local function show()
	-- Background prefetch normally finishes during startup. This fallback keeps
	-- icons reliable when the chooser is opened immediately after a reload.
	apps.ensureIcons()
	chooser:choices(buildChoices())
	chooser:show()
end

local function toggle()
	if chooser:isVisible() then
		chooser:hide()
		return
	end
	show()
end

function Launcher.start()
	if started then
		return
	end
	started = true

	local database = db.open()
	frecency.init(database)

	chooser = chooserLib.new(onChoice, config.chooser)

	apps.start(function()
		if chooser and chooser:isVisible() then
			chooser:choices(buildChoices())
		end
	end)

	appWatcher = hs.application.watcher.new(function(_, event, app)
		if event == hs.application.watcher.launched and app then
			local bundleId = app:bundleID()
			if bundleId then
				if pendingLaunches[bundleId] then
					pendingLaunches[bundleId] = nil
				else
					frecency.record(bundleId)
				end
			end
		end
	end)
	appWatcher:start()

	hotkey = hs.hotkey.bind(config.hotkey.mods, config.hotkey.key, toggle)
end

function Launcher.stop()
	if not started then
		return
	end
	started = false

	if hotkey then
		hotkey:delete()
		hotkey = nil
	end
	if appWatcher then
		appWatcher:stop()
		appWatcher = nil
	end
	apps.stop()
	if chooser then
		chooser:hide()
		chooser:delete()
		chooser = nil
	end
	db.close()
	registry = {}
	pendingLaunches = {}
end

return Launcher
