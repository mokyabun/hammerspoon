local colors = require("lib.colors")
local alert = require("lib.alert")
local socket = require("lib.socket")
local yabai = require("lib.yabai")
local palette = colors.iceberg

local SKHD_BIN = "/opt/homebrew/bin/skhd"

local activeTasks = {}

local function runTask(bin, args, onExit)
	local task
	task = hs.task.new(bin, function(exitCode, stdout, stderr)
		activeTasks[task] = nil
		if onExit then
			onExit(exitCode, stdout, stderr)
		end
	end, args)
	if task then
		activeTasks[task] = true
		task:start()
	end
end

local function getCaffeinate(key)
	return hs.caffeinate.get(key)
end

local function setCaffeinate(enabled)
	hs.caffeinate.set("displayIdle", enabled)
	hs.caffeinate.set("systemIdle", enabled)
end

local function publishCaffeinate()
	socket.send("system", "caffeinate")
end

local function alertCaffeinate(mode)
	if mode == "full" then
		alert.show({
			icon = "CA",
			title = "Caffeinate On",
			detail = "Display and system stay awake",
			color = palette.green,
		})
	elseif mode == "system" then
		alert.show({
			icon = "SY",
			title = "System Caffeinate On",
			detail = "System stays awake, display may sleep",
			color = palette.orange,
		})
	else
		alert.show({
			icon = "ZZ",
			title = "Caffeinate Off",
			detail = "Normal sleep policy restored",
			color = palette.comment,
		})
	end
end

local function restartService(bin, name, icon, logName)
	runTask(bin, { "--restart-service" }, function(exitCode)
		local succeeded = exitCode == 0
		alert.show({
			icon = icon,
			title = name .. (succeeded and " Reloaded" or " Reload Failed"),
			detail = succeeded and "Config reloaded" or ("Check " .. logName),
			color = succeeded and palette.blue or palette.red,
		})
	end)
end

return {
	-- System
	{
		text = "Lock Screen",
		subText = "System",
		fn = function()
			hs.caffeinate.lockScreen()
		end,
	},
	{
		text = "Sleep",
		subText = "System",
		fn = function()
			hs.caffeinate.systemSleep()
		end,
	},
	{
		text = "Restart",
		subText = "System",
		fn = function()
			hs.caffeinate.restartSystem()
		end,
	},
	{
		text = "Shut Down",
		subText = "System",
		fn = function()
			hs.caffeinate.shutdownSystem()
		end,
	},
	{
		text = "Log Out",
		subText = "System",
		fn = function()
			hs.caffeinate.logOut()
		end,
	},
	{
		text = "Reload Hammerspoon",
		subText = "System",
		fn = function()
			hs.reload()
		end,
	},
	{
		text = "Reload yabai",
		subText = "System",
		fn = function()
			restartService(yabai.BIN, "yabai", "YB", "/tmp/yabai_" .. os.getenv("USER") .. ".err.log")
		end,
	},
	{
		text = "Reload skhd",
		subText = "System",
		fn = function()
			restartService(SKHD_BIN, "skhd", "SK", "/tmp/skhd_" .. os.getenv("USER") .. ".err.log")
		end,
	},
	{
		text = "Sleep Display",
		subText = "Sleep display only, system stays awake",
		fn = function()
			hs.execute("pmset displaysleepnow")
		end,
	},

	-- Caffeinate
	{
		text = "Toggle Caffeinate",
		subText = function()
			return getCaffeinate("displayIdle") and "Caffeinate: On" or "Caffeinate: Off"
		end,
		fn = function()
			local enabled = not getCaffeinate("displayIdle")
			setCaffeinate(enabled)
			publishCaffeinate()
			alertCaffeinate(enabled and "full" or "off")
		end,
	},
	{
		text = "Toggle Caffeinate (System Only)",
		subText = function()
			if getCaffeinate("displayIdle") then
				return "Caffeinate: On"
			end
			return getCaffeinate("systemIdle") and "Caffeinate: On (system only)" or "Caffeinate: Off"
		end,
		fn = function()
			local enabled = getCaffeinate("displayIdle") or not getCaffeinate("systemIdle")
			hs.caffeinate.set("displayIdle", false)
			hs.caffeinate.set("systemIdle", enabled, true)
			publishCaffeinate()
			alertCaffeinate(enabled and "system" or "off")
		end,
	},

	-- RAM Disk
	{
		text = "Make RAM Disk",
		subText = "Create 16 GB RAM disk at /Volumes/RAMDisk",
		fn = function()
			runTask(
				"/bin/sh",
				{ "-c", 'diskutil erasevolume HFS+ "RAMDisk" $(hdiutil attach -nomount ram://67108864)' },
				function()
					alert.show({
						icon = "RD",
						title = "RAM Disk Ready",
						detail = "/Volumes/RAMDisk",
						color = palette.cyan,
					})
				end
			)
		end,
	},
	{
		text = "Eject RAM Disk",
		subText = "Eject /Volumes/RAMDisk",
		fn = function()
			runTask("/bin/sh", { "-c", "diskutil eject RAMDisk" }, function()
				alert.show({
					icon = "RD",
					title = "RAM Disk Ejected",
					detail = "/Volumes/RAMDisk",
					color = palette.purple,
				})
			end)
		end,
	},
}
