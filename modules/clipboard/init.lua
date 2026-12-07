local config = require("modules.clipboard.constants")
local db = require("modules.clipboard.db")
local watcher = require("modules.clipboard.watcher")
local search = require("modules.clipboard.search")

local Clipboard = {}
local hotkey
local started = false

function Clipboard.start()
	if started then
		return
	end
	started = true

	local database = db.open()
	watcher.start(database)
	search.init(database)

	hotkey = hs.hotkey.bind(config.hotkey.mods, config.hotkey.key, function()
		search.show()
	end)
end

function Clipboard.stop()
	if not started then
		return
	end
	started = false

	if hotkey then
		hotkey:delete()
		hotkey = nil
	end
	watcher.stop()
	search.destroy()
	db.close()
end

return Clipboard
