local dbLib = require("lib.db")
local config = require("modules.launcher.constants")

local LauncherDb = {}
local db

local SCHEMA_VERSION = 1

local SCHEMA = [[
  CREATE TABLE IF NOT EXISTS app_frecency (
    bundle_id TEXT PRIMARY KEY,
    launches  INTEGER NOT NULL DEFAULT 0,
    last_used INTEGER NOT NULL DEFAULT 0
  );
]]

function LauncherDb.open()
	db = dbLib.open(config.dbPath, SCHEMA, SCHEMA_VERSION)
	return db
end

function LauncherDb.get()
	return db
end

function LauncherDb.close()
	if db then
		db:close()
		db = nil
	end
end

return LauncherDb
