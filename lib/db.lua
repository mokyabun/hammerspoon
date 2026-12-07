local sqlite3 = require("hs.sqlite3")

local Db = {}

local function ensureParentDir(path)
	local dir = path:match("^(.*)/[^/]+$")
	if not dir or dir == "" then
		return
	end
	if hs.fs.attributes(dir, "mode") ~= "directory" then
		hs.fs.mkdir(dir)
	end
end

function Db.open(path, schema, schemaVersion)
	ensureParentDir(path)

	local db = sqlite3.open(path)
	db:exec("PRAGMA journal_mode=WAL; PRAGMA synchronous=NORMAL;")

	if schema and schemaVersion then
		local version = 0
		for row in db:rows("PRAGMA user_version") do
			version = row[1]
		end
		if version < schemaVersion then
			db:exec(schema)
			db:exec("PRAGMA user_version=" .. schemaVersion)
		end
	end

	return db
end

return Db
