local colors = require("lib.colors")
local palette = colors.iceberg

local Chooser = {}

function Chooser.new(onChoice, options)
	options = options or {}

	local chooser = hs.chooser.new(onChoice)
	if options.placeholder then
		chooser:placeholderText(options.placeholder)
	end
	chooser:searchSubText(options.searchSubText == true)
	if options.width then
		chooser:width(options.width)
	end
	if options.rows then
		chooser:rows(options.rows)
	end
	chooser:bgDark(true)
	chooser:fgColor(options.fgColor or palette.foreground)
	chooser:subTextColor(options.subTextColor or palette.comment)
	return chooser
end

return Chooser
