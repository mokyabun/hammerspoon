local dbLib = require("lib.db")
local config = require("modules.clipboard.constants")

local ClipboardDb = {}
local db

local SCHEMA_VERSION = 1

local SCHEMA = [[
  CREATE TABLE IF NOT EXISTS clipboard (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    content    TEXT,
    preview    TEXT,
    hash       TEXT UNIQUE,
    created_at INTEGER
  );
  CREATE INDEX IF NOT EXISTS idx_clipboard_created ON clipboard(created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_clipboard_hash    ON clipboard(hash);
]]

function ClipboardDb.open()
	db = dbLib.open(config.dbPath, SCHEMA, SCHEMA_VERSION)
	return db
end

function ClipboardDb.get()
	return db
end

function ClipboardDb.close()
	if db then
		db:close()
		db = nil
	end
end

return ClipboardDb
