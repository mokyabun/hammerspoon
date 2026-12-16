local Yabai = {
	BIN = "/opt/homebrew/bin/yabai",
}

local activeTasks = {}

local function runTask(args, onExit)
	local task
	task = hs.task.new(Yabai.BIN, function(exitCode, stdout, stderr)
		activeTasks[task] = nil
		if onExit then
			onExit(exitCode, stdout, stderr)
		end
	end, args)

	if not task then
		if onExit then
			onExit(-1, "", "")
		end
		return nil
	end

	activeTasks[task] = true
	task:start()
	return task
end

function Yabai.queryAsync(args, onDone)
	return runTask({ "-m", "query", table.unpack(args) }, function(exitCode, stdout)
		if exitCode ~= 0 or stdout == "" then
			onDone(nil)
			return
		end
		local ok, data = pcall(hs.json.decode, stdout)
		onDone(ok and data or nil)
	end)
end

function Yabai.focusWindow(windowId, onDone)
	return runTask({ "-m", "window", "--focus", tostring(windowId) }, function(exitCode)
		if onDone then
			onDone(exitCode == 0)
		end
	end)
end

return Yabai
