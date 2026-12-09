return {
	hotkey = { mods = { "cmd" }, key = "space" },
	scanDirs = {
		"/Applications",
		"/System/Applications",
		os.getenv("HOME") .. "/Applications",
		"/Volumes/Store/Applications",
	},
	dbPath = hs.configdir .. "/data/launcher.db",
	chooser = { placeholder = "Search apps and commands…", width = 36, rows = 10 },
}
