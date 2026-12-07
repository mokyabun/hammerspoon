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

function Yabai.querySync(args)
	local cmd = Yabai.BIN .. " -m query " .. table.concat(args, " ")
	local output = hs.execute(cmd)
	local ok, data = pcall(hs.json.decode, output)
	if not ok or type(data) ~= "table" then
		return nil
	end
	return data
end

function Yabai.queryAsync(selector, onDone)
	return runTask({ "-m", "query", selector }, function(exitCode, stdout)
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
