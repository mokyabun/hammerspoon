local Host = {}

local cachedIsMacBook

function Host.isMacBook()
	if cachedIsMacBook == nil then
		local output = hs.execute("/usr/bin/pmset -g batt") or ""
		cachedIsMacBook = output:find("InternalBattery", 1, true) ~= nil
	end
	return cachedIsMacBook
end

return Host
